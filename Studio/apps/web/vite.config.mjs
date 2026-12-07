import { defineConfig, searchForWorkspaceRoot } from 'vite';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
const headers = { 'Cross-Origin-Opener-Policy': 'same-origin', 'Cross-Origin-Embedder-Policy': 'require-corp' };
const apiTarget=process.env.STUDIO_API_URL;
const tls=process.env.STUDIO_TLS_KEY&&process.env.STUDIO_TLS_CERT?{key:readFileSync(process.env.STUDIO_TLS_KEY),cert:readFileSync(process.env.STUDIO_TLS_CERT)}:undefined;
const proxy=apiTarget?{'/api':{target:apiTarget,changeOrigin:false,secure:false}}:undefined;
let engineBuild=process.env.VITE_DORA_ENGINE_BUILD;
if(!engineBuild){
  try{
    const manifest=JSON.parse(readFileSync(new URL('../../../build/studio-runtime/studio-runtime.json',import.meta.url),'utf8'));
    if(typeof manifest.engineBuild==='string'&&manifest.engineBuild)engineBuild=manifest.engineBuild;
  }catch{/* RuntimePreview reports a concrete configuration error in the UI. */}
}
export default defineConfig({ publicDir: '.generated',
  resolve: { dedupe: ['react', 'react-dom'] },
  define:{'import.meta.env.VITE_DORA_ENGINE_BUILD':JSON.stringify(engineBuild??'')},
  server: { port: 8898, strictPort: true, headers, https:tls, proxy, fs:{allow:[
    searchForWorkspaceRoot(process.cwd()),
    fileURLToPath(new URL('../../../Docs/src/languages',import.meta.url)),
    fileURLToPath(new URL('../../../Assets/Script/Lib/Agent/Config/ProviderProfiles.ts',import.meta.url)),
  ]} }, preview: { headers, https:tls, proxy } });
