import type {StoredAgentFile} from './static-agent-storage';

export async function loadStudioEngineAssets(root:URL,signal:AbortSignal,supportPackage:'support.zip'|'compiler.zip') {
  const options:RequestInit={mode:'same-origin',credentials:'omit',redirect:'error',signal};
  const manifestResponse=await fetch(new URL('assets.json',root),{...options,cache:'no-cache'});
  if(!manifestResponse.ok)throw new Error('Agent assets unavailable (HTTP '+manifestResponse.status+')');
  const index=await manifestResponse.json();
  async function asset(name:string) {
    const record=index.files?.[name];
    if(index.version!==1||!record||!Number.isSafeInteger(record.size)||!/^[a-f0-9]{64}$/.test(record.sha256)){
      throw new Error('Invalid Agent asset manifest');
    }
    const bytes=Uint8Array.from(record.sha256.match(/../g),(hex:string)=>parseInt(hex,16));
    const url=new URL(record.url??name,root);
    url.searchParams.set('v',record.sha256);
    const response=await fetch(url,{...options,integrity:'sha256-'+btoa(String.fromCharCode(...bytes))});
    if(!response.ok)throw new Error(name+' (HTTP '+response.status+')');
    return response;
  }
  const [script,wasm,data,archive]=await Promise.all([
    asset('dora-player-runtime.js').then(r=>r.text()),
    asset('dora-player-runtime.wasm').then(r=>r.blob()),
    asset('dora-player-runtime.data').then(r=>r.blob()),
    asset(supportPackage).then(r=>r.blob()),
    import(/* @vite-ignore */ `${import.meta.env.BASE_URL}web-package.js`),
  ]);
  const reader=(globalThis as unknown as {DoraWebPackage:{
    inspectArchive(file:Blob,options:{projectBackup:true}):Promise<{files:{path:string;data:Uint8Array}[]}>;
  }}).DoraWebPackage;
  const pack=await reader.inspectArchive(archive,{projectBackup:true});
  const entry=pack.files.find(file=>file.path==='manifest.json');
  if(!entry)throw new Error('Agent support manifest missing');
  const manifest=JSON.parse(new TextDecoder().decode(entry.data));
  const files:StoredAgentFile[]=pack.files.filter(file=>file!==entry).map(({path,data})=>({path,bytes:data}));
  const hostHash=index.files?.['static.html']?.sha256;
  if(!/^[a-f0-9]{64}$/.test(hostHash))throw new Error('Invalid Agent host version');
  return {hostHash,engine:{script,wasm,data},support:{manifest,files}};
}
