import {isProjectPath, type ProjectSnapshot} from '@dora-studio/contracts';
import {type AgentProjectFS} from './agent-project-install';
import {installAgentWasmHost} from './agent-wasm-host';
import type {AgentHostModule} from './agent-wasm-source';
import {installStaticAgentModelTransport} from './static-agent-model-transport';
import type {AgentTypeScriptCompiler} from './agent-tool-build';
import type {AgentScriptCompiler} from './agent-tool-script-build';

type StoredFile = {path:string; bytes:Uint8Array};
type Boot = {
  type:'dora-static-agent'; projectId:string; generation:string; title?:string; model:string; vision?:boolean;
  engine:{script:string; wasm:Blob; data:Blob};
  support:{manifest:unknown; files:StoredFile[]};
  storage:StoredFile[];
};
type BuildBoot = Pick<Boot,'engine'|'support'|'storage'> & {
  type:'dora-static-build'; targets:string[]; entry:string;
};
type Engine = AgentHostModule & {
  FS:AgentProjectFS;
  addRunDependency(id:string):void;
  removeRunDependency(id:string):void;
  doraPrepareRuntime?():Promise<void>;
  doraStartupFailed?:boolean;
  wasmBinary?:Uint8Array;
};

function restoreUser(fs:AgentProjectFS, files:StoredFile[]) {
  fs.mkdirTree('/user');
  const seen=new Set<string>();
  for(const {path,bytes} of files){
    if(!isProjectPath(path)||seen.has(path)||!(bytes instanceof Uint8Array))throw new Error('Invalid Agent storage');
    seen.add(path);
    const absolute='/user/'+path;
    fs.mkdirTree(absolute.slice(0,absolute.lastIndexOf('/')));
    fs.writeFile(absolute,bytes);
  }
}

function captureUser(fs:AgentProjectFS):StoredFile[] {
  const files:StoredFile[]=[];
  const visit=(dir:string)=>{
    for(const name of fs.readdir(dir)){
      if(name==='.'||name==='..')continue;
      const absolute=dir+'/'+name, path=absolute.slice('/user/'.length);
      if(!isProjectPath(path)||name.includes('/'))throw new Error('Invalid Agent storage path');
      const {mode}=fs.lstat(absolute);
      if(fs.isDir(mode))visit(absolute);
      else if(fs.isFile(mode))files.push({path,bytes:new Uint8Array(fs.readFile(absolute))});
      else throw new Error('Unexpected link or special file in Agent storage');
    }
  };
  visit('/user');
  return files;
}

