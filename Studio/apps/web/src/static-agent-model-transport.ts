import {normalizeStaticModelEndpoint, type StaticModelConfig} from './static-model-config';

/** Only the trusted Agent engine sees this model URL and its placeholder token. */
export const staticAgentModelURL = 'https://dora.invalid/agent-host/local/model/byok';
const maxResponseBytes = 64 * 1024 * 1024;

/** The workbench owns the credential. Each request gets a private port so concurrent
 * Agent, compression and subagent calls cannot consume one another's chunks. */
export function serveStaticAgentModel(port: MessagePort, getConfig: () => StaticModelConfig | null,
  signal: AbortSignal, onError?: (message: string) => void): void {
  const requests = new Set<AbortController>();
  function close() {
    for (const request of requests) request.abort();
    port.close();
  }
  if (signal.aborted) { close(); return; }
  signal.addEventListener('abort', close, {once: true});
  port.onmessage = async event => {
    const reply = event.ports[0];
    if (!reply) return;
    const request = new AbortController();
    requests.add(request);
    let reader: ReadableStreamDefaultReader<Uint8Array> | undefined;
    let received = 0;
    let reading = false;
    const finish = () => {
      reply.close();
      requests.delete(request);
      reader?.releaseLock();
    };
    const fail = (message: string) => {
      if (request.signal.aborted) return;
      onError?.(message);
      reply.postMessage({type: 'error', message});
      request.abort();
    };
    request.signal.addEventListener('abort', () => {
      if (signal.aborted) reply.postMessage({type:'error', message:'Model request cancelled.'});
      // A reader may still own a pending read. Cancelling it settles the read.
      if (reader) void reader.cancel().catch(() => {}).finally(finish);
      else finish();
    }, {once: true});
    reply.onmessage = async ({data}) => {
      if (data === 'cancel') { request.abort(); return; }
      if (data !== 'read' || !reader || reading) return;
      reading = true;
      try {
        const {value, done} = await reader.read();
        if (request.signal.aborted) return;
        if (done) { reply.postMessage({type: 'end'}); finish(); return; }
        received += value.byteLength;
        if (received > maxResponseBytes) { fail('Model response exceeded the size limit.'); return; }
        const bytes = value.slice();
        reply.postMessage({type: 'chunk', bytes}, [bytes.buffer]);
      } catch {
        fail('The connection to the model service was interrupted.');
      } finally { reading = false; }
    };
    try {
      const config = getConfig();
      if (!config || !config.apiKey || normalizeStaticModelEndpoint(config.endpoint) !== config.endpoint) {
        fail('Configure the model in Dora Studio before sending a message.'); return;
      }
      if (typeof event.data !== 'string' || event.data.length > 64 * 1024 * 1024) {
        fail('Invalid Agent model request.'); return;
      }
      const body = JSON.parse(event.data);
      if (!body || !Array.isArray(body.messages)) { fail('Invalid Agent model messages.'); return; }
      // Never forward a destination, Authorization header or model ID from project inputs.
      body.model = config.model;
      const response = await fetch(config.endpoint, {
        method: 'POST', mode: 'cors', credentials: 'omit', redirect: 'error', cache: 'no-store',
        referrerPolicy: 'no-referrer', signal: request.signal,
        headers: {'Content-Type': 'application/json', Accept: body.stream ? 'text/event-stream' : 'application/json',
          Authorization: 'Bearer ' + config.apiKey},
        body: JSON.stringify(body),
      });
      if (request.signal.aborted) return;
      if (!response.ok) { fail('The model service returned HTTP ' + response.status + '.'); return; }
      if (!response.body) { fail('The model service returned an empty response.'); return; }
      reader = response.body.getReader();
      reply.postMessage({type: 'headers', status: response.status,
        contentType: response.headers.get('Content-Type') || (body.stream ? 'text/event-stream' : 'application/json')});
    } catch {
      fail('Could not reach the model service. Check its URL, network connection and CORS settings.');
    }
  };
}

/** Install only in the dedicated Agent frame. Unrelated engine loads still use native
 * fetch/XHR. Both Emscripten HTTP paths receive a Response from the same bound port. */
