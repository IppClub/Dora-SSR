import {readStaticStudioLink, staticStudio} from './static-mode';
import {StaticModelSettings,type StaticModelConfig} from './StaticModelSettings';
import {openStaticAgentStorage,staticAgentOwner} from './static-agent-storage';
import {ProjectMessageError} from './project-messages';
import type {ProjectMessageKey} from './locales';
import {type StudioTranslate, type StudioMessage, useStudioI18n} from './i18n';
import {preventImeSubmit} from '@dora-studio/agent-ui';
import { useEffect, useMemo, useRef, useState } from 'react';
import type {CSSProperties,KeyboardEvent as ReactKeyboardEvent,PointerEvent as ReactPointerEvent,ReactNode} from 'react';
import { createBrowserCompiler, studioCompilerResourcesPath, type CompilerClient } from '@dora-studio/compiler-web';
import { authoredProjectFiles, generatedLuaPathForSource, generatedLuaSourcePath, isProjectPath, serializeArtifactContent, type BuildArtifact, type Diagnostic, type ProjectFile, type ProjectSnapshot } from '@dora-studio/contracts';
import { prepareTealSnapshot, ScriptBuildError } from './teal-build';
import {hasDoraScriptSources,prepareStaticScriptSnapshot} from './static-script-build';
import { LocalWorkspace, WorkspaceError, type AgentIteration, type LocalProject } from './workspace';
import {CloudProjectSync} from './CloudProjectSync';
import {resumeCloudUpload,startCloudUpload} from './cloud-project-sync';
import {ProjectBackups} from './ProjectBackups';
import {deleteCloudProject,loadCloudProject} from './cloud-project-client';
import {useProjectCatalog} from './use-project-catalog';
import {synchronizeProjectForOpen} from './project-open-sync';
import { RuntimePreview, type RuntimePreviewHandle } from './RuntimePreview';
import {resolveWorkspaceRuntimeArtifact} from './workspace-runtime-artifact';
import { appendResources } from './resource-upload';
import {editableResource} from './text-resource';
import { ResourcePreview } from './ResourcePreview';
import { SourceEditor } from './SourceEditor';
import { exportProject } from './project-export';
import { importStudioBackup, importDoraProject, restoreDoraArchive } from './project-import';
import { loadGalleryProject } from './gallery-assets';
import { AgentPanel } from './AgentPanel';
import { AgentSessionPanel } from './AgentSessionPanel';
import {startWorkspaceAgent, AgentStartupFailure, isLiveWorkspaceAgent, type WorkspaceAgentBinding} from './workspace-agent';
import {reconcileAgentProject} from './agent-project-writeback-flow';
import {commitAgentWriteback} from './agent-project-writeback';
import {initialPromptTerminal,shouldAutoWriteback,type AgentTaskTerminal} from './agent-auto-writeback';
import {ModelSettingsDialog} from './ModelSettings';
import {loadModelGrants,type ModelGrantChoice} from './model-grants-client';
import {ProjectCompatibility} from './ProjectCompatibility';
import {useWorkspaceConfirm} from './useWorkspaceConfirm';
import type {AgentQuestionnaireAnswer} from '@dora-studio/agent-ui';
import {defaultAgentPromptOptions,type AgentPromptOptions,type AgentWorkMode} from './agent-prompt-options';

const assetURL = (path: string) => `${import.meta.env.BASE_URL}${path}`;
type GalleryGame = {id: string; title: string; sourceArchive?: string; sourceManifest?: string; remix?: {editorFile: string; zhTitle: string}};
const seed = '// Dora Studio · TypeScript\nimport { Vec2 } from "Dora";\n\nexport const start = Vec2(0, 0);\n';
declare global {
  interface Window {
    doraStudioNeedsLeaveConfirmation?: () => boolean;
  }
}
type WorkspaceView='resources'|'agent';
const splitPreferenceKey='dora-studio:workbench-split';
const viewPreferenceKey=(projectId:string)=>`dora-studio:project-view:${projectId}`;
const readSplitPreference=()=>{try{const value=Number(localStorage.getItem(splitPreferenceKey));return Number.isFinite(value)&&value>=.25&&value<=.72?value:.45;}catch{return .45;}};
const readViewPreference=(projectId:string):WorkspaceView=>{try{return localStorage.getItem(viewPreferenceKey(projectId))==='resources'?'resources':'agent';}catch{return 'agent';}};
const savePreference=(key:string,value:string)=>{try{localStorage.setItem(key,value);}catch{/* UI preferences must never block project work. */}};
const agentMaintenanceSignal=()=>AbortSignal.timeout(15000);
const agentDispatchSignal=()=>AbortSignal.timeout(30000);
type ProjectOpenProgress={projectId:string;value:number;label:ProjectMessageKey};
const describeError = (t: StudioTranslate, error: unknown) => error instanceof ProjectMessageError ? t(...error.notice) : error instanceof WorkspaceError ? ({
  conflict: t('projects.storageConflict'),
  quota: t('projects.storageQuota'),
  closed: t('projects.storageClosed'),
  unavailable: t('projects.storageUnavailable'),
  blocked: t('projects.storageBlocked'), corrupt: t('projects.storageCorrupt'), invalid: error.message,
}[error.code]) : error instanceof Error ? error.message : t('projects.operationFailed');

