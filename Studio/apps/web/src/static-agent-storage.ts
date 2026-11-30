import {isProjectPath} from '@dora-studio/contracts';
import {acquireAgentStorage,agentStorageId} from './agent-storage';

export type StoredAgentFile = {path:string; bytes:Uint8Array};
const STORE = 'snapshots';
export const staticAgentOwner = 'static-local';

function validate(files:unknown):StoredAgentFile[] {
  if (!Array.isArray(files)) throw new Error('Invalid Agent storage snapshot');
  const paths = new Set<string>();
  for (const file of files) {
    if (!file || !isProjectPath(file.path) || paths.has(file.path) || !(file.bytes instanceof Uint8Array)) {
      throw new Error('Invalid Agent storage file');
    }
    paths.add(file.path);
  }
  return files;
}

export async function openStaticAgentStorage(projectId:string) {
  const id = await agentStorageId(location.origin,staticAgentOwner,projectId);
  const lock = await acquireAgentStorage(id);
  try {
    const db = await new Promise<IDBDatabase>((resolve,reject)=>{
      const open = indexedDB.open('dora-studio-static-agent',1);
      open.onupgradeneeded = ()=>open.result.createObjectStore(STORE);
      open.onsuccess = ()=>resolve(open.result);
      open.onerror = ()=>reject(open.error);
    });
    function change(action:(store:IDBObjectStore)=>void) {
      return new Promise<void>((resolve,reject)=>{
        const tx = db.transaction(STORE,'readwrite');
        tx.oncomplete = ()=>resolve();
        tx.onabort = ()=>reject(tx.error ?? new Error('Could not save Agent storage'));
        action(tx.objectStore(STORE));
      });
    }
    return {
      async load(){
        const value = await new Promise<unknown>((resolve,reject)=>{
          const req = db.transaction(STORE).objectStore(STORE).get(id);
          req.onsuccess = ()=>resolve(req.result);
          req.onerror = ()=>reject(req.error);
        });
        return validate(value ?? []);
      },
      save(files:unknown){const snapshot=validate(files);return change(store=>{store.put(snapshot,id);});},
      remove(){return change(store=>{store.delete(id);});},
      async close(){db.close();await lock.release();},
    };
  } catch(error) {await lock.release();throw error;}
}
