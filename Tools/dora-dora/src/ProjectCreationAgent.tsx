import {useEffect, useRef, useState} from 'react';
import {Box, Button, Typography} from '@mui/material';
import {useTranslation} from 'react-i18next';
import AgentComposer from './AgentComposer';
import {uploadAgentAttachment} from './AgentAttachments';
import * as Service from './Service';

/** Optional handoff in the template dialog, using the existing composer and uploads. */
export default function ProjectCreationAgent({name, onCreate, onStart, onConfigure, onCreating}: {
	name: string;
	onCreating: (value: boolean) => void;
	onCreate: () => Promise<string>;
	onStart: (root: string, prompt: string) => Promise<boolean>;
	onConfigure: () => void;
}) {
	const {t} = useTranslation();
	const [prompt, setPrompt] = useState('');
	const [choices, setChoices] = useState<Array<{id: string; name: string}>>([]);
	const [selected, setSelected] = useState('');
	const [loading, setLoading] = useState(false);
	const [error, setError] = useState('');
	const creation = useRef<Promise<string> | undefined>(undefined);
	useEffect(() => {
		let active = true;
		const refresh = async () => {
			try {
				const [llm, local] = await Promise.all([Service.listLLMConfigs(), Service.listLocalAgentConfigs()]);
				if (!active) return;
				const items = [
					...(llm.success ? llm.items ?? [] : []).filter(item => item.key.trim() && item.url.trim() && item.model.trim()).map(item => ({id: `llm:${item.id}`, name: `${item.name} · ${item.model}`})),
					...(local.success && local.supported ? local.items ?? [] : []).filter(item => item.verifiedAt).map(item => ({id: `local:${item.id}`, name: `${item.name} · Local`})),
				];
				setChoices(items);
				setSelected(current => {
					const saved = current || window.localStorage.getItem('dora.agent.backendId');
					return items.find(item => item.id === saved)?.id ?? items[0]?.id ?? '';
				});
			} catch { if (active) { setChoices([]); setSelected(''); } }
		};
		void refresh();
		window.addEventListener('llm-configs-changed', refresh);
		window.addEventListener('local-agent-configs-changed', refresh);
		return () => { active = false; window.removeEventListener('llm-configs-changed', refresh); window.removeEventListener('local-agent-configs-changed', refresh); };
	}, []);
	const ensureProject = () => {
		if (!name.trim() || !choices.some(item => item.id === selected)) throw new Error(t('home.agentCreateUnavailable'));
		if (!creation.current) {
			onCreating(true);
			creation.current = onCreate().catch(error => { creation.current = undefined; onCreating(false); throw error; });
		}
		return creation.current;
	};
	return <Box sx={{
		width: '100%', minWidth: 0,
		'& [data-agent-composer-compact]': {
			p: 0, background: 'transparent', '--studio-text-muted': '#aca298',
			'& > div:last-child': {backgroundColor: '#2c2928', borderColor: '#4a433d', pb: 1},
			'& > div:last-child:focus-within': {borderColor: '#b48741'},
			'& textarea': {minHeight: '119px !important', fontSize: '15px !important'},
			'& .MuiSelect-select, & .MuiSelect-icon': {color: '#ffcb64'},
			'& .MuiIconButton-root': {borderRadius: '50%'},
		},
	}}>
		<AgentComposer prompt={prompt} promptPlaceholder={t('home.agentCreatePlaceholder')} onPromptChange={setPrompt} loading={loading} running={false} hideContextUsage
			llmConfigs={choices} llmConfigId={selected || undefined} onLLMConfigChange={value => setSelected(String(value))}
			onUploadAttachment={async (file, id, signal) => uploadAgentAttachment(await ensureProject(), file, id, signal)}
			onSend={async (_delivery, text) => {
				setLoading(true); setError('');
				try {
					const root = await ensureProject();
					window.localStorage.setItem('dora.agent.backendId', selected);
					if (selected.startsWith('llm:')) window.localStorage.setItem('dora.agent.llmConfigId', selected.slice(4));
					return await onStart(root, text ?? prompt.trim());
				} catch (error) { setError(error instanceof Error ? error.message : String(error)); return false; }
				finally { setLoading(false); }
			}} onStop={() => {}} />
		{error && <Typography role="alert" color="error">{error}</Typography>}
		{!choices.length && <Button onClick={onConfigure}>{t('agent.openLLMConfig')}</Button>}
	</Box>;
}
