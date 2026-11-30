import {generatedLuaPathForSource, generatedLuaSourcePath, type ProjectFile, type ProjectSnapshot} from '@dora-studio/contracts';
import {loadStudioEngineAssets} from './static-engine-assets';
import {ScriptBuildError} from './teal-build';

export function hasDoraScriptSources(snapshot:ProjectSnapshot) {
  return snapshot.files.some(file=>file.kind==='text'&&/\.(yue|xml)$/i.test(file.path));
}

/** The dedicated engine includes both native compilers. It receives only a
 * transient project copy and one result port; no game, session or provider is started. */
export async function prepareStaticScriptSnapshot(snapshot:ProjectSnapshot, checked:ProjectSnapshot, signal:AbortSignal):Promise<ProjectSnapshot> {
  const operation=AbortSignal.any([signal,AbortSignal.timeout(120000)]);
  const root=new URL('agent-host/',new URL(import.meta.env.BASE_URL,document.baseURI));
  const assets=await loadStudioEngineAssets(root,operation,'compiler.zip');
  operation.throwIfAborted();
  const targets=new Set(snapshot.files.filter(file=>file.kind==='text'&&/\.(yue|xml)$/i.test(file.path)).map(file=>file.path));
  const remaining=new Set(targets);
  const xmlAssets=new Set<string>();
  const outputs=new Map<string,ProjectFile>();
  const channel=new MessageChannel();
  const frame=document.createElement('iframe');
  frame.hidden=true;
  frame.title='Dora script compiler';
  frame.sandbox.add('allow-scripts');
  frame.referrerPolicy='no-referrer';
  let abort=()=>{};
  try{
    await new Promise<void>((resolve,reject)=>{
      abort=()=>reject(operation.reason);
      operation.addEventListener('abort',abort,{once:true});
      channel.port1.onmessageerror=()=>reject(new Error('Invalid script compiler response'));
      channel.port1.onmessage=({data})=>{
        if(data?.type==='done'){
          if(remaining.size)reject(new Error('Missing Dora script compiler output'));else resolve();
          return;
        }
        if(data?.type==='failed'){reject(new Error(String(data.message)));return;}
        if(!remaining.delete(data?.path)){reject(new Error('Unexpected script compiler target'));return;}
        if(data.type==='diagnostic'){
          reject(new ScriptBuildError(data.message,[{severity:'error',code:'dora-script',path:data.path,message:data.message}]));
        }else if(data.type==='compiled'&&typeof data.code==='string'){
          outputs.set(data.path,{path:generatedLuaPathForSource(data.path)!,kind:'text',text:data.code});
        }else if(data.type==='asset'&&/\.xml$/i.test(data.path)){
          xmlAssets.add(data.path);
        }else reject(new Error('Invalid script compiler output'));
      };
      frame.onload=()=>{
        frame.onload=()=>reject(new Error('Compiler frame navigated'));
        const encoder=new TextEncoder();
        const storage=snapshot.files.map(file=>({path:'studio-project/'+file.path,
          bytes:file.kind==='binary'?file.bytes:encoder.encode(file.text)}));
        frame.contentWindow?.postMessage({type:'dora-static-build',engine:assets.engine,support:assets.support,
          storage,entry:snapshot.entry,targets:[...targets]},'*',[channel.port2]);
      };
      frame.onerror=()=>reject(new Error('Could not load the Dora script compiler'));
      frame.src=new URL('static.html?v='+assets.hostHash,root).href;
      document.body.append(frame);
    });
  }finally{
    operation.removeEventListener('abort',abort);
    frame.remove();
    channel.port1.close();
    channel.port2.close();
  }
  const generated=new Set([...outputs.values()].map(file=>file.path.toLowerCase()));
  const files=new Map(checked.files.filter(file=>!generated.has(file.path.toLowerCase())).map(file=>[file.path,file]));
  // Teal preflight excludes possible generated siblings. A texture atlas or other
  // data XML does not own a Lua output, so retain any handwritten Lua beside it.
  for(const file of snapshot.files){
    if(!/\.lua$/i.test(file.path)||generated.has(file.path.toLowerCase())||files.has(file.path))continue;
    const source=generatedLuaSourcePath(file.path,snapshot.files);
    if(source&&xmlAssets.has(source))files.set(file.path,file);
  }
  for(const file of outputs.values())files.set(file.path,file);
  const entry=outputs.get(checked.entry)?.path??checked.entry;
  return {...checked,entry,files:[...files.values()]};
}
