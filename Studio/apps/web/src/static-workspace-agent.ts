import {connectAgentSessionPort} from './agent-session-port';
import {bindWorkspaceAgent} from './workspace-agent';
import {openStaticAgentStorage} from './static-agent-storage';
import {serveStaticAgentModel} from './static-agent-model-transport';
import type {StaticModelConfig} from './static-model-config';
import {loadStudioEngineAssets} from './static-engine-assets';
import {compileStaticAgentFile} from './static-agent-compiler';

/** One original WASM Agent per local project. Only its parent owns durable
 * browser storage, compiler Workers and the credential for this tab. */
export async function startStaticWorkspaceAgent(container:HTMLElement,projectId:string,
  getConfig:()=>StaticModelConfig|null,signal:AbortSignal,onError:(message:string)=>void,projectTitle='') {
  // Reading an existing conversation needs its project database only.
  const config=getConfig() ?? {model:'byok',vision:false};
  const storage=await openStaticAgentStorage(projectId);
  const lifetime=new AbortController(),generation=crypto.randomUUID();
  const control=new MessageChannel(),session=new MessageChannel(),model=new MessageChannel();
  const frame=document.createElement('iframe');
  frame.title='Dora Agent';
  frame.sandbox.add('allow-scripts');
  frame.referrerPolicy='no-referrer';
  let release:Promise<void>|undefined;
  function close(reason?:unknown){
    if(release)return;
    lifetime.abort(reason);
    frame.remove();
    for(const channel of [control,session,model]){channel.port1.close();channel.port2.close();}
    release=storage.close();
  }
  const cancelled=AbortSignal.any([signal,AbortSignal.timeout(90000)]);
  const startup=AbortSignal.any([cancelled,lifetime.signal]);
  const abortStartup=()=>close(startup.reason);
  cancelled.addEventListener('abort',abortStartup,{once:true});
  try{
    startup.throwIfAborted();
    const root=new URL('agent-host/',new URL(import.meta.env.BASE_URL,document.baseURI));
    const [assets,files]=await Promise.all([loadStudioEngineAssets(root,startup,'support.zip'),storage.load()]);
    startup.throwIfAborted();
    serveStaticAgentModel(model.port1,getConfig,lifetime.signal,onError);
    const jobs=new Map<string,AbortController>();
    const sessionId=await new Promise<number>((resolve,reject)=>{
      const aborted=()=>reject(startup.reason);
      startup.addEventListener('abort',aborted,{once:true});
      control.port1.onmessageerror=()=>close(new Error('Invalid Agent host message'));
      control.port1.onmessage=async({data})=>{
        if(lifetime.signal.aborted||!data)return;
        if(data.type==='ready'&&Number.isSafeInteger(data.sessionId)&&data.sessionId>0){
          startup.removeEventListener('abort',aborted);resolve(data.sessionId);return;
        }
        if(data.type==='failed'){const reason=new Error(String(data.message).slice(0,1024));reject(reason);close(reason);return;}
        if(typeof data.id!=='string'||data.id.length>128)return;
        if(data.type==='cancel-compile'){jobs.get(data.id)?.abort();return;}
        if(data.type!=='persist'&&data.type!=='compile')return;
        const reply={type:data.type==='persist'?'persisted':'compiled',id:data.id};
        try{
          if(data.type==='persist'){await storage.save(data.files);control.port1.postMessage(reply);}
          else{
            if(!['ts','script'].includes(data.kind)||data.snapshot?.projectId!==projectId||jobs.has(data.id))throw new Error('Invalid compiler request');
            const job=new AbortController();
            jobs.set(data.id,job);
            try{
              const result=await compileStaticAgentFile(data.kind,data.snapshot,data.path,AbortSignal.any([lifetime.signal,job.signal]));
              control.port1.postMessage({...reply,result});
            }finally{jobs.delete(data.id);}
          }
        }catch(error){control.port1.postMessage({...reply,error:error instanceof Error?error.message:'Agent storage or compilation failed'});}
      };
      frame.onload=()=>{
        frame.onload=()=>close(new Error('Agent frame navigated'));
        frame.contentWindow!.postMessage({type:'dora-static-agent',projectId,generation,title:projectTitle,model:config.model,vision:config.vision===true,...assets,storage:files},
          '*',[control.port2,session.port2,model.port2]);
      };
      frame.src=new URL('static.html?v='+assets.hostHash,root).href;
      container.append(frame);
    });
    startup.throwIfAborted();
    const connection=await connectAgentSessionPort(session.port1,{projectId,generation,sessionId},lifetime.signal);
    startup.throwIfAborted();
    return bindWorkspaceAgent(projectId,connection,close,async()=>{
      await connection.persist();
      close();
    },async()=>{await release;});
  }catch(error){close(error);await release;throw error;}
  finally{cancelled.removeEventListener('abort',abortStartup);}
}