export function installStaticAgentModelTransport(port: MessagePort) {
  const nativeFetch = globalThis.fetch.bind(globalThis);
  const NativeXHR = globalThis.XMLHttpRequest;
  const lifetime = new AbortController();

  const agentFetch: typeof fetch = async (input, init) => {
    const url = input instanceof Request ? input.url : String(input);
    if (url !== staticAgentModelURL) return nativeFetch(input, init);
    const request = new Request(input, init);
    if (request.method !== 'POST') throw new TypeError('Model requests require POST');
    const signal = AbortSignal.any([request.signal, lifetime.signal]);
    signal.throwIfAborted();
    const body = await request.text();
    signal.throwIfAborted();
    return new Promise<Response>((resolve, reject) => {
      const {port1, port2} = new MessageChannel();
      let stream: ReadableStreamDefaultController<Uint8Array> | undefined;
      let read: (() => void) | undefined;
      const finish = () => { signal.removeEventListener('abort', abort); port1.close(); read?.(); };
      const cancel = () => { port1.postMessage('cancel'); finish(); };
      const abort = () => { const reason = signal.reason; reject(reason); stream?.error(reason); cancel(); };
      signal.addEventListener('abort', abort, {once: true});
      port1.onmessage = ({data}) => {
        if (data.type === 'headers') {
          const bodyStream = new ReadableStream<Uint8Array>({
            start(controller) { stream = controller; },
            pull() { return new Promise<void>(done => { read = done; port1.postMessage('read'); }); },
            cancel,
          });
          resolve(new Response(bodyStream, {status: data.status, headers: {'Content-Type': data.contentType}}));
        } else if (data.type === 'chunk') {
          stream?.enqueue(data.bytes);
          read?.(); read = undefined;
        } else if (data.type === 'end') {
          stream?.close(); finish();
        } else if (data.type === 'error') {
          const error = new Error(data.message);
          reject(error); stream?.error(error); finish();
        }
      };
      port.postMessage(body, [port2]);
    });
  };

  // Emscripten uses fetch for streaming posts and native XMLHttpRequest for JSON
  // posts. Route the latter only after open() identifies our one virtual target.
  class AgentXHR extends NativeXHR {
    private local?: {controller: AbortController; state: number; status: number; bytes: ArrayBuffer | null};
    get readyState() { return this.local?.state ?? super.readyState; }
    get status() { return this.local?.status ?? super.status; }
    get response() { return this.local ? this.local.bytes : super.response; }
    get responseURL() { return this.local ? staticAgentModelURL : super.responseURL; }

    open(method: string, url: string | URL, async = true, username: string | null = null, password: string | null = null) {
      this.local?.controller.abort();
      if (String(url) !== staticAgentModelURL) {
        delete this.local;
        super.open(method, url, async, username, password);
        return;
      }
      if (!async || method.toUpperCase() !== 'POST') throw new TypeError('Model requests require asynchronous POST');
      this.local = {controller: new AbortController(), state: 1, status: 0, bytes: null};
      this.dispatchEvent(new Event('readystatechange'));
    }
    setRequestHeader(name: string, value: string) {
      if (!this.local) super.setRequestHeader(name, value);
    }
    send(body?: Document | XMLHttpRequestBodyInit | null) {
      const local = this.local;
      if (!local) { super.send(body); return; }
      const signal = this.timeout ? AbortSignal.any([local.controller.signal, AbortSignal.timeout(this.timeout)]) : local.controller.signal;
      void (async () => {
        let event = 'load';
        try {
          const response = await agentFetch(staticAgentModelURL, {method: 'POST', body: body as BodyInit, signal});
          local.status = response.status; local.state = 2;
          this.dispatchEvent(new Event('readystatechange'));
          local.bytes = await response.arrayBuffer();
        } catch {
          local.status = 0;
          event = signal.aborted ? (signal.reason?.name === 'TimeoutError' ? 'timeout' : 'abort') : 'error';
        }
        if (this.local !== local) return;
        local.state = 4;
        this.dispatchEvent(new Event('readystatechange'));
        this.dispatchEvent(new ProgressEvent(event));
      })();
    }
    abort() { if (this.local) this.local.controller.abort(); else super.abort(); }
  }
  return {fetch: agentFetch, XMLHttpRequest: AgentXHR, close() { lifetime.abort(); port.close(); }};
}
