import {useEffect, useId, useRef, useState, type FormEvent} from 'react';
import {useStudioI18n} from './i18n';
import './static-model-settings.css';

import {normalizeStaticModelEndpoint, type StaticModelConfig} from './static-model-config';
export {normalizeStaticModelEndpoint, type StaticModelConfig} from './static-model-config';

const copy = {
  zh: {
    title: '自带模型 API', close: '关闭', endpoint: 'API 地址', model: '模型 ID', key: 'API Key',
    intro: 'Dora Agent 会将对话和任务涉及的项目内容直接发送至所选模型服务。服务需兼容 Chat Completions、支持工具调用，并允许来自本站的跨域请求（CORS）。',
    keyHint: '密钥只保存在当前标签页内存中，刷新或关闭标签页后清除。',
    keepKey: '留空以沿用当前密钥', newKey: '地址已更改，请输入该地址的密钥。',
    vision: '此模型支持识图',
    destination: '请求地址', save: '使用此模型', clear: '清除配置',
    endpointError: '请输入 HTTPS 基础地址或完整的 Chat Completions 地址。本机服务也可使用 HTTP。',
    modelError: '请输入服务商提供的模型 ID。', keyError: '请输入有效的 API Key。',
  },
  en: {
    title: 'Bring your own model', close: 'Close', endpoint: 'API URL', model: 'Model ID', key: 'API key',
    intro: 'Dora Agent sends your conversation and relevant project content directly to the model service. Choose a Chat Completions service that supports tool calls and allows cross-origin requests (CORS) from this site.',
    keyHint: 'The key stays in memory in this tab. Reloading or closing the tab clears it.',
    keepKey: 'Leave blank to keep the current key', newKey: 'Enter a key for the new endpoint.',
    vision: 'This model supports image inputs',
    destination: 'Request URL', save: 'Use this model', clear: 'Clear configuration',
    endpointError: 'Enter an HTTPS base URL or a full Chat Completions endpoint. A local service may also use HTTP.',
    modelError: 'Enter the model ID supplied by your provider.', keyError: 'Enter a valid API key.',
  },
};

type FieldError = 'endpointError' | 'modelError' | 'keyError';

export function StaticModelSettings({config, onChange, onClose}: {
  config: StaticModelConfig | null;
  onChange: (config: StaticModelConfig | null) => void;
  onClose: () => void;
}) {
  const {locale} = useStudioI18n();
  const t = locale === 'en' ? copy.en : copy.zh;
  const id = useId();
  const dialog = useRef<HTMLDialogElement>(null);
  const [address, setAddress] = useState(config?.endpoint ?? '');
  const [model, setModel] = useState(config?.model ?? '');
  const [key, setKey] = useState('');
  const [vision, setVision] = useState(config?.vision === true);
  const [error, setError] = useState<FieldError | null>(null);
  const endpoint = normalizeStaticModelEndpoint(address);
  const keepKey = !!config && endpoint === config.endpoint;

  useEffect(() => {
    const element = dialog.current!;
    element.showModal();
    return () => element.close();
  }, []);

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const apiKey = key.trim() || (keepKey ? config.apiKey : '');
    const invalid = !endpoint ? 'endpointError' : !model.trim() ? 'modelError' :
      !apiKey || /[\s\x00-\x1F\x7F]/.test(apiKey) ? 'keyError' : null;
    if (invalid || !endpoint) {
      setError(invalid);
      const field = invalid === 'endpointError' ? 'address' : invalid === 'modelError' ? 'model' : 'key';
      const input = event.currentTarget.elements.namedItem(field);
      if (input instanceof HTMLInputElement) input.focus();
      return;
    }
    onChange({endpoint, model: model.trim(), apiKey, vision});
    onClose();
  }

  return <dialog ref={dialog} className="static-model-settings" aria-labelledby={id + '-title'}
    onCancel={event => { event.preventDefault(); onClose(); }}>
    <header>
      <h2 id={id + '-title'}>{t.title}</h2>
      <button type="button" aria-label={t.close} onClick={onClose}>×</button>
    </header>
    <p>{t.intro}</p>
    <form noValidate autoComplete="off" onSubmit={submit}>
      <label>{t.endpoint}
        <input type="url" name="address" autoFocus value={address} required spellCheck={false} placeholder="https://api.example.com/v1"
          aria-invalid={error === 'endpointError'} onChange={event => {
            setAddress(event.target.value); setKey(''); setError(null);
          }}/>
      </label>
      {endpoint && <p className="static-model-destination">{t.destination} <code>{endpoint}</code></p>}
      <label>{t.model}
        <input name="model" value={model} required spellCheck={false} aria-invalid={error === 'modelError'}
          onChange={event => { setModel(event.target.value); setError(null); }}/>
      </label>
      <label className="static-model-vision">
        <input type="checkbox" name="vision" checked={vision} onChange={event => setVision(event.target.checked)}/>{t.vision}
      </label>
      <label>{t.key}
        <input name="key" type="password" autoComplete="off" value={key} required={!keepKey} spellCheck={false}
          placeholder={keepKey ? t.keepKey : undefined} aria-describedby={id + '-key-hint'} aria-invalid={error === 'keyError'}
          onChange={event => { setKey(event.target.value); setError(null); }}/>
      </label>
      <p id={id + '-key-hint'}>{config && !keepKey && endpoint && <>{t.newKey} </>}{t.keyHint}</p>
      {error && <p role="alert">{t[error]}</p>}
      <footer>
        {config && <button type="button" onClick={() => { onChange(null); onClose(); }}>{t.clear}</button>}
        <button type="submit" className="primary">{t.save}</button>
      </footer>
    </form>
  </dialog>;
}