export function App({agent:providedAgent,agentHostOrigin,modelGrantId:hostedGrantId,accountId:cloudAccountId,topbarActions}: {agent?:WorkspaceAgentBinding;agentHostOrigin?:string;modelGrantId?:string;accountId?:string;topbarActions?:ReactNode} = {}) {
  const {t, locale, date: updatedTime} = useStudioI18n();
  const embeddedStudio = staticStudio && window.parent !== window;
  const [staticConfig,setStaticConfig]=useState<StaticModelConfig|null>(null);
  const configRef=useRef(staticConfig);
  const accountId=staticStudio?staticAgentOwner:cloudAccountId;
  const modelGrantId=staticStudio?(staticConfig?'byok':undefined):hostedGrantId;
  const hasAgent=staticStudio||!!agentHostOrigin;
  const modelSettingsLabel=locale==='zh'?'模型设置':'Model settings';
  const [modelSettingsOpen,setModelSettingsOpen]=useState(false);
  const [projectInfoOpen,setProjectInfoOpen]=useState(false),[projectInfoAttention,setProjectInfoAttention]=useState(false);
  const [projectNameDraft,setProjectNameDraft]=useState('');
  useEffect(()=>setModelSettingsOpen(false),[accountId]);
  const [ownedAgent,setOwnedAgent]=useState<WorkspaceAgentBinding>();
  const ownedAgentRef=useRef(ownedAgent);
  ownedAgentRef.current=ownedAgent;
  const ownedAgentAccount=useRef<string|undefined>(undefined);
  const currentAccount=useRef(accountId);currentAccount.current=accountId;
  const agent=providedAgent ?? ownedAgent;
  const [agentSynced,setAgentSynced]=useState<{owner:WorkspaceAgentBinding;revision:number}>();
  const [agentSyncing,setAgentSyncing]=useState(false);
  const [agentSyncFailure,setAgentSyncFailure]=useState(false),[writebackRecoveryNeeded,setWritebackRecoveryNeeded]=useState(false);
  const [agentBaseline,setAgentBaseline]=useState<{owner:WorkspaceAgentBinding;snapshot:ProjectSnapshot}>();
  const [writebackStatus,setWritebackStatus]=useState<{owner:WorkspaceAgentBinding;revision:number;hostConfirmed:boolean;text:string}>();
  const [finishedIdea,setFinishedIdea]=useState<{owner:WorkspaceAgentBinding;projectId:string;taskId:number;status:AgentTaskTerminal}>();
  const automaticWritebackAttempts=useRef(new WeakMap<WorkspaceAgentBinding,Set<number>>());
  const liveWritebackCheckpoints=useRef(new WeakMap<WorkspaceAgentBinding,Set<number>>());
  const liveWritebackActive=useRef(false);
  const [startupFailure,setStartupFailure]=useState<AgentStartupFailure>();
  const [agentConnecting,setAgentConnecting]=useState(false);
  const [preparationFailure,setPreparationFailure]=useState(false);
  const automaticPreparationProject=useRef('');
  const automaticReconnectAttempts=useRef(new WeakSet<WorkspaceAgentBinding>());
  const startupAbort=useRef<AbortController|null>(null);
  const startupAccount=useRef<string|undefined>(undefined);
  const hostContainer=useRef<HTMLDivElement>(null);
  const agentPreview=useRef<RuntimePreviewHandle>(null);
  const storage = useRef<LocalWorkspace | null>(null);
  const compiler = useRef<CompilerClient | null>(null);
  const pendingBuild = useRef<{snapshot:ProjectSnapshot; result:Promise<BuildArtifact|undefined>}|null>(null);
  const compileAbort = useRef<AbortController | null>(null);
  const generation = useRef(0), session = useRef(crypto.randomUUID());
  const [ready, setReady] = useState(false);
  const [project, setProject] = useState<LocalProject | null>(null), [draft, setDraft] = useState<ProjectSnapshot | null>(null);
  const [dirty, setDirty] = useState(false), [busy, setBusy] = useState(false), [error, setErrorMessage] = useState<string | ((translate: StudioTranslate) => string)>('');
  const setError = (message: typeof error) => setErrorMessage(() => message);
  const [workspaceView,setWorkspaceView]=useState<WorkspaceView>('agent');
  const [splitRatio,setSplitRatio]=useState(readSplitPreference);
  const workbench=useRef<HTMLDivElement>(null);
  const [selected, setSelected] = useState('main.ts'), [compiling, setCompiling] = useState(false);
  const [diagnostics, setDiagnostics] = useState<readonly Diagnostic[]>([]), [artifact, setArtifact] = useState<BuildArtifact | null>(null);
  const [buildStatus, setBuildStatus] = useState<StudioMessage>(['projects.notCompiled']), [createName, setCreateName] = useState('');
  const [projectStart,setProjectStart]=useState<'closed'|'choose'|'create'>('closed');
  const doraImportInput=useRef<HTMLInputElement>(null),studioBackupInput=useRef<HTMLInputElement>(null),resourceUploadInput=useRef<HTMLInputElement>(null);
  const [idea,setIdea]=useState(''),[preparingIdea,setPreparingIdea]=useState(false);
  const [followupPrompt,setFollowupPrompt]=useState(''),[sendingFollowup,setSendingFollowup]=useState(false),[stoppingAgent,setStoppingAgent]=useState(false);
  const [agentWorkMode,setAgentWorkMode]=useState<AgentWorkMode>('code');
  const [questionnaireSubmitting,setQuestionnaireSubmitting]=useState(false);
  const [hostedChoices,setGrantChoices]=useState<ModelGrantChoice[]>([]),[chosenGrantId,setChosenGrantId]=useState(''),[grantLoading,setGrantLoading]=useState(false),[grantFailed,setGrantFailed]=useState(false),[grantRefresh,setGrantRefresh]=useState(0);
  const grantChoices=staticStudio?(staticConfig?[{grantId:'byok',label:'BYOK',model:staticConfig.model,enabled:true}]:[]):hostedChoices;
  const selectedGrantId=staticStudio?modelGrantId:modelGrantId??chosenGrantId;
  const activeGrantId=staticStudio?modelGrantId:modelGrantId??(chosenGrantId||project?.creation?.grantId);
  const agentPromptOptions:AgentPromptOptions={workMode:agentWorkMode};
  const catalog=useProjectCatalog(ready?storage.current:null,cloudAccountId);
  const [openingProjectId,setOpeningProjectId]=useState('');
  const [projectOpenProgress,setProjectOpenProgress]=useState<ProjectOpenProgress>();
  const editor = useRef<HTMLTextAreaElement>(null);
  const [checkpoints, setCheckpoints] = useState<{revision:number;updatedAt:number}[] | null>(null);
  const confirmation=useWorkspaceConfirm();
  const confirmingAction=useRef(false);
  useEffect(()=>setProjectNameDraft(project?.name??''),[project?.snapshot.projectId,project?.name]);

  useEffect(() => {
    let alive = true;
    const sampleRequest = new AbortController();
    compiler.current = createBrowserCompiler(new URL(assetURL('compiler/worker.js'), location.href));
    void LocalWorkspace.open().then(async store => {
      if (!alive) { store.close(); return; }
      storage.current = store;
      const url = new URL(location.href);
      const link = staticStudio ? readStaticStudioLink(url) : undefined;
      if (link?.sample) {
        const sampleId = link.sample;
        setBusy(true);
        try {
          const gallery = new URL('../play/', url);
          const options = {signal: sampleRequest.signal};
          const catalog = await fetch(new URL('catalog.json', gallery), {...options, cache: 'no-cache'});
          if (!catalog.ok) throw new ProjectMessageError('projects.galleryImportFailed');
          const {games, player}: {games: GalleryGame[]; player: string} = await catalog.json();
          const game = games.find(item => item.id === sampleId);
          if (!game?.remix) throw new ProjectMessageError('projects.galleryImportFailed');
          const {editorFile, zhTitle} = game.remix;
          const next = await store.openGallerySample(game.id, game.title, async () => {
            const name = locale === 'zh' ? zhTitle : game.title;
            if (game.sourceManifest) {
              const files = await loadGalleryProject(new URL(player, gallery), new URL(game.sourceManifest, gallery), options.signal);
              return restoreDoraArchive(files, name + '.zip');
            }
            const archive = game.sourceArchive ?? `games/${encodeURIComponent(game.id)}/source.zip`;
            const response = await fetch(new URL(archive, gallery), {...options, mode: 'same-origin', cache: 'no-cache'});
            if (!response.ok) throw new ProjectMessageError('projects.galleryImportFailed');
            const file = new File([await response.blob()], name + '.zip');
            const imported = await importDoraProject(file);
            sampleRequest.signal.throwIfAborted();
            return imported;
          });
          if (!alive) return;
          activate(next);
          if (next.snapshot.files.some(file => file.path === editorFile)) setSelected(editorFile);
          // Reloading the editor must not create another local copy.
          history.replaceState(history.state, '', link.withoutSample());
          if (window.parent !== window) {
            window.parent.postMessage({type:'dora-studio-sample-imported',sample:sampleId}, location.origin);
          }
        } catch (error) {
          if (alive) setError(t => t('projects.galleryImportError', {reason: describeError(t, error)}));
        } finally {
          if (alive) setBusy(false);
        }
      }
      if (alive) setReady(true);
    }).catch(e => { if (alive) setError(t => describeError(t, e)); });
    return () => { alive = false; sampleRequest.abort(); startupAbort.current?.abort(); if(staticStudio)ownedAgentRef.current?.close?.(); compileAbort.current?.abort(); storage.current?.close(); compiler.current?.dispose(); };
  }, []);
  useEffect(()=>{
    const projectId=project?.snapshot.projectId,visibleRevision=project?.snapshot.revision;
    if(!projectId||visibleRevision===undefined||dirty||busy)return;
    let alive=true,reading=false;
    const refresh=async()=>{
      if(reading||!alive||document.visibilityState==='hidden'||!storage.current)return;
      reading=true;
      try{
        const latest=await storage.current.load(projectId);
        if(!alive||!latest||latest.snapshot.revision<=visibleRevision)return;
        setProject(latest);setDraft(latest.snapshot);setDirty(false);setCheckpoints(null);
        if(!latest.snapshot.files.some(file=>file.path===selected))setSelected(latest.snapshot.entry);
      }catch{/* Keep the visible snapshot; normal project actions surface storage failures. */}
      finally{reading=false;}
    };
    const onVisible=()=>{if(document.visibilityState==='visible')void refresh();};
    const timer=setInterval(()=>void refresh(),1500);
    addEventListener('focus',refresh);document.addEventListener('visibilitychange',onVisible);void refresh();
    return()=>{alive=false;clearInterval(timer);removeEventListener('focus',refresh);document.removeEventListener('visibilitychange',onVisible);};
  },[project?.snapshot.projectId,project?.snapshot.revision,dirty,busy,selected]);
  useEffect(()=>{
    setChosenGrantId('');setGrantChoices([]);setGrantFailed(false);
    if(!cloudAccountId){setGrantLoading(false);return;}
    const abort=new AbortController();let active=true;setGrantLoading(true);
    void (async()=>{
      const choices:ModelGrantChoice[]=[];let after='',pages=0;
      do{const page=await loadModelGrants(after,abort.signal);choices.push(...page.configurations);after=page.nextCursor??'';pages++;if(!page.nextCursor)break;}while(pages<5);
      if(active)setGrantChoices(choices);
    })().catch(()=>{if(active)setGrantFailed(true);}).finally(()=>{if(active)setGrantLoading(false);});
    return()=>{active=false;abort.abort();};
  },[cloudAccountId,grantRefresh]);
  useEffect(()=>{
    if(staticStudio||modelGrantId||grantLoading||grantFailed||!grantChoices.length)return;
    const enabled=grantChoices.filter(choice=>choice.enabled);
    if(!enabled.length)return;
    const projectGrant=project?.creation?.grantId;
    const preferred=enabled.find(choice=>choice.grantId===projectGrant)?.grantId??enabled[0]?.grantId;
    if(preferred&&(!chosenGrantId||!enabled.some(choice=>choice.grantId===chosenGrantId)))setChosenGrantId(preferred);
  },[modelGrantId,grantLoading,grantFailed,grantChoices,chosenGrantId,project?.creation?.grantId]);
  useEffect(()=>{
    if(!agent)return;
    setAgentWorkMode(agent.controller.getSnapshot().state.session.workMode);
  },[agent]);
  useEffect(()=>{
    if(!agent||!stoppingAgent)return;
    const observe=()=>{if(agent.controller.getSnapshot().state.session.currentTaskStatus!=='RUNNING')setStoppingAgent(false);};
    const unsubscribe=agent.controller.subscribe(observe);observe();return unsubscribe;
  },[agent,stoppingAgent]);
  useEffect(() => {
    const needsConfirmation = () => Boolean(dirty || busy || startupFailure?.cleanupPending ||
      (agent && !agent.controller.closed && agent.retirement.getSnapshot().phase !== 'closed'));
    const protect = (event: BeforeUnloadEvent) => {
      if (needsConfirmation()) { event.preventDefault(); event.returnValue = ''; }
    };
    if (staticStudio && window.parent !== window) window.doraStudioNeedsLeaveConfirmation = needsConfirmation;
    window.addEventListener('beforeunload', protect);
    return () => {
      window.removeEventListener('beforeunload', protect);
      if (window.doraStudioNeedsLeaveConfirmation === needsConfirmation) delete window.doraStudioNeedsLeaveConfirmation;
    };
  }, [dirty, busy, agent, startupFailure]);
  useEffect(()=>{
    if(projectStart==='closed')return;
    const close=(event:KeyboardEvent)=>{if(event.key==='Escape')setProjectStart('closed');};
    addEventListener('keydown',close);return()=>removeEventListener('keydown',close);
  },[projectStart]);
  useEffect(()=>{
    if(!projectInfoOpen)return;
    const close=(event:KeyboardEvent)=>{if(event.key==='Escape')setProjectInfoOpen(false);};
    addEventListener('keydown',close);return()=>removeEventListener('keydown',close);
  },[projectInfoOpen]);
  useEffect(()=>{
    if(startupAbort.current && startupAccount.current!==accountId)startupAbort.current.abort();
    if(ownedAgent && ownedAgentAccount.current!==accountId){
      startupAbort.current?.abort();ownedAgent.close?.();setOwnedAgent(undefined);
      setAgentSynced(undefined);setAgentBaseline(undefined);setWritebackStatus(undefined);
      setError(t => t('projects.accountChanged'));
    }
  },[accountId,ownedAgent]);
  useEffect(()=>{
    const projectId=project?.snapshot.projectId;
    if(!agent?.setPreviewHandler||!agent.setLuaHandler||!accountId||!projectId||agent.projectId!==projectId)return;
    agent.setPreviewHandler(async(artifact,times,signal)=>{
      if(currentAccount.current!==accountId||agent.projectId!==projectId)throw new Error(t('projects.previewContextChanged'));
      const deadline=performance.now()+5000;
      while(!agentPreview.current?.ready()){
        signal.throwIfAborted();
        if(performance.now()>=deadline)throw new Error(t('projects.previewNotReady'));
        await new Promise<void>(resolve=>setTimeout(resolve,16));
      }
      signal.throwIfAborted();
      return agentPreview.current.previewAgent(artifact,times,signal);
    });
    agent.setLuaHandler(async(artifact,commandId,_timeoutSeconds,signal)=>{
      if(currentAccount.current!==accountId||agent.projectId!==projectId)throw new Error(t('projects.luaContextChanged'));
      const deadline=performance.now()+5000;
      while(!agentPreview.current?.ready()){
        signal.throwIfAborted();
        if(performance.now()>=deadline)throw new Error(t('projects.previewNotReady'));
        await new Promise<void>(resolve=>setTimeout(resolve,16));
      }
      signal.throwIfAborted();
      return agentPreview.current.executeAgentLua(artifact,commandId,signal);
    });
    return()=>{agent.setPreviewHandler?.(undefined);agent.setLuaHandler?.(undefined);};
  },[agent,accountId,project?.snapshot.projectId]);
  useEffect(()=>{
    const task=project?.iterations?.at(-1)??project?.creation;
    // A receipt confirms the durable transaction, not that this React view is
    // still showing the committed snapshot (another tab/HMR may be stale).
    // Re-capture once per live binding so the visible workspace self-heals.
    if(!agent||!project||task?.dispatchState!=='confirmed'||!task.taskId)return;
    const projectId=project.snapshot.projectId,taskId=task.taskId;
    const observe=()=>{
      const snapshot=agent.controller.getSnapshot();
      const terminal=snapshot.connection==='live'&&!snapshot.state.deleted?initialPromptTerminal(snapshot.state.session,taskId):undefined;
      if(shouldAutoWriteback(terminal))setFinishedIdea(prior=>prior?.owner===agent&&prior.projectId===projectId&&prior.taskId===taskId?prior:{owner:agent,projectId,taskId,status:terminal});
    };
    const unsubscribe=agent.controller.subscribe(observe);observe();return unsubscribe;
  },[agent,project?.snapshot.projectId,project?.creation?.taskId,project?.creation?.dispatchState,project?.creation?.writebackState,project?.iterations]);
  useEffect(()=>{
    if(!agent?.captureLiveProject||!project||!storage.current||dirty||busy||agentBaseline?.owner!==agent||agent.projectId!==project.snapshot.projectId)return;
    const projectId=project.snapshot.projectId;
    const observe=()=>{
      const snapshot=agent.controller.getSnapshot();
      if(snapshot.connection!=='live'||snapshot.state.deleted||snapshot.state.session.currentTaskStatus!=='RUNNING'||liveWritebackActive.current)return;
      const ids=snapshot.state.checkpoints.orderedIds;
      let received=liveWritebackCheckpoints.current.get(agent);if(!received){received=new Set();liveWritebackCheckpoints.current.set(agent,received);}
      if(!ids.some(id=>!received!.has(id)))return;
      liveWritebackActive.current=true;setBusy(true);
	  void agent.captureLiveProject!(agentMaintenanceSignal()).then(captured=>commitAgentWriteback(storage.current!,agentBaseline.snapshot,captured.files)).then(async result=>{
        for(const id of ids)received!.add(id);
        setProject(result.project);setDraft(result.project.snapshot);setDirty(false);setCheckpoints(null);
        if(!result.project.snapshot.files.some(file=>file.path===selected))setSelected(result.project.snapshot.entry);
        setAgentBaseline({owner:agent,snapshot:structuredClone(result.project.snapshot)});
        setAgentSynced(undefined);await catalog.refreshLocal();
      }).catch(()=>{for(const id of ids)received!.delete(id);setWritebackRecoveryNeeded(true);setError(t => t('projects.liveUpdatesFailed'));})
        .finally(()=>{liveWritebackActive.current=false;setBusy(false);});
    };
    const unsubscribe=agent.controller.subscribe(observe);observe();return unsubscribe;
  },[agent,project,dirty,busy,agentBaseline,selected]);
  useEffect(()=>{
    const task=project?.iterations?.at(-1)??project?.creation;
    if(!finishedIdea||finishedIdea.owner!==agent||finishedIdea.projectId!==project?.snapshot.projectId||task?.taskId!==finishedIdea.taskId
      ||project?.creation?.accountId!==accountId||busy||dirty||!storage.current||!agent?.captureProject||!agent.syncProject
      ||agentBaseline?.owner!==agent)return;
    let tasks=automaticWritebackAttempts.current.get(agent);
    if(!tasks){tasks=new Set();automaticWritebackAttempts.current.set(agent,tasks);}
    if(tasks.has(finishedIdea.taskId))return;
    tasks.add(finishedIdea.taskId);
    void receiveAgentProject();
  },[finishedIdea,agent,project,accountId,busy,dirty,agentBaseline]);

  async function retireAgent() {
    // Retire even a stale binding before changing workspace ownership.
    // The host owner must not replace this binding until retirement succeeds.
    if(startupFailure?.cleanupPending){await startupFailure.retryCleanup();setStartupFailure(undefined);}
    if(staticStudio&&agent?.controller.closed)agent.close?.();
    else if(agent)await agent.retirement.run();
    setOwnedAgent(undefined);
  }

  async function changeLocalModel(next:StaticModelConfig|null) {
    if(busy)return;
    if(agent?.controller.getSnapshot().state.session.currentTaskStatus==='RUNNING'){
      setError(locale==='zh'?'请先停止当前任务，再更换模型设置。':'Stop the running task before changing the model settings.');return;
    }
    setBusy(true);
    try{
      await retireAgent();
      automaticPreparationProject.current='';
      configRef.current=next;
      setStaticConfig(next);
      setPreparationFailure(false);
    }catch(error){setError(t=>describeError(t,error));}
    finally{setBusy(false);}
  }

  async function syncAgentProject() {
    if(busy || dirty || !agent?.syncProject || agent.controller.closed || !project || agent.projectId!==project.snapshot.projectId)return;
    setBusy(true);setAgentSyncing(true);setError('');
    try{
	  await agent.syncProject(project.snapshot,agentMaintenanceSignal());
      setAgentSynced({owner:agent,revision:project.snapshot.revision});
      setAgentBaseline({owner:agent,snapshot:structuredClone(project.snapshot)});
      setAgentSyncFailure(false);
      setWritebackStatus(undefined);
    }catch{setAgentSyncFailure(true);setError(t => t('projects.agentSyncFailed'));}
    finally{setAgentSyncing(false);setBusy(false);}
  }

  async function receiveAgentProject() {
    if(busy||dirty||!storage.current||!project||!agent?.captureProject||!agent.syncProject||agent.controller.closed||agentBaseline?.owner!==agent||agent.projectId!==project.snapshot.projectId)return;
    setBusy(true);setError('');
    try{
      const iteration=project.iterations?.at(-1),task=iteration??project.creation;
      if(task?.dispatchState==='confirmed'&&task.requestId&&task.taskId&&!task.writebackState
        &&initialPromptTerminal(agent.controller.getSnapshot().state.session,task.taskId)){
        if(iteration){
          const attempted=await storage.current.markAgentIterationWriteback(project.snapshot.projectId,task.requestId,task.taskId,'attempted');
          setProject(current=>current?.snapshot.projectId===project.snapshot.projectId?{...current,iterations:(current.iterations??[]).map(item=>item.requestId===attempted.requestId?attempted:item)}:current);
        }else{
          const attempted=await storage.current.markAgentWriteback(project.snapshot.projectId,task.requestId,task.taskId,'attempted');
          setProject(current=>current?.snapshot.projectId===project.snapshot.projectId?{...current,creation:attempted}:current);
        }
      }
	  const result=await reconcileAgentProject(storage.current,{projectId:agent.projectId,captureProject:agent.captureProject,syncProject:agent.syncProject},agentBaseline.snapshot,agentMaintenanceSignal());
      if(result.committed)markBuildStale();
      setProject(result.project);setDraft(result.project.snapshot);setDirty(false);setCheckpoints(null);
      setWritebackRecoveryNeeded(false);setAgentSyncFailure(!result.hostConfirmed);
      if(!result.project.snapshot.files.some(file=>file.path===selected))setSelected(result.project.snapshot.entry);
      setAgentBaseline({owner:agent,snapshot:structuredClone(result.project.snapshot)});
      setAgentSynced(result.hostConfirmed?{owner:agent,revision:result.project.snapshot.revision}:undefined);
      setWritebackStatus({owner:agent,revision:result.project.snapshot.revision,hostConfirmed:result.hostConfirmed,text:result.hostConfirmed?result.committed?t('projects.writebackSaved', {date: updatedTime(result.project.updatedAt)}):t('projects.writebackUnchanged'):t('projects.writebackUnconfirmed')});
      await catalog.refreshLocal();
      const resultIteration=result.project.iterations?.at(-1);
      if(result.hostConfirmed&&resultIteration?.writebackState==='attempted'&&resultIteration.taskId){
        const confirmed=await storage.current.markAgentIterationWriteback(result.project.snapshot.projectId,resultIteration.requestId,resultIteration.taskId,'confirmed',result.project.snapshot.revision);
        setProject(current=>current?.snapshot.projectId===result.project.snapshot.projectId?{...current,iterations:(current.iterations??[]).map(item=>item.requestId===confirmed.requestId?confirmed:item)}:current);
      }else if(result.hostConfirmed&&result.project.creation?.writebackState==='attempted'&&result.project.creation.requestId&&result.project.creation.taskId){
        const confirmed=await storage.current.markAgentWriteback(result.project.snapshot.projectId,result.project.creation.requestId,result.project.creation.taskId,'confirmed',result.project.snapshot.revision);
        setProject(current=>current?.snapshot.projectId===result.project.snapshot.projectId?{...current,creation:confirmed}:current);
      }
    }catch{setWritebackRecoveryNeeded(true);setError(t => t('projects.writebackFailed'));}
    finally{setBusy(false);}
  }

  async function sendFollowupPrompt(delivery:'queue'|'steer'='queue',command?:{action:'cancel'|'edit'|'steer'|'resume'|'hold'|'release';inputId?:number},content?:string){
    const creation=project?.creation;
    if(!storage.current||!project||!draft||!accountId||creation?.accountId!==accountId||!activeGrantId||!hasAgent||busy||sendingFollowup||(!followupPrompt.trim()&&!command))return;
    setBusy(true);setSendingFollowup(true);setError('');
    try{
      const liveAgent=isLiveWorkspaceAgent(agent,project.snapshot.projectId)?agent:undefined;
      const liveState=liveAgent?.controller.getSnapshot();
      if(command||liveState?.state.session.currentTaskStatus==='RUNNING'||liveState?.state.session.pendingInputs?.length){
        if(!liveAgent?.sendPrompt||liveState?.connection!=='live')throw new Error(t('projects.agentConnectionFailed'));
        if(dirty&&!command)throw new Error(t('projects.saveBeforeFollowup'));
        await liveAgent.sendPrompt(command?content??'':followupPrompt,activeGrantId,crypto.randomUUID(),{...agentPromptOptions,submission:command??{delivery}},agentDispatchSignal());
        if(!command)setFollowupPrompt(current=>current===followupPrompt?'':current);
        return;
      }
      let current=project;
      if(dirty){
        current=await storage.current.save(project.name,draft,project.snapshot.revision,true);
        setProject(current);setDraft(current.snapshot);setDirty(false);setCheckpoints(null);await catalog.refreshLocal();
      }
      let binding=isLiveWorkspaceAgent(agent,current.snapshot.projectId)?agent:undefined;
      if(!binding)binding=await prepareCreatedProject(current,accountId);
      const live=binding?.controller.getSnapshot();
      if(!binding?.sendPrompt||!binding.syncProject||live?.connection!=='live'||live.state.deleted)throw new Error(t('projects.agentConnectionFailed'));
      if(dirty||agentBaseline?.owner!==binding||agentBaseline.snapshot.revision!==current.snapshot.revision){
		await binding.syncProject(current.snapshot,agentMaintenanceSignal());
        setAgentSynced({owner:binding,revision:current.snapshot.revision});setAgentBaseline({owner:binding,snapshot:structuredClone(current.snapshot)});setAgentSyncFailure(false);
      }
      const next=await storage.current.beginAgentIteration(current.snapshot.projectId,accountId,followupPrompt,activeGrantId);
      setFollowupPrompt('');
      setProject(value=>value?.snapshot.projectId===current.snapshot.projectId?{...value,iterations:[...(value.iterations??[]),next]}:value);
      const attempted=await storage.current.markAgentIterationDispatch(current.snapshot.projectId,next.requestId,'attempted');
      setProject(value=>value?.snapshot.projectId===current.snapshot.projectId?{...value,iterations:(value.iterations??[]).map(item=>item.requestId===attempted.requestId?attempted:item)}:value);
	  const taskId=await binding.sendPrompt(next.prompt,next.grantId,next.requestId,agentPromptOptions,agentDispatchSignal());
      const confirmed=await storage.current.markAgentIterationDispatch(current.snapshot.projectId,next.requestId,'confirmed',taskId);
      setFinishedIdea(undefined);
      setProject(value=>value?.snapshot.projectId===current.snapshot.projectId?{...value,iterations:(value.iterations??[]).map(item=>item.requestId===confirmed.requestId?confirmed:item)}:value);
    }catch(e){setError(t => t('projects.followupFailed', {error: describeError(t, e)}));if(command)throw e;}
    finally{setSendingFollowup(false);setBusy(false);}
  }
  async function stopAgentTask(){
    if(!agent?.stopTask||stoppingAgent)return;
    setStoppingAgent(true);setError('');
    try{await agent.stopTask(crypto.randomUUID(),agentMaintenanceSignal());}
    catch(error){setStoppingAgent(false);setError(t => t('projects.stopAgentFailed', {error: describeError(t, error)}));}
  }
  async function handleAgentQuestionnaire(action:'respond'|'cancel',questionnaireId:number,answers:AgentQuestionnaireAnswer[]=[]){
    if(!agent?.handleQuestionnaire||!activeGrantId||questionnaireSubmitting)return;
    if(action==='cancel'&&!await confirmation.ask({title:t('projects.closeQuestionnaire'),description:t('projects.closeQuestionnaireDescription'),confirmLabel:t('projects.closeAndContinue')}))return;
    setQuestionnaireSubmitting(true);setError('');
    try{await agent.handleQuestionnaire(action,questionnaireId,answers,activeGrantId,crypto.randomUUID(),agentDispatchSignal());setFinishedIdea(undefined);sessionStorage.removeItem(`agent-questionnaire:${questionnaireId}`);}
    catch(error){setError(t => t('projects.questionnaireFailed', {error: describeError(t, error)}));}
    finally{setQuestionnaireSubmitting(false);}
  }

  function abortCompilation(){generation.current++;pendingBuild.current=null;compileAbort.current?.abort();compiler.current?.cancel();setCompiling(false);}
  function resetBuild(){abortCompilation();setArtifact(null);setDiagnostics([]);setBuildStatus(['projects.notCompiled']);}
  function markBuildStale(){abortCompilation();setArtifact(null);setDiagnostics([]);setBuildStatus(['projects.staleBuild']);}
  function activate(next: LocalProject) {
    setCheckpoints(null);setFollowupPrompt('');setFinishedIdea(undefined);setProjectInfoOpen(false);setProjectInfoAttention(false);
    setPreparationFailure(false);
    setChosenGrantId(next.creation?.grantId??'');
    setAgentWorkMode('code');
    resetBuild(); setProject(next); setDraft(next.snapshot); setDirty(false); setSelected(next.snapshot.entry); setError('');setWorkspaceView(staticStudio&&!next.creation?'resources':readViewPreference(next.snapshot.projectId));
  }
  function selectWorkspaceView(view:WorkspaceView){
    setWorkspaceView(view);
    if(draft)savePreference(viewPreferenceKey(draft.projectId),view);
  }
  const canLeave = () => !dirty || confirmation.ask({title:t('projects.discardTitle'),description:t('projects.discardDescription'),confirmLabel:t('projects.discard')});
  async function resolveRemoteUpdate(remote:{cloudRevision:number;updatedAt:number;name:string;snapshot:ProjectSnapshot},useRemote:boolean){
    if(!storage.current||!project||!cloudAccountId||!accountId||busy||dirty||remote.snapshot.projectId!==project.snapshot.projectId)throw new ProjectMessageError('projects.workspaceChanged');
    setBusy(true);setError('');
    try{
      await retireAgent();
      await storage.current.acceptCloudBaseline(accountId,project.snapshot.projectId,remote.cloudRevision);
      if(useRemote){
        const next=await storage.current.save(remote.name,{...remote.snapshot,projectId:project.snapshot.projectId,revision:project.snapshot.revision+1},project.snapshot.revision,true,undefined,undefined,{accountId,expectedCloudRevision:remote.cloudRevision,cloudRevision:remote.cloudRevision,synced:true});
        activate(next);
      }
      await catalog.refresh();
    }finally{setBusy(false);}
  }
  async function openCatalogProject(id:string){
    const item=catalog.items.find(projectItem=>projectItem.projectId===id);
    if(!item||!storage.current||busy||confirmingAction.current)return;
    confirmingAction.current=true;
    try{
      if(!await canLeave())return;
      setBusy(true);setOpeningProjectId(id);setError('');
      try{
        setProjectOpenProgress({projectId:id,value:8,label:cloudAccountId?'projects.preparingSync':'projects.opening'});
        const next=await synchronizeProjectForOpen({store:storage.current,projectId:id,...(cloudAccountId?{accountId:cloudAccountId}:{}),signal:new AbortController().signal,
          progress:stage=>setProjectOpenProgress({projectId:id,...stage}),
          chooseNewer:()=>confirmation.ask({title:t('projects.newerFound'),description:t('projects.newerFoundDescription'),confirmLabel:t('projects.useNewer'),cancelLabel:t('projects.keepCurrent')}),
        });
        setProjectOpenProgress({projectId:id,value:94,label:'projects.syncOpening'});
        await retireAgent();await catalog.refreshLocal();activate(next);void catalog.refreshRemote().catch(()=>{});
        if(!staticStudio&&accountId&&agentHostOrigin){
          // Keep project opening and Agent startup in one deterministic chain.
          // A later effect can be skipped while the open operation owns `busy`.
          automaticPreparationProject.current=`${accountId}:${next.snapshot.projectId}`;
          setProjectOpenProgress({projectId:id,value:97,label:'projects.syncConnecting'});
          try{
            await prepareCreatedProject(next,accountId);
          }catch(agentError){
            setPreparationFailure(true);
            if(agentError instanceof AgentStartupFailure)setStartupFailure(agentError);
            setError(t => t('projects.openAgentFailed', {error: describeError(t, agentError)}));
          }
        }
        setProjectOpenProgress({projectId:id,value:100,label:'projects.openReady'});
      }catch(error){setError(t => t('projects.openFailed', {error: describeError(t, error)}));}
      finally{setProjectOpenProgress(undefined);setOpeningProjectId('');setBusy(false);}
    }finally{confirmingAction.current=false;}
  }
  async function goHome() {
    if(busy||confirmingAction.current)return;
    confirmingAction.current=true;
    try{
      if(!await canLeave())return;
      setBusy(true);setError('');
      try{
        await retireAgent();
        resetBuild();setProject(null);setDraft(null);setDirty(false);setCheckpoints(null);setFollowupPrompt('');setFinishedIdea(undefined);setSelected('main.ts');setWorkspaceView('agent');
      }catch(e){setError(t => describeError(t, e));}
      finally{setBusy(false);}
    }finally{confirmingAction.current=false;}
  }
  async function create() {
    if (!storage.current || busy || !createName.trim() || confirmingAction.current) return;
    confirmingAction.current=true;
    try{
      if(!await canLeave())return;
      setBusy(true);
      try {
        await retireAgent();
        const snapshot: ProjectSnapshot = { version: 1, projectId: crypto.randomUUID(), revision: 0, entry: 'main.ts', files: [{ path: 'main.ts', kind: 'text', text: seed }] };
        const next = await storage.current.save(createName.trim(), snapshot, null);
        await catalog.refreshLocal(); activate(next); setCreateName('');setProjectStart('closed');
      } catch (e) { setError(t => describeError(t, e)); } finally { setBusy(false); }
    }finally{confirmingAction.current=false;}
  }
  async function prepareCreatedProject(next:LocalProject,ownerAccount:string):Promise<WorkspaceAgentBinding|undefined> {
    if(!storage.current||!hasAgent||!hostContainer.current)throw new Error(t('projects.agentNotReady'));
    const abort=new AbortController();startupAbort.current=abort;startupAccount.current=ownerAccount;
    try{
      if(!staticStudio){
        const sync=await storage.current.cloudSync(ownerAccount,next.snapshot.projectId);
        if(sync?.pending)await resumeCloudUpload(storage.current,ownerAccount,next.snapshot.projectId,abort.signal);
        else if(!sync?.cloudRevision){
          if(sync?.rejected)throw new Error(t('projects.syncConflict'));
          await startCloudUpload(storage.current,ownerAccount,next.snapshot,abort.signal,next.name);
        }
      }
      if(currentAccount.current!==ownerAccount||abort.signal.aborted)return undefined;
      let binding=isLiveWorkspaceAgent(agent,next.snapshot.projectId)?agent:undefined;
      if(!binding){
        setAgentConnecting(true);
        try{
          binding=staticStudio
            ?await (await import('./static-workspace-agent')).startStaticWorkspaceAgent(hostContainer.current,next.snapshot.projectId,()=>configRef.current,abort.signal,setError,next.name)
            :await startWorkspaceAgent(hostContainer.current,next.snapshot.projectId,agentHostOrigin!,abort.signal);
        }finally{setAgentConnecting(false);}
        if(currentAccount.current!==ownerAccount||abort.signal.aborted){binding.close?.();return undefined;}
        ownedAgentAccount.current=ownerAccount;setOwnedAgent(binding);
      }
      if(!binding.syncProject)throw new Error(t('projects.agentSyncUnsupported'));
      setAgentSyncing(true);
      await binding.syncProject(next.snapshot,AbortSignal.any([abort.signal,agentMaintenanceSignal()]));
      if(currentAccount.current!==ownerAccount||abort.signal.aborted)return;
      setAgentSynced({owner:binding,revision:next.snapshot.revision});
      setAgentBaseline({owner:binding,snapshot:structuredClone(next.snapshot)});
      setAgentSyncFailure(false);
      setWritebackStatus(undefined);
      if((!staticStudio||configRef.current)&&next.creation?.grantId&&next.creation.requestId&&!next.creation.dispatchState){
        if(!binding.sendPrompt)throw new Error(t('projects.agentPromptUnsupported'));
        const attempted=await storage.current.markPromptDispatch(next.snapshot.projectId,next.creation.requestId,'attempted');
        setProject(current=>current?.snapshot.projectId===next.snapshot.projectId?{...current,creation:attempted}:current);
        const taskId=await binding.sendPrompt(next.creation.prompt,next.creation.grantId,next.creation.requestId,defaultAgentPromptOptions(),AbortSignal.any([abort.signal,agentDispatchSignal()]));
        const confirmed=await storage.current.markPromptDispatch(next.snapshot.projectId,next.creation.requestId,'confirmed',taskId);
        setProject(current=>current?.snapshot.projectId===next.snapshot.projectId?{...current,creation:confirmed}:current);
      }
      setPreparationFailure(false);
      return binding;
    }finally{void catalog.refreshRemote().catch(()=>{});setAgentSyncing(false);startupAbort.current=null;startupAccount.current=undefined;}
  }
  async function createFromIdea() {
    if(!storage.current||busy||confirmingAction.current||!accountId||!hasAgent||!selectedGrantId||!idea.trim())return;
    confirmingAction.current=true;
    try{
      if(!await canLeave())return;
      setBusy(true);setPreparingIdea(true);setPreparationFailure(false);setError('');
      let created=false;
      try{
        await retireAgent();
        const title=createName.trim()||(idea.trim().split(/[。！？.!?\n]/,1)[0]??'').slice(0,32).trim()||t('projects.newGame');
        const snapshot:ProjectSnapshot={version:1,projectId:crypto.randomUUID(),revision:0,entry:'main.ts',files:[{path:'main.ts',kind:'text',text:seed}]};
        const next=await storage.current.createFromPrompt(title,snapshot,accountId,idea,selectedGrantId);
        created=true;activate(next);setWorkspaceView('agent');setCreateName('');setIdea('');
        await catalog.refreshLocal();
        await prepareCreatedProject(next,accountId);
      }catch(e){
        setPreparationFailure(true);
        if(e instanceof AgentStartupFailure)setStartupFailure(e);
        setError(t => t('projects.startPreparationFailed', {error: describeError(t, e), detail: created?t('projects.creationKept'):t('projects.ideaKept')}));
      }finally{setPreparingIdea(false);setBusy(false);}
    }finally{confirmingAction.current=false;}
  }
  async function startProjectAgent() {
	const foreignCreation=Boolean(project?.creation&&project.creation.accountId!==accountId);
	if(!storage.current||!project||!draft||project.creation&&!foreignCreation||busy||!accountId||!hasAgent||!selectedGrantId||!followupPrompt.trim())return;
    setBusy(true);setPreparingIdea(true);setPreparationFailure(false);setError('');
    try{
	  let current:LocalProject;
	  if(foreignCreation){
		await retireAgent();
		current=await storage.current.save(t('projects.accountCopyName', {name: project.name}),{...draft,projectId:crypto.randomUUID(),revision:0},null,false);
		activate(current);setWorkspaceView('agent');await catalog.refreshLocal();
	  }else{
		current=dirty?await storage.current.save(project.name,draft,project.snapshot.revision,true):project;
		if(dirty){setDraft(current.snapshot);setDirty(false);setCheckpoints(null);await catalog.refreshLocal();}
	  }
      const creation=await storage.current.beginProjectAgent(current.snapshot.projectId,current.snapshot.revision,accountId,followupPrompt,selectedGrantId);
      const next={...current,creation};
      setProject(next);setFollowupPrompt('');selectWorkspaceView('agent');
      await prepareCreatedProject(next,accountId);
    }catch(e){
      setPreparationFailure(true);
      if(e instanceof AgentStartupFailure)setStartupFailure(e);
      setError(t => t('projects.agentLaunchFailed', {error: describeError(t, e)}));
    }finally{setPreparingIdea(false);setBusy(false);}
  }
  async function retryIdeaPreparation() {
    if(!project||!accountId||(project.creation&&project.creation.accountId!==accountId)||busy||dirty||!hasAgent)return;
    setBusy(true);setPreparingIdea(true);setPreparationFailure(false);setError('');
    try{
      if(startupFailure?.cleanupPending){await startupFailure.retryCleanup();setStartupFailure(undefined);}
      await prepareCreatedProject(project,accountId);
      setPreparationFailure(false);
    }catch(e){setPreparationFailure(true);if(e instanceof AgentStartupFailure)setStartupFailure(e);setError(t=>describeError(t,e));}
    finally{setPreparingIdea(false);setBusy(false);}
  }
  useEffect(()=>{automaticPreparationProject.current='';},[accountId,project?.snapshot.projectId]);
  useEffect(()=>{
    const creation=project?.creation,key=project&&accountId?`${accountId}:${project.snapshot.projectId}`:'';
    const live=project?isLiveWorkspaceAgent(agent,project.snapshot.projectId):false;
    const reconnect=!!agent&&!!project&&agent.projectId===project.snapshot.projectId&&agent.controller.closed&&!automaticReconnectAttempts.current.has(agent);
    if(staticStudio&&(workspaceView!=='agent'||!creation||(!staticConfig&&!creation.dispatchState)))return;
    if(!project||(creation&&creation.accountId!==accountId)||!hasAgent||!accountId||live||busy||dirty||preparingIdea||(!reconnect&&automaticPreparationProject.current===key))return;
    if(reconnect)automaticReconnectAttempts.current.add(agent);
    automaticPreparationProject.current=key;
    void retryIdeaPreparation();
  // Connection is attempted once for every opened account/project pair. A
  // failed start is retried by the next prompt instead of requiring a connect button.
  // eslint-disable-next-line react-hooks/exhaustive-deps
  },[accountId,project?.snapshot.projectId,project?.creation,agentHostOrigin,staticConfig,workspaceView,agent,busy,dirty,preparingIdea]);
  async function save(copy = false) {
    if (!storage.current || !draft || !project || busy) return;
    setBusy(true); setError('');
    try {
      if (copy) await retireAgent();
      const next = await storage.current.save(copy ? t('projects.copyName', {name: project.name}) : project.name,
        copy ? { ...draft, projectId: crypto.randomUUID(), revision: 0 } : draft,
        copy ? null : project.snapshot.revision, !copy);
      // Editing is disabled during this transaction, so the submitted draft is still current.
      if (copy) activate(next); else {
        setProject(next); setDraft(next.snapshot); setDirty(false);
        if(agent?.syncProject&&agent.projectId===next.snapshot.projectId&&!agent.controller.closed){
          setAgentSyncing(true);
          try{
            await agent.syncProject(next.snapshot,agentMaintenanceSignal());
            setAgentSynced({owner:agent,revision:next.snapshot.revision});setAgentBaseline({owner:agent,snapshot:structuredClone(next.snapshot)});setAgentSyncFailure(false);
          }catch{setAgentSyncFailure(true);setError(t => t('projects.savedSyncFailed'));}
          finally{setAgentSyncing(false);}
        }
      }
      await catalog.refreshLocal(); setCheckpoints(null);
    } catch (e) { setError(t => describeError(t, e)); } finally { setBusy(false); }
  }
  async function renameProject(){
    const name=projectNameDraft.trim();
    if(!storage.current||!project||!draft||dirty||busy||!name||name===project.name)return;
    setBusy(true);setError('');
    try{
      const next=await storage.current.save(name,{...project.snapshot,revision:project.snapshot.revision+1},project.snapshot.revision,true);
      setProject(next);setDraft(next.snapshot);setDirty(false);setCheckpoints(null);await catalog.refreshLocal();
      if(agent?.syncProject&&agent.projectId===next.snapshot.projectId&&!agent.controller.closed){
        setAgentSyncing(true);
        try{await agent.syncProject(next.snapshot,agentMaintenanceSignal());setAgentSynced({owner:agent,revision:next.snapshot.revision});setAgentBaseline({owner:agent,snapshot:structuredClone(next.snapshot)});setAgentSyncFailure(false);}
        catch{setAgentSyncFailure(true);setError(t => t('projects.renamedSyncFailed'));}
        finally{setAgentSyncing(false);}
      }
    }catch(error){setError(t => describeError(t, error));}
    finally{setBusy(false);}
  }
  async function deleteCurrentProject(){
    if(!storage.current||!project||busy||confirmingAction.current)return;
    confirmingAction.current=true;
    try{
      const accepted=await confirmation.ask({title:t('projects.deleteTitle', {name: project.name}),description:t(cloudAccountId?'projects.deleteCloudDescription':'projects.deleteLocalDescription'),confirmLabel:t('projects.deleteProject')});
      if(!accepted)return;
      setBusy(true);setError('');
      const deleting=project;
      try{
        await retireAgent();
        if(cloudAccountId)await deleteCloudProject(cloudAccountId,deleting.snapshot.projectId,new AbortController().signal);
        const localAgent=staticStudio&&deleting.creation?.accountId===staticAgentOwner?await openStaticAgentStorage(deleting.snapshot.projectId):undefined;
        try{
          await storage.current.remove(deleting.snapshot.projectId,deleting.snapshot.revision);
          await localAgent?.remove();
        }finally{await localAgent?.close();}
        resetBuild();setProject(null);setDraft(null);setDirty(false);setCheckpoints(null);setFollowupPrompt('');setFinishedIdea(undefined);setSelected('main.ts');setWorkspaceView('agent');setProjectInfoOpen(false);setProjectInfoAttention(false);
        await catalog.refresh();
      }catch(error){setError(t => t('projects.deleteFailed', {error: describeError(t, error)}));}
      finally{setBusy(false);}
    }finally{confirmingAction.current=false;}
  }
  function changeFiles(files: readonly ProjectFile[]) {
    if (!draft || !project || busy) return;
    markBuildStale(); setDraft({ ...draft, revision: project.snapshot.revision + 1, files }); setDirty(true);
  }
  async function showCheckpoints() {
    if (!storage.current || !project || busy) return;
    if (checkpoints !== null) { setCheckpoints(null); return; }
    setBusy(true);
    try { setCheckpoints(await storage.current.listCheckpointSummaries(project.snapshot.projectId)); }
    catch (error) { setError(t => describeError(t, error)); } finally { setBusy(false); }
  }
  async function restoreRevision(revision: number) {
    if (!storage.current || !project || busy || confirmingAction.current) return;
    confirmingAction.current=true;
    try{
      if(!await canLeave())return;
      const checkpoint=checkpoints?.find(item=>item.revision===revision);
      if(!await confirmation.ask({title:checkpoint?t('projects.restoreTitle', {date: updatedTime(checkpoint.updatedAt)}):t('projects.restoreSelectedTitle'),description:t('projects.restoreDescription'),confirmLabel:t('projects.restoreContent')}))return;
      setBusy(true);
      try {
        await retireAgent();
        const next = await storage.current.restoreCheckpoint(project.snapshot.projectId, revision, project.snapshot.revision);
        activate(next); await catalog.refreshLocal();
      } catch (error) { setError(t => describeError(t, error)); } finally { setBusy(false); }
    }finally{confirmingAction.current=false;}
  }
  function addFile() {
    if (!draft) return;
    const path = prompt(t('projects.newFilePrompt'));
    if (path === null) return;
    if (!isProjectPath(path) || draft.files.some(f => f.path === path || f.path.startsWith(path + '/') || path.startsWith(f.path + '/'))) { setError(t => t('projects.invalidFilePath')); return; }
    changeFiles([...draft.files, { path, kind: 'text', text: '' }]); setSelected(path); selectWorkspaceView('resources');
  }
  async function deleteSelectedFile(){
    if(!draft||!project||!file||busy||confirmingAction.current)return;
    const generatedPath=generatedLuaPathForSource(file.path);
    const removedPaths=new Set([file.path,...(generatedPath?[generatedPath]:[])]);
    const remaining=draft.files.filter(item=>!removedPaths.has(item.path)),authored=authoredProjectFiles(remaining);
    const deletesEntry=removedPaths.has(draft.entry);
    if(deletesEntry&&!authored.length){setError(t => t('projects.lastFileError'));return;}
    const nextEntry=deletesEntry?authored[0]!.path:draft.entry;
    confirmingAction.current=true;
    try{
      const generatedNote=generatedPath&&draft.files.some(item=>item.path===generatedPath)?t('projects.deleteGenerated', {path: generatedPath}):'';
      const accepted=await confirmation.ask({title:t('projects.deleteFileTitle', {path: file.path}),description:[deletesEntry?t('projects.replaceEntry', {path: nextEntry}):t('projects.removeFromDraft'),generatedNote,t('projects.removalSaveNote')].filter(Boolean).join(' '),confirmLabel:t('projects.deleteResource')});
      if(!accepted)return;
      markBuildStale();setDraft({...draft,revision:project.snapshot.revision+1,entry:nextEntry,files:remaining});setDirty(true);setSelected(nextEntry);
    }finally{confirmingAction.current=false;}
  }
  async function uploadResources(files: File[]) {
    if (!draft || busy || !files.length) return;
    const current = generation.current;
    setBusy(true); setError('');
    try {
      const updated = await appendResources(draft.files, files);
      if (current === generation.current) changeFiles(updated);
    } catch (error) { setError(t => describeError(t, error)); }
    finally { setBusy(false); }
  }
  async function downloadProject() {
    if (!draft || !project || busy) return;
    setBusy(true); setError('');
    try {
      const bytes = await exportProject(project.name, draft);
      const url = URL.createObjectURL(new Blob([new Uint8Array(bytes)], { type: 'application/zip' }));
      const link = document.createElement('a');
      link.href = url; link.download = `${project.name.replace(/[\\/:*?"<>|\x00-\x1f]/g, '_').slice(0, 100) || 'project'}.zip`;
      link.click(); setTimeout(() => URL.revokeObjectURL(url), 10000);
    } catch (error) { setError(t => describeError(t, error)); }
    finally { setBusy(false); }
  }
  async function restoreBackup(file: File | undefined, dora = false) {
    if (!file || busy || !storage.current || confirmingAction.current) return;
    confirmingAction.current=true;
    try{
      if(!await canLeave())return;
      setBusy(true); setError('');
      try {
        const imported = await (dora ? importDoraProject(file, t('projects.importedName')) : importStudioBackup(file));
        await retireAgent();
        const next = await storage.current.save(imported.name, imported.snapshot, null);
        await catalog.refreshLocal(); activate(next);
      } catch (error) { setError(t => describeError(t, error)); }
      finally { setBusy(false); }
    }finally{confirmingAction.current=false;}
  }
  async function compile() {
    if (!draft || !compiler.current || compiling) return;
    await getBuild(draft);
  }
  function getBuild(snapshot:ProjectSnapshot) {
    const active=pendingBuild.current;
    if(active?.snapshot===snapshot)return active.result;
    if(active)abortCompilation();
    const result=compileSnapshot(snapshot);
    pendingBuild.current={snapshot,result};
    void result.finally(()=>{if(pendingBuild.current?.result===result)pendingBuild.current=null;});
    return result;
  }

  async function resolvePlaytest(snapshot:ProjectSnapshot) {
    if(staticStudio&&hasDoraScriptSources(snapshot)){
      if(artifact?.projectId===snapshot.projectId&&artifact.revision===snapshot.revision)return artifact;
      const built=await getBuild(snapshot);
      if(!built)throw new Error(t('projects.buildFailed'));
      return built;
    }
    const playable=await resolveWorkspaceRuntimeArtifact(snapshot,artifact);
    if(staticStudio&&/\.(tsx?|tl)$/i.test(snapshot.entry)&&(
      /\.(tsx?|tl)$/i.test(playable.entry)||(playable.compilerVersion==='dora-studio-workspace-1'&&(dirty||buildStatus[0]==='projects.staleBuild')))){
      const built=await getBuild(snapshot);
      if(!built)throw new Error(t('projects.buildFailed'));
      return built;
    }
    return playable;
  }

  async function compileSnapshot(input:ProjectSnapshot):Promise<BuildArtifact|undefined> {
    if(!compiler.current)return;
    const current = generation.current, snapshot = structuredClone(input), requestId = crypto.randomUUID();
    const controller = new AbortController(); compileAbort.current = controller;
    setCompiling(true); setBuildStatus(['projects.compiling']); setError(''); setDiagnostics([]);
    try {
      const authoredFiles=authoredProjectFiles(snapshot.files);
      const needsScriptPreflight = authoredFiles.some(file => file.kind === 'text' && (file.path.endsWith('.lua') || (file.path.endsWith('.tl') && !file.path.endsWith('.d.tl'))));
      const preflight = needsScriptPreflight
        ? await prepareTealSnapshot(snapshot, controller.signal)
        : {snapshot, diagnostics: []};
      const needsDoraScriptBuild=staticStudio&&hasDoraScriptSources(snapshot);
      const prepared=needsDoraScriptBuild?await prepareStaticScriptSnapshot(snapshot,preflight.snapshot,controller.signal):preflight.snapshot;
      const response = await fetch(assetURL(studioCompilerResourcesPath), { signal: controller.signal });
      if (!response.ok) throw new Error(t('projects.declarationFailed', { path: studioCompilerResourcesPath }));
      const declarations = await response.json();
      if (current !== generation.current) return;
      const result = await compiler.current.compile({ version: 1, sessionId: session.current, projectId: snapshot.projectId,
        revision: snapshot.revision, requestId, buildId: crypto.randomUUID(), compilerVersion: 'dora-tstl-0.1.0-ts5.9.3',
        type: 'compile', snapshot:prepared, declarations, options: {}, timeoutMs: 30000 }, controller.signal);
      if (result.type === 'compiled' && (needsScriptPreflight||needsDoraScriptBuild)) {
        const composite = {...result.artifact,compilerVersion:result.artifact.compilerVersion + (needsScriptPreflight?'+teal-0.15.3+dora':'') + (needsDoraScriptBuild?'+dora-yue-xml':'')};
        const digest = await crypto.subtle.digest('SHA-256',new TextEncoder().encode(serializeArtifactContent(composite)));
        Object.assign(result.artifact,composite,{sha256:[...new Uint8Array(digest)].map(byte=>byte.toString(16).padStart(2,'0')).join('')});
      }
      if (current !== generation.current) return;
      if (result.type === 'compiled' || result.type === 'compileFailed') {
        const diagnostics = [...preflight.diagnostics, ...result.diagnostics];
        setDiagnostics(diagnostics);
        if (result.type === 'compiled') {
          setArtifact(result.artifact);
          const files = result.artifact.files.length;
          const warnings = diagnostics.filter(item => item.severity === 'warning').length;
          setBuildStatus(warnings ? ['projects.buildSuccessWarnings', {files, warnings}] : ['projects.buildSuccess', {files}]);
          return result.artifact;
        } else {
          setBuildStatus(['projects.buildFailed']);
        }
      }
      else if (result.type === 'cancelled') setBuildStatus(['projects.buildCanceled']);
      else { setBuildStatus(['projects.buildIncomplete']); setError(result.message); }
    } catch (e) { if (current === generation.current&&!controller.signal.aborted) { setError(t => describeError(t, e)); setBuildStatus([e instanceof ScriptBuildError?'projects.buildFailed':'projects.buildIncomplete']); if (e instanceof ScriptBuildError) setDiagnostics(e.diagnostics); } }
    finally { if (current === generation.current) setCompiling(false); }
  }
  function cancel() { abortCompilation(); setBuildStatus(['projects.buildCanceled']); }
  function locate(d: Diagnostic) {
    if (!d.path || !draft?.files.some(f => f.path === d.path && f.kind === 'text')) return;
    setSelected(d.path); selectWorkspaceView('resources');
    requestAnimationFrame(() => { editor.current?.focus(); editor.current?.setSelectionRange(d.start ?? 0, (d.start ?? 0) + (d.length ?? 0)); });
  }
  const splitBounds=()=>{
    const width=workbench.current?.getBoundingClientRect().width??0;
    if(!width)return {width:0,min:.25,max:.72};
    const compact=width<=820,minPreview=compact?270:300,minWorkspace=compact?360:410,gutter=6;
    return {width,min:Math.max(.25,minPreview/width),max:Math.min(.72,(width-minWorkspace-gutter)/width)};
  };
  function setRememberedSplit(next:number){
    const bounds=splitBounds(),value=Math.max(bounds.min,Math.min(Math.max(bounds.min,bounds.max),next));
    setSplitRatio(value);savePreference(splitPreferenceKey,String(value));
  }
  function beginSplitResize(event:ReactPointerEvent<HTMLDivElement>){
    if(matchMedia('(max-width: 800px)').matches)return;
    event.preventDefault();const handle=event.currentTarget;handle.setPointerCapture(event.pointerId);let latest=splitRatio;
    const move=(next:PointerEvent)=>{const rect=workbench.current?.getBoundingClientRect();if(!rect)return;const bounds=splitBounds();latest=Math.max(bounds.min,Math.min(Math.max(bounds.min,bounds.max),(next.clientX-rect.left)/rect.width));setSplitRatio(latest);};
    const finish=()=>{savePreference(splitPreferenceKey,String(latest));handle.removeEventListener('pointermove',move);handle.removeEventListener('pointerup',finish);handle.removeEventListener('pointercancel',finish);};
    handle.addEventListener('pointermove',move);handle.addEventListener('pointerup',finish);handle.addEventListener('pointercancel',finish);
  }
  function resizeWithKeyboard(event:ReactKeyboardEvent<HTMLDivElement>){
    if(event.key!=='ArrowLeft'&&event.key!=='ArrowRight'&&event.key!=='Home')return;
    event.preventDefault();setRememberedSplit(event.key==='Home'?.45:splitRatio+(event.key==='ArrowLeft'?-.03:.03));
  }
  const projectFiles=draft?authoredProjectFiles(draft.files):[];
  const diagnosticErrors=diagnostics.filter(item=>item.severity==='error').length;
  const diagnosticWarnings=diagnostics.filter(item=>item.severity==='warning').length;
  const visibleSelected=draft?(generatedLuaSourcePath(selected,draft.files)??selected):selected;
  const selectedResource = projectFiles.find(f => f.path === visibleSelected);
  const file = useMemo(() => selectedResource && editableResource(selectedResource), [selectedResource]);
  const ideaSynced=Boolean(agentSynced&&agent&&agentSynced.owner===agent&&agentSynced.revision===project?.snapshot.revision);
  const latestIteration=project?.iterations?.at(-1);
  const sessionSnapshot=agent?.controller.getSnapshot();
  const showAgentReconnect=Boolean(project&&accountId&&hasAgent&&preparationFailure&&!isLiveWorkspaceAgent(agent,project.snapshot.projectId));
  const reconnectStatus=dirty?t('projects.saveBeforeReconnect'):t('projects.reconnectFailed');
  const reconnectControl=staticStudio&&!staticConfig?<button onClick={()=>setModelSettingsOpen(true)}>{modelSettingsLabel}</button>:showAgentReconnect?<div className="agent-reconnect-control"><button disabled={busy||dirty||preparingIdea} onClick={()=>void retryIdeaPreparation()}>{t('projects.reconnectAgent')}</button><span role="status">{reconnectStatus}</span></div>:undefined;
	const foreignAgentProject=Boolean(project?.creation&&project.creation.accountId!==accountId);
  const followupReady=Boolean(project?.creation&&!foreignAgentProject&&activeGrantId&&accountId&&hasAgent);
	const startOrMigrateReady=Boolean(project&&(!project.creation||foreignAgentProject)&&accountId&&hasAgent&&selectedGrantId&&!grantLoading&&!grantFailed);
	const followupDisabled=!(project?.creation&&!foreignAgentProject?followupReady:startOrMigrateReady)||busy||sendingFollowup;
	const followupStatus=sendingFollowup?t('projects.sending')
	  :busy?t('projects.savingOrSyncing')
	  :!accountId?t('projects.signedOut')
	  :foreignAgentProject?t('projects.followupCopy')
	  :!hasAgent?t('projects.agentNotConfigured')
	  :staticStudio&&!staticConfig?(locale==='zh'?'在「模型设置」中添加 API Key 即可发送。':'Add your API key in Model settings to send a message.')
	  :!activeGrantId?t('projects.noModelSelected')
	  :undefined;
  const ideaAvailability=!accountId?t('projects.inviteSignIn')
    :!hasAgent?t('projects.agentServiceNotConfigured')
    :grantLoading?t('projects.loadingModels')
    :grantFailed?t('projects.modelLoadFailed')
    :!grantChoices.some(item=>item.enabled)?t('projects.accountHasNoModels')
    :!selectedGrantId?t('projects.chooseModel')
    :t('projects.ideaWillBeSaved');
  const agentComposerSettings={
    planMode:agentWorkMode==='plan',
    models:grantChoices.filter(item=>item.enabled).map(item=>({id:item.grantId,name:`${item.label} · ${item.model}`})),
    ...(activeGrantId?{modelId:activeGrantId}:{}),
    onPlanModeChange:(enabled:boolean)=>setAgentWorkMode(enabled?'plan':'code'),
    ...(modelGrantId?{}:{onModelChange:setChosenGrantId}),
  };
  return <div className={`app-shell${!draft||!project?' home-shell':''}`}>
    <aside className={embeddedStudio ? 'sidebar embedded-sidebar' : 'sidebar'}>
      {!embeddedStudio && <a className="brand" href="#" aria-disabled={busy} aria-label={t('projects.home')} onClick={e => {e.preventDefault();void goHome();}}><img src={assetURL('dora-symbol.svg')} alt="Dora"/><span>Dora<small>STUDIO</small></span></a>}
      <div className="local-label">
        {embeddedStudio && project && draft
          ? <button className="workspace-home" disabled={busy} onClick={() => void goHome()} aria-label={t('projects.backToCreationSpace')}>
              <b aria-hidden="true">←</b> {t('projects.creationSpace')}
            </button>
          : <><i/>{t('projects.creationSpace')}</>}
        <span>ALPHA</span>
      </div>
      <button className="project-start-trigger" disabled={!ready||busy} onClick={()=>setProjectStart('choose')}><span>＋</span><span>{t('projects.newOrImport')}<small>{t('projects.newOrImportDescription')}</small></span></button>
      <div className="section-label">{t('projects.projects')}<span>{catalog.items.length}</span></div>
      <nav aria-label={t('projects.projectList')}>{catalog.items.length ? catalog.items.map(p => {
        const progress=projectOpenProgress?.projectId===p.projectId?projectOpenProgress:undefined,opening=openingProjectId===p.projectId;
        return <button className={`${p.projectId === draft?.projectId ? 'active ' : ''}project-link${opening?' opening':''}`} title={p.projectId} key={p.projectId} disabled={busy} aria-busy={opening} onClick={() => void openCatalogProject(p.projectId)}><span className={opening?'project-opening-spinner':undefined}>{opening?'':'◇'}</span><span>{p.name}<small>{progress?t(progress.label):t('projects.updatedOn', {date: updatedTime(p.updatedAt)})}</small></span>{progress&&<span className="project-link-progress" role="progressbar" aria-label={t('projects.syncProgress', {name: p.name})} aria-valuemin={0} aria-valuemax={100} aria-valuenow={progress.value}><i style={{width:`${progress.value}%`}}/></span>}</button>;
      }) : <p className="muted">{catalog.state==='loading'?t('projects.loadingProjects'):<>{t('projects.noProjects')}<br/>{t('projects.startBlankHint')}</>}</p>}</nav>
      {catalog.state==='failed'&&<p className="project-catalog-status" role="status">{t('projects.remoteCatalogFailed')}</p>}
      {!staticStudio&&<button disabled={!accountId} onClick={()=>setModelSettingsOpen(true)}>{t(accountId?'projects.modelsAndUsage':'projects.modelsAfterSignIn')}</button>}
    </aside>
    <main className={!draft||!project?'home-main':undefined}>
      <header className="topbar">
        <span>{t('workspace')}</span>
        <div className="topbar-controls">{staticStudio&&<button className="static-model-trigger" disabled={busy} onClick={()=>setModelSettingsOpen(true)}>{modelSettingsLabel}</button>}<span className="connection">{ready ? '● ' + t('storageReady') : '○ ' + t('storageConnecting')}</span>{topbarActions}</div>
      </header>
      {error&&<div className="toast-stack">
        {error&&<div className="floating-alert warning" role="alert"><i aria-hidden="true">!</i><span>{typeof error === 'function' ? error(t) : error}</span><div>{dirty&&<button disabled={busy} onClick={()=>void save(true)}>{t('projects.saveCopy')}</button>}<button aria-label={t('projects.closeError')} onClick={()=>setError('')}>×</button></div></div>}
      </div>}
      {!draft || !project ? staticStudio ? <section className="welcome"><h1>Dora Studio</h1>{busy && !ready ? <p role="status">{t('projects.opening')}</p> : <p>{t('projects.localIntro')}</p>}
        <div className="actions"><button className="primary" disabled={!ready||busy} onClick={()=>setProjectStart('create')}>{t('projects.createBlank')}</button>
        <button disabled={!ready||busy} onClick={()=>doraImportInput.current?.click()}>{t('projects.importPackage')}</button></div>
        <form className="idea-form" onKeyDownCapture={preventImeSubmit} onSubmit={event=>{event.preventDefault();if(staticConfig)void createFromIdea();else setModelSettingsOpen(true);}}>
          <label htmlFor="local-game-idea">{t('projects.gameIdea')}</label><textarea id="local-game-idea" value={idea} maxLength={5000} onChange={event=>setIdea(event.target.value)} placeholder={t('projects.ideaExample')}/>
          <div className="idea-form-footer"><span>{staticConfig?.model??(locale==='zh'?'使用自己的模型 API':'Use your own model API')}</span><button className="primary" disabled={!ready||busy||!!staticConfig&&!idea.trim()}>{staticConfig?t('projects.createWithAgent'):modelSettingsLabel}</button></div>
        </form>
      </section> : <section className="welcome"><div className="eyebrow">{t('projects.welcomeEyebrow')}</div><h1>{t('projects.welcomeFirstLine')}<br/>{t('projects.welcomeSecondLine')}<span>{t('projects.welcomeEmphasis')}</span></h1><p>{t('projects.welcomeDescription')}</p><form onKeyDownCapture={preventImeSubmit} className="idea-form" onSubmit={e=>{e.preventDefault();void createFromIdea();}}><label htmlFor="game-idea">{t('projects.gameIdea')}</label><textarea id="game-idea" value={idea} maxLength={5000} onChange={e=>setIdea(e.target.value)} placeholder={t('projects.ideaExample')}/>
        <div className="idea-model-select"><label htmlFor="game-model">{t('projects.creationModel')}</label><div><select id="game-model" aria-label={t('projects.creationModel')} value={selectedGrantId} disabled={!accountId||busy||!!modelGrantId} onChange={event=>setChosenGrantId(event.target.value)}><option value="">{t('projects.selectAuthorizedModel')}</option>{grantChoices.filter(item=>item.enabled).map(item=><option key={item.grantId} value={item.grantId}>{item.label} · {item.model}</option>)}</select><button type="button" disabled={!accountId||grantLoading||busy} onClick={()=>setGrantRefresh(value=>value+1)}>{t('projects.refresh')}</button></div>{accountId&&<small>{grantLoading?t('projects.loadingGrants'):grantFailed?t('projects.grantsFailed'):!grantChoices.some(item=>item.enabled)?t('projects.noGrants'):t('projects.modelPolicy')}</small>}</div>
        <div className="idea-form-footer"><span>{ideaAvailability}</span><button className="primary" disabled={!ready||busy||!accountId||!hasAgent||grantLoading||grantFailed||!selectedGrantId||!idea.trim()}>{preparingIdea?t('projects.creatingWithAgent'):t('projects.createWithAgent')}</button></div></form><div className="welcome-card"><span>✦</span><div><strong>{t('projects.poweredByAgent')}</strong><p>{t('projects.agentWorkflow')}</p></div></div><p className="hint">{t('projects.welcomeImportHint')}</p></section> : <>
        <div className="project-header"><div><h1>{agentConnecting&&<i className="project-agent-spinner" aria-hidden="true"/>}{project.name}</h1><span role="status">{busy ? t('projects.working') : dirty ? t('projects.unsaved') : t('projects.updatedOn', {date: updatedTime(project.updatedAt)})}</span></div><div className="actions"><button className={projectInfoAttention?'attention':''} aria-expanded={projectInfoOpen} onClick={()=>setProjectInfoOpen(true)}>{t(projectInfoAttention?'projects.projectInfoAttention':'projects.projectInfo')}</button><button disabled={busy} onClick={() => void downloadProject()}>{t('projects.downloadZip')}</button><button disabled={busy} onClick={() => void save(true)}>{t('projects.saveCopy')}</button><button className="primary" disabled={!dirty || busy} onClick={() => void save()}>{t('projects.saveProject')}</button></div></div>
        <div ref={workbench} className="studio-workbench" data-workspace-view={workspaceView} style={{'--preview-pane-ratio':`${splitRatio*100}%`} as CSSProperties}>
          <section className="preview-pane" aria-label={t('projects.playtestArea')}>
            <RuntimePreview ref={agentPreview} key={draft.projectId} artifact={artifact} resolveArtifact={()=>resolvePlaytest(draft)} controls={<button className="compile-button" onClick={compiling ? cancel : () => void compile()}>{compiling ? t('projects.cancelCompile') : t('projects.compileProject')}</button>}/>
            <div className="build-status" role="status">{t(...buildStatus)}{artifact && (buildStatus[0] === 'projects.buildSuccess' || buildStatus[0] === 'projects.buildSuccessWarnings') && <span>SHA-256 {artifact.sha256.slice(0, 10)}…</span>}</div>
          </section>
          <div className="workbench-resizer" role="separator" aria-label={t('projects.resizeWorkbench')} aria-orientation="vertical" aria-valuemin={25} aria-valuemax={72} aria-valuenow={Math.round(splitRatio*100)} tabIndex={0} onPointerDown={beginSplitResize} onKeyDown={resizeWithKeyboard} onDoubleClick={()=>setRememberedSplit(.45)}/>
          <section className="workspace-pane" aria-label={t('projects.workspaceArea')}>
            <div className="pane-header workspace-heading"><div className="tabs">{(['agent','resources'] as const).map(view => <button key={view} aria-pressed={workspaceView === view} onClick={() => selectWorkspaceView(view)}>{({resources:t('projects.resources'),agent:'Dora Agent'})[view]}</button>)}</div>{workspaceView === 'resources' && <small>{visibleSelected}</small>}</div>
            {workspaceView === 'resources' && <div className="workspace-code-view workspace-resource-view">
              <div className="code-pane"><div className="files"><div className="section-label">{t('projects.projectResources')}<div className="resource-file-actions"><button aria-label={t('projects.chooseUpload')} disabled={busy} onClick={()=>resourceUploadInput.current?.click()}>⇧</button><button aria-label={t('projects.newFile')} disabled={busy} onClick={addFile}>＋</button></div></div>{projectFiles.map(f => <button aria-label={f.path} title={f.path} key={f.path} className={f.path === visibleSelected ? 'active' : ''} onClick={() => setSelected(f.path)}><span aria-hidden="true">{f.kind === 'text' ? '≡' : '▧'}</span>{f.path}</button>)}</div><div className="editor-pane"><div className="editor-heading"><span>{visibleSelected}</span><div><small>{file?.kind === 'text' ? 'UTF-8' : file?.kind === 'binary'?t('projects.bytes', {count: file.bytes.byteLength}):t('projects.noResource')}</small><button className="delete-resource" disabled={busy||!file} onClick={()=>void deleteSelectedFile()}>{t('projects.delete')}</button></div></div>{file?.kind === 'text' ? <SourceEditor key={draft.projectId + ':' + visibleSelected} editor={editor} path={visibleSelected} label={t('projects.projectCode')} disabled={busy} value={file.text} onChange={text => changeFiles(draft.files.map(f => f.path === visibleSelected ? {path: f.path, kind: 'text', text} : f))}/> : <div className="resource-binary-editor"><ResourcePreview file={file}/></div>}</div></div>
              <div className="diagnostics"><div className="section-label">{t('projects.buildMessages')}<span>{t('projects.diagnosticCounts', {errors: diagnosticErrors, warnings: diagnosticWarnings})}</span></div>{diagnostics.map((d, i) => <button key={i} onClick={() => locate(d)}><span className={`diagnostic-kind ${d.severity}`}>{d.severity==='error'?t('projects.error'):d.severity==='warning'?t('projects.warning'):t('projects.hint')}</span><span>{d.message}<small>{d.path ?? t('projects.compiler')} · {d.code}</small></span></button>)}</div>
            </div>}
            <div className="agent-workspace-view" hidden={workspaceView !== 'agent'}>
              {agent && agent.projectId === project.snapshot.projectId ? <AgentSessionPanel modelGrantId={staticStudio?undefined:activeGrantId} {...(agent.modelQueue?{modelQueue:agent.modelQueue}:{})} controller={agent.controller} busy={busy} {...(showAgentReconnect?{reconnect:{run:()=>void retryIdeaPreparation(),disabled:dirty||preparingIdea,status:reconnectStatus}}:{})} composer={{value:followupPrompt,onChange:setFollowupPrompt,onSubmit:async delivery=>{await (project.creation&&!foreignAgentProject?sendFollowupPrompt(delivery):startProjectAgent());},onInputAction:async(command,content)=>{await sendFollowupPrompt('queue',command,content);},disabled:followupDisabled,busy:sendingFollowup||preparingIdea,...(followupStatus?{status:followupStatus}:{}),placeholder:project.creation&&!foreignAgentProject?t('promptPlaceholder'):t('startAgentPrompt'),submitLabel:`${foreignAgentProject?t('copyAndStart'):project.creation?t('send'):t('startAgent')} ↑`,...(agent.stopTask?{onStop:stopAgentTask,stopping:stoppingAgent}:{}),...agentComposerSettings}} {...(agent.handleQuestionnaire&&activeGrantId&&sessionSnapshot?.state.pendingQuestionnaire?{questionnaire:{submitting:questionnaireSubmitting,onSubmit:(answers:AgentQuestionnaireAnswer[])=>void handleAgentQuestionnaire('respond',sessionSnapshot.state.pendingQuestionnaire!.id,answers),onCancel:()=>void handleAgentQuestionnaire('cancel',sessionSnapshot.state.pendingQuestionnaire!.id)}}:{})} synchronization={agentSyncFailure&&agent.syncProject?{
                run:()=>void syncAgentProject(),disabled:dirty,
                status:agentSyncing?t('projects.retryingSync'):t('projects.agentSyncStatus'),
			  }:undefined} writeback={writebackRecoveryNeeded&&agent.captureProject&&agent.syncProject?{run:()=>void receiveAgentProject(),disabled:dirty||agentBaseline?.owner!==agent,status:t('projects.agentWritebackStatus')}:undefined}/> : <AgentPanel modelGrantId={staticStudio?undefined:activeGrantId} controls={reconnectControl} composer={{value:followupPrompt,onChange:setFollowupPrompt,onSubmit:async delivery=>{await (project.creation&&!foreignAgentProject?sendFollowupPrompt(delivery):startProjectAgent());},onInputAction:async(command,content)=>{await sendFollowupPrompt('queue',command,content);},disabled:followupDisabled,busy:sendingFollowup||preparingIdea,...(followupStatus?{status:followupStatus}:{}),placeholder:project.creation&&!foreignAgentProject?t('promptPlaceholder'):t('startAgentPrompt'),submitLabel:`${foreignAgentProject?t('copyAndStart'):project.creation?t('send'):t('startAgent')} ↑`,...agentComposerSettings}}/>}
            </div>
          </section>
        </div>
      </>}
      <div ref={hostContainer} className="agent-host-runtime" aria-hidden="true" />
      {confirmation.node}
      {modelSettingsOpen&&staticStudio&&<StaticModelSettings config={staticConfig} onChange={next=>void changeLocalModel(next)} onClose={()=>setModelSettingsOpen(false)}/>}
      {modelSettingsOpen&&!staticStudio&&accountId&&
        <ModelSettingsDialog key={accountId} accountId={accountId} modelGrantId={activeGrantId} onClose={()=>setModelSettingsOpen(false)}/>
      }
    </main>
    {project&&draft&&<>
      {projectInfoOpen&&<div className="project-info-backdrop" onMouseDown={event=>{if(event.target===event.currentTarget)setProjectInfoOpen(false);}}/>}
      <aside className={`project-info-drawer ${projectInfoOpen?'open':''}`} role="dialog" aria-modal="true" aria-hidden={!projectInfoOpen} aria-labelledby="project-info-title" inert={!projectInfoOpen}>
        <div className="project-info-heading"><div><small>{t('projects.projectInfo')}</small><h2 id="project-info-title">{project.name}</h2></div><button aria-label={t('projects.closeProjectInfo')} onClick={()=>setProjectInfoOpen(false)}>×</button></div>
        <div className="project-info-body">
          <section><h3>{t('projects.projectName')}</h3><form onKeyDownCapture={preventImeSubmit} className="project-rename" onSubmit={event=>{event.preventDefault();void renameProject();}}><input aria-label={t('projects.renameProject')} maxLength={200} disabled={busy} value={projectNameDraft} onChange={event=>setProjectNameDraft(event.target.value)}/><button disabled={busy||dirty||!projectNameDraft.trim()||projectNameDraft.trim()===project.name}>{t('projects.saveName')}</button></form>{dirty&&<small className="project-info-note">{t('projects.saveBeforeRename')}</small>}</section>
          <section><h3>{t('projects.compatibility')}</h3><ProjectCompatibility snapshot={draft}/></section>
          {!staticStudio&&accountId&&storage.current&&<section><h3>{t('projects.autosave')}</h3><CloudProjectSync key={`${accountId}:${project.snapshot.projectId}`} store={storage.current} accountId={accountId} name={project.name} snapshot={project.snapshot} localUpdatedAt={project.updatedAt} disabled={busy||dirty||Boolean(project.creation&&!ideaSynced&&!preparationFailure)} onResolveRemote={resolveRemoteUpdate} onAttentionChange={setProjectInfoAttention} onSynchronized={()=>void catalog.refreshRemote().catch(()=>{})}/><ProjectBackups accountId={accountId} projectId={project.snapshot.projectId}/></section>}
          <section><h3>{t('projects.history')}</h3><div className="checkpoint-bar"><button disabled={busy} aria-expanded={checkpoints !== null} onClick={() => void showCheckpoints()}>{checkpoints===null?t('projects.showHistory'):t('projects.hideHistory')}</button>{checkpoints !== null && <div aria-label={t('projects.historyList')}>{checkpoints.length ? checkpoints.map(item => <button key={item.revision} disabled={busy} onClick={() => void restoreRevision(item.revision)}>{t('projects.restoreOn', {date: updatedTime(item.updatedAt)})}</button>) : <span>{t('projects.emptyHistory')}</span>}</div>}</div></section>
          <section className="project-danger-zone"><h3>{t('projects.deleteProject')}</h3><p>{t('projects.deleteProjectDescription')}</p><button disabled={busy} onClick={()=>void deleteCurrentProject()}>{t('projects.deleteProject')}</button></section>
        </div>
      </aside>
    </>}
    <input ref={doraImportInput} className="visually-hidden" type="file" accept=".dora,.zip" disabled={!ready||busy} aria-label={t('projects.importDora')} onChange={event=>{const file=event.target.files?.[0];event.target.value='';setProjectStart('closed');void restoreBackup(file,true);}}/>
    <input ref={studioBackupInput} className="visually-hidden" type="file" accept=".zip" disabled={!ready||busy} aria-label={t('projects.restoreStudioZip')} onChange={event=>{const file=event.target.files?.[0];event.target.value='';setProjectStart('closed');void restoreBackup(file);}}/>
    <input ref={resourceUploadInput} className="visually-hidden" type="file" multiple disabled={!draft||busy} aria-label={t('projects.uploadResources')} onChange={event=>{const files=Array.from(event.target.files??[]);event.target.value='';void uploadResources(files);}}/>
    {projectStart!=='closed'&&<div className="project-start-backdrop" onMouseDown={event=>{if(event.target===event.currentTarget)setProjectStart('closed');}}>
      <section className="project-start-sheet" role="dialog" aria-modal="true" aria-labelledby="project-start-title">
        <div className="project-start-heading">
          {projectStart==='create'&&<button className="sheet-back" type="button" onClick={()=>setProjectStart('choose')}>{t('projects.back')}</button>}
          <div><small>DORA STUDIO</small><h2 id="project-start-title">{projectStart==='choose'?t('projects.createOrImportTitle'):t('projects.createTitle')}</h2></div>
          <button className="sheet-close" type="button" aria-label={t('projects.closeProjectStart')} onClick={()=>setProjectStart('closed')}>×</button>
        </div>
        {projectStart==='choose'?<>
          <p className="project-start-intro">{t('projects.createOrImportIntro')}</p>
          <div className="project-start-options">
            <button type="button" onClick={()=>setProjectStart('create')}><span className="option-icon">＋</span><span><strong>{t('projects.createBlank')}</strong><small>{t('projects.typescriptStarter')}</small></span><b>›</b></button>
            <button type="button" className="primary-option" disabled={busy} onClick={()=>doraImportInput.current?.click()}><span className="option-icon">⇧</span><span><strong>{t('projects.importPackage')}</strong><small>{t('projects.importFormats')}</small></span><b>›</b></button>
          </div>
          <div className="project-start-more"><span>{t('projects.migration')}</span><button type="button" disabled={busy} onClick={()=>studioBackupInput.current?.click()}>{t('projects.restoreBackupZip')}</button></div>
          <p className="project-start-note">{t('projects.importNote')}</p>
        </>:<form onKeyDownCapture={preventImeSubmit} className="project-create-form" onSubmit={event=>{event.preventDefault();void create();}}>
          <div className="project-language"><span>TS</span><div><strong>TypeScript</strong><small>{t('projects.defaultLanguage')}</small></div><b>✓</b></div>
          <label htmlFor="project-name">{t('projects.projectName')}</label>
          <input id="project-name" autoFocus placeholder={t('projects.namePlaceholder')} maxLength={200} value={createName} onChange={event=>setCreateName(event.target.value)}/>
          <div className="project-create-actions"><button type="button" onClick={()=>setProjectStart('closed')}>{t('projects.cancel')}</button><button className="primary" disabled={!ready||busy||!createName.trim()}>{busy?t('projects.creating'):t('projects.createAndOpen')}</button></div>
        </form>}
      </section>
    </div>}
  </div>;
}