window.addEventListener('message', function connect(event:MessageEvent<Boot|BuildBoot>) {
  if(self.origin!=='null'||window.parent===window||event.source!==window.parent||
    event.origin!==new URL(location.href).origin)return;
  if(!(event.data?.type==='dora-static-agent'&&event.ports.length===3) &&
     !(event.data?.type==='dora-static-build'&&event.ports.length===1))return;
  window.removeEventListener('message',connect);
  const [control,sessionPort,modelPort]=event.ports as [MessagePort,MessagePort,MessagePort];
  const lifetime=new AbortController();
  const fail=(error:unknown)=>{
    if(lifetime.signal.aborted)return;
    lifetime.abort(error);
    control.postMessage({type:'failed',message:error instanceof Error?error.message:String(error)});
  };
  window.addEventListener('pagehide',()=>lifetime.abort(),{once:true});
  control.start();

  function request<T>(type:'persist'|'compile', values:Record<string,unknown>, signal:AbortSignal, transfer:Transferable[]=[]):Promise<T> {
    const id=crypto.randomUUID();
    const operation=AbortSignal.any([signal,lifetime.signal,AbortSignal.timeout(60000)]);
    return new Promise((resolve,reject)=>{
      const cleanup=()=>{
        control.removeEventListener('message',receive);
        operation.removeEventListener('abort',abort);
      };
      const abort=()=>{
        cleanup();
        if(type==='compile')control.postMessage({type:'cancel-compile',id});
        reject(operation.reason);
      };
      const receive=({data}:MessageEvent)=>{
        if(data?.id!==id||data.type!==(type==='persist'?'persisted':'compiled'))return;
        cleanup();
        if(data.error)reject(new Error(String(data.error)));else resolve(data.result);
      };
      if(operation.aborted){reject(operation.reason);return;}
      operation.addEventListener('abort',abort,{once:true});
      control.addEventListener('message',receive);
      try{control.postMessage({type,id,...values},transfer);}catch(error){cleanup();reject(error);}
    });
  }

  async function start(boot:Boot|BuildBoot) {
    if(!boot.support||!Array.isArray(boot.storage))throw new Error('Invalid engine initialization');
    if(boot.type==='dora-static-agent'&&(!boot.projectId||!boot.generation||typeof boot.model!=='string'||!boot.model.trim())){
      throw new Error('Invalid static Agent initialization');
    }
    if(boot.type==='dora-static-build'&&(!Array.isArray(boot.targets)||!boot.targets.every(path=>isProjectPath(path)&&/\.(yue|xml)$/i.test(path)))){
      throw new Error('Invalid compiler targets');
    }
    const transport=boot.type==='dora-static-agent'?installStaticAgentModelTransport(modelPort):undefined;
    if(transport)lifetime.signal.addEventListener('abort',()=>transport.close(),{once:true});
    const [wasm,data]=await Promise.all([boot.engine.wasm.arrayBuffer(),boot.engine.data.arrayBuffer()]);
    let preload:ArrayBuffer|null=data;
    let sync:Promise<unknown>=Promise.resolve();
    const module:Engine={
      canvas:document.querySelector('canvas'), wasmBinary:new Uint8Array(wasm),
      doraSkipAutoMount:true,doraAudioWorklet:false,doraGodotEnabled:false,
      getPreloadedPackage(){const bytes=preload;preload=null;return bytes;},
      preRun:[async ()=>{
        const dependency='static-agent-storage';
        try{
          module.addRunDependency(dependency);
          restoreUser(module.FS,boot.storage);
          boot.storage=[];
          const loader=(globalThis as unknown as {DoraWebLoader:{mountSnapshot(module:Engine,manifest:unknown,files:StoredFile[]):Promise<void>}}).DoraWebLoader;
          await loader.mountSnapshot(module,boot.support.manifest,boot.support.files);
          boot.support.files=[];
          if(boot.type==='dora-static-build'){
            const encode=(text:string)=>new TextEncoder().encode(text);
            module.FS.writeFile('/game/studio-build.json',encode(JSON.stringify({entry:boot.entry,targets:boot.targets})));
          }else if(typeof boot.title==='string'&&boot.title.trim()){
            const config={version:1,projectRoot:'/user/studio-project',title:boot.title.slice(0,200)};
            module.FS.writeFile('/game/studio-host.json',new TextEncoder().encode(JSON.stringify(config)));
          }
          await module.doraPrepareRuntime?.();
          module.removeRunDependency(dependency);
        }catch(error){fail(error);}
      }],
      onRuntimeInitialized(){delete module.wasmBinary;},
      onAbort:fail,
      onExit(code:number){if(!lifetime.signal.aborted)fail(new Error('Agent exited with code '+code));},
      doraSyncUserStorage(){
        if(boot.type==='dora-static-build')return Promise.resolve();
        const next=sync.then(()=>{
          const files=captureUser(module.FS);
          return request('persist',{files},lifetime.signal,files.map(file=>file.bytes.buffer as ArrayBuffer));
        });
        sync=next.catch(()=>undefined);
        return next;
      },
    } as unknown as Engine;
    module.doraStudioAgentEvent=(payload:string)=>{
      try{
        if(typeof payload!=='string'||payload.length>1048576)throw new Error('Invalid Agent bootstrap event');
        const event=JSON.parse(payload);
        if(boot.type==='dora-static-build'){
          if(event?.kind==='done'){control.postMessage({type:'done'});return;}
          if(!boot.targets.includes(event?.path))throw new Error('Unexpected compiler response');
          if(event.kind==='error'){
            control.postMessage({type:'diagnostic',path:event.path,message:String(event.message).slice(0,8192)});
            return;
          }
          if(event.kind==='asset'){control.postMessage({type:'asset',path:event.path});return;}
          if(event.kind!=='compiled')throw new Error('Invalid compiler response');
          const output='/user/studio-project/'+event.path.replace(/\.(yue|xml)$/i,'.lua');
          const code=new TextDecoder('utf-8',{fatal:true}).decode(module.FS.readFile(output));
          control.postMessage({type:'compiled',path:event.path,code});
          return;
        }
        if(event?.kind==='snapshot')return;
        if(event?.kind!=='initialized'||event.projectRoot!=='/user/studio-project'||
          !Number.isSafeInteger(event.sessionId)||event.sessionId<1)throw new Error('Invalid Agent bootstrap identity');
        delete module.doraStudioAgentEvent;
        const compile=<T>(kind:'ts'|'script',snapshot:ProjectSnapshot,path:string,signal:AbortSignal)=>
          request<T>('compile',{kind,snapshot,path},signal);
        const host=installAgentWasmHost(module,window.parent,new URL(location.href).origin,
          {projectId:boot.projectId,generation:boot.generation,sessionId:event.sessionId,projectRoot:event.projectRoot},
          {sessionPort,model:boot.model,vision:boot.vision===true,
            transpile:(...args)=>compile<Awaited<ReturnType<AgentTypeScriptCompiler>>>('ts',...args),
            compileScript:(...args)=>compile<Awaited<ReturnType<AgentScriptCompiler>>>('script',...args)});
        lifetime.signal.addEventListener('abort',()=>host.close(),{once:true});
        control.postMessage({type:'ready',sessionId:event.sessionId});
      }catch(error){fail(error);throw error;}
    };
    Object.assign(globalThis,{Module:module,...(transport?{fetch:transport.fetch,XMLHttpRequest:transport.XMLHttpRequest}:{}),
      doraSetState:(state:string,message?:string)=>{if(state==='faulted')fail(new Error(message||'Agent failed to start'));}});
    const engineURL=URL.createObjectURL(new Blob(['var Module=globalThis.Module;\n',boot.engine.script],{type:'text/javascript'}));
    boot.engine.script='';
    window.addEventListener('error',e=>{if(e.filename===engineURL)fail(e.error||e.message);});
    await import(/* @vite-ignore */ engineURL);
  }
  void start(event.data).catch(fail);
});
