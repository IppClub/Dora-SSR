import { Box, Button, CircularProgress, Dialog, DialogActions, DialogContent, DialogContentText, DialogTitle, IconButton, InputAdornment, MenuItem, Stack, Tab, Tabs, TextField, Tooltip, Typography } from '@mui/material';
import { useCallback, useEffect, useMemo, useState } from 'react';
import type { ComponentProps, CSSProperties } from 'react';
import { useTranslation } from 'react-i18next';
import AddIcon from '@mui/icons-material/Add';
import DeleteIcon from '@mui/icons-material/Delete';
import EditIcon from '@mui/icons-material/Edit';
import HelpOutlineIcon from '@mui/icons-material/HelpOutline';
import VisibilityIcon from '@mui/icons-material/Visibility';
import VisibilityOffIcon from '@mui/icons-material/VisibilityOff';
import { LLM_PROVIDER_PRESETS } from '../../../Assets/Script/Lib/Agent/Config/ProviderPresets';
import * as Service from './Service';
import { Color } from './Theme';
import { Table, ConfigProvider, theme } from 'antd';
import type { ColumnsType } from 'antd/es/table';
import { MacScrollbar } from 'mac-scrollbar';
import 'mac-scrollbar/dist/mac-scrollbar.css';

import { AgentStorageSettings, EngineAbout, GeneralSettings } from './EngineSettingsPanels';

export type EngineConfigTab = 'agent' | 'general' | 'about';

const tabPanelSx = {
	flex: '1 1 auto',
	minHeight: 0,
	overflowY: 'auto',
	overscrollBehavior: 'contain',
	scrollbarGutter: 'stable',
	scrollbarWidth: 'thin',
	scrollbarColor: 'rgba(255,255,255,0.2) transparent',
	px: {xs: 2, sm: 3},
	pt: 2,
	pb: 2.5,
} as const;

const dialogActionsSx = {
	borderTop: `1px solid ${Color.Line}`,
	px: {xs: 2, sm: 3},
	py: 1,
	'& .MuiButton-text.Mui-disabled': {backgroundColor: 'transparent'},
};

const neutralActionSx = {
	'&:hover': {backgroundColor: Color.SurfaceHover},
};

const primaryActionSx = {
	color: Color.Theme,
	'&:hover': {backgroundColor: Color.ThemeMuted},
};

const deleteActionSx = {
	color: Color.Error,
	'&:hover': {backgroundColor: 'rgba(244, 67, 54, 0.12)'},
};

const inputIconSx = {
	color: Color.Secondary,
	'&:hover': {color: Color.TextPrimary, backgroundColor: Color.SurfaceHover},
};

const tableBorder = 'rgba(255,255,255,0.08)';

interface EngineConfigDialogProps {
	open: boolean;
	onClose: () => void;
	tab: EngineConfigTab;
	onTabChange: (tab: EngineConfigTab) => void;
	workspace: ComponentProps<typeof GeneralSettings>;
}

type Mode = 'create' | 'edit';

type LLMTemplate = {
	id: string;
	label: string;
	url: string;
	model: string;
	contextWindow?: number;
	maxTokens?: number;
	customOptions?: string;
};

type LLMConfigFormState = Omit<Service.LLMConfigItem, "contextWindow" | "temperature" | "maxTokens"> & {
	contextWindow: number | string;
	temperature: number | string;
	maxTokens: number | string;
};

const DEFAULT_CONTEXT_WINDOW = 128000;
const DEFAULT_TEMPERATURE = 0.1;
const DEFAULT_MAX_TOKENS = 64000;

const emptyForm: LLMConfigFormState = {
	id: 0,
	name: '',
	url: '',
	model: '',
	key: '',
	contextWindow: DEFAULT_CONTEXT_WINDOW,
	temperature: DEFAULT_TEMPERATURE,
	maxTokens: DEFAULT_MAX_TOKENS,
	reasoningEffort: '',
	customOptions: '',
};

const inputStyle = {
	"& .MuiInputBase-root": {
		backgroundColor: Color.BackgroundDark,
	},
	// Safari can mispaint a hidden legend inside flex layouts (MUI #46891).
	// Keep its layout box visible; MUI's inner span remains transparent.
	"@supports (-webkit-appearance: none)": {
		"& .MuiOutlinedInput-notchedOutline legend": { visibility: 'visible' },
	},
};

const ConfigHelp = ({label, text}: {label: string; text: string}) => {
	const [open, setOpen] = useState(false);
	return <InputAdornment position="end">
		<Tooltip title={text} describeChild open={open} onOpen={() => setOpen(true)} onClose={() => setOpen(false)} enterTouchDelay={0} leaveTouchDelay={3000}>
			<IconButton size="small" edge="end" aria-label={label} onClick={() => setOpen(true)} sx={inputIconSx}
				onKeyDown={(event) => {
					if (open && event.key === 'Escape') {
						event.stopPropagation();
						setOpen(false);
					}
				}}>
				<HelpOutlineIcon fontSize="small" />
			</IconButton>
		</Tooltip>
	</InputAdornment>;
};

const normalizeFormNumber = (value: unknown, fallback: number) => {
	if (value === null || value === undefined || value === '') return fallback;
	const numberValue = Number(value);
	return Number.isFinite(numberValue) ? numberValue : fallback;
};

const normalizeCustomOptions = (value: unknown) => typeof value === 'string' ? value : '';

const validateCustomOptions = (value: string) => {
	const trimmed = value.trim();
	if (trimmed === '') return true;
	try {
		const parsed = JSON.parse(trimmed);
		return parsed !== null && typeof parsed === 'object' && !Array.isArray(parsed);
	} catch {
		return false;
	}
};

const parseCustomOptionsObject = (value: string): Record<string, unknown> | undefined => {
	const trimmed = value.trim();
	if (trimmed === '') return {};
	try {
		const parsed = JSON.parse(trimmed);
		return parsed !== null && typeof parsed === 'object' && !Array.isArray(parsed)
			? parsed as Record<string, unknown>
			: undefined;
	} catch {
		return undefined;
	}
};

const validateAuxiliaryOptions = (value: string) => {
	const parsed = parseCustomOptionsObject(value);
	if (!parsed) return false;
	const auxiliaryOptions = parsed.auxiliaryOptions;
	if (auxiliaryOptions === undefined) return true;
	return auxiliaryOptions !== null
		&& typeof auxiliaryOptions === 'object'
		&& !Array.isArray(auxiliaryOptions);
};

const BUILTIN_TEMPLATES: LLMTemplate[] = LLM_PROVIDER_PRESETS.map(({name, customOptions, ...preset}) => ({
	...preset,
	label: name,
	customOptions: JSON.stringify(JSON.parse(customOptions), null, 2),
}));

type LocalAgentFormState = {
	id: number;
	name: string;
	provider: Service.LocalAgentProvider;
	executable: string;
	extraArgs: string;
};

const LOCAL_AGENT_TEMPLATES: Record<Service.LocalAgentProvider, {
	name: string;
	icon: string;
	executable: string;
	extraArgs: string[];
	commandPreview: string;
}> = {
	opencode: {
		name: 'OpenCode',
		icon: '/agents/opencode.svg',
		executable: 'opencode',
		extraArgs: [],
		commandPreview: 'opencode run --format json --auto --dir <project> <prompt>',
	},
	codex: {
		name: 'Codex',
		icon: '/agents/codex.svg',
		executable: 'codex',
		extraArgs: ['--skip-git-repo-check'],
		commandPreview: 'codex exec --json --dangerously-bypass-approvals-and-sandbox -C <project> --skip-git-repo-check <prompt>',
	},
	zcode: {
		name: 'ZCode',
		icon: '/agents/zcode.svg',
		executable: 'zcode',
		extraArgs: [],
		commandPreview: 'zcode --prompt <prompt> --json --mode yolo --cwd <project>',
	},
	'claude-code': {
		name: 'Claude Code',
		icon: '/agents/claude.svg',
		executable: 'claude',
		extraArgs: [],
		commandPreview: 'claude -p --output-format stream-json --verbose --dangerously-skip-permissions <prompt>',
	},
};

const LOCAL_AGENT_PROVIDERS: Service.LocalAgentProvider[] = ['opencode', 'codex', 'zcode', 'claude-code'];

const createLocalAgentForm = (provider: Service.LocalAgentProvider): LocalAgentFormState => {
	const template = LOCAL_AGENT_TEMPLATES[provider];
	return {
		id: 0,
		name: template.name,
		provider,
		executable: template.executable,
		extraArgs: template.extraArgs.join('\n'),
	};
};

const EngineConfigDialog = ({ open, onClose, tab, onTabChange, workspace }: EngineConfigDialogProps) => {
	const { t } = useTranslation();
	const [items, setItems] = useState<Service.LLMConfigItem[]>([]);
	const [localItems, setLocalItems] = useState<Service.LocalAgentConfigItem[]>([]);
	const [localSupported, setLocalSupported] = useState(false);
	const [localFormOpen, setLocalFormOpen] = useState(false);
	const [localEditing, setLocalEditing] = useState(false);
	const [localForm, setLocalForm] = useState<LocalAgentFormState>(() => createLocalAgentForm('opencode'));
	const [localVerifying, setLocalVerifying] = useState(false);
	const [loading, setLoading] = useState(false);
	const [error, setError] = useState<string | null>(null);
	const [formOpen, setFormOpen] = useState(false);
	const [developerMode, setDeveloperMode] = useState(false);
	const [mode, setMode] = useState<Mode>('create');
	const [form, setForm] = useState<LLMConfigFormState>(emptyForm);
	const [templateId, setTemplateId] = useState('deepseek');
	const [showApiKey, setShowApiKey] = useState(false);
	const [pendingDelete, setPendingDelete] = useState<Service.LLMConfigItem | null>(null);

	const templates = useMemo(() => [
		...BUILTIN_TEMPLATES,
		{
			id: 'custom',
			label: t('llm.custom'),
			url: '',
			model: ''
		}
	], [t]);

	const loadItems = useCallback(async () => {
		setLoading(true);
		setError(null);
		try {
			const res = await Service.listLLMConfigs();
			if (res.success) {
				const normalized = (res.items ?? []).map((item) => ({
					...item,
					contextWindow: Number(item.contextWindow) > 0 ? Number(item.contextWindow) : DEFAULT_CONTEXT_WINDOW,
					temperature: normalizeFormNumber(item.temperature, DEFAULT_TEMPERATURE),
					maxTokens: Number(item.maxTokens) > 0 ? Number(item.maxTokens) : DEFAULT_MAX_TOKENS,
					reasoningEffort: typeof item.reasoningEffort === 'string' ? item.reasoningEffort : '',
					customOptions: normalizeCustomOptions(item.customOptions),
				}));
				setItems(normalized);
			} else {
				setError(res.message ?? t('llm.loadFailed'));
			}
		} catch {
			setError(t('llm.loadFailed'));
		} finally {
			setLoading(false);
		}
	}, [t]);

	const loadLocalItems = useCallback(async () => {
		try {
			const res = await Service.listLocalAgentConfigs();
			setLocalSupported(res.supported === true);
			if (res.success) setLocalItems(res.items ?? []);
			else setError(res.message ?? t('llm.localLoadFailed'));
		} catch {
			setError(t('llm.localLoadFailed'));
		}
	}, [t]);

	const applyTemplate = useCallback((id: string) => {
		const template = templates.find((item) => item.id === id);
		if (!template) return;
		setTemplateId(id);
		setForm({
			...emptyForm,
			name: template.label,
			url: template.url,
			model: template.model,
			key: '',
			contextWindow: template.contextWindow ?? DEFAULT_CONTEXT_WINDOW,
			temperature: DEFAULT_TEMPERATURE,
			maxTokens: template.maxTokens ?? DEFAULT_MAX_TOKENS,
			reasoningEffort: '',
			customOptions: template.customOptions ?? '',
		});
	}, [templates]);

	useEffect(() => {
		if (open) {
			loadItems();
			loadLocalItems();
			setMode('create');
			applyTemplate('deepseek');
		} else {
			setItems([]);
			setError(null);
			setMode('create');
			setForm(emptyForm);
			setFormOpen(false);
			setShowApiKey(false);
			setPendingDelete(null);
			setLocalItems([]);
			setLocalFormOpen(false);
			setLocalVerifying(false);
		}
	}, [open, loadItems, loadLocalItems, applyTemplate]);

	const openLocalAgent = (provider: Service.LocalAgentProvider) => {
		const existing = localItems.find(item => item.provider === provider && item.verifiedAt)
			?? localItems.find(item => item.provider === provider);
		setError(null);
		setLocalEditing(Boolean(existing));
		setLocalForm(existing ? {
			id: existing.id,
			name: existing.name,
			provider: existing.provider,
			executable: existing.executable,
			extraArgs: existing.extraArgs.join('\n'),
		} : createLocalAgentForm(provider));
		setLocalFormOpen(true);
	};

	const applyLocalAgentTemplate = (provider: Service.LocalAgentProvider) => {
		const next = createLocalAgentForm(provider);
		setLocalForm({...next, id: localForm.id});
	};

	const verifyAndActivateLocal = async () => {
		setLocalVerifying(true);
		setError(null);
		const extraArgs = localForm.extraArgs.split('\n').map(item => item.trim()).filter(Boolean);
		try {
			const saved = await Service.saveLocalAgentConfig({id: localForm.id, name: localForm.name.trim(), provider: localForm.provider, executable: localForm.executable.trim(), extraArgs});
			if (!saved.success || !saved.id) {
				setError(saved.message ?? t('llm.localSaveFailed'));
				return;
			}
			setLocalForm(current => ({...current, id: saved.id!}));
			setLocalEditing(true);
			const verified = await Service.verifyLocalAgentConfig(saved.id);
			await loadLocalItems();
			window.dispatchEvent(new Event('local-agent-configs-changed'));
			if (!verified.success) {
				setError(verified.message ?? t('llm.localVerificationFailed'));
				return;
			}
			setLocalFormOpen(false);
		} finally { setLocalVerifying(false); }
	};

	const removeLocal = async () => {
		if (!localForm.id) return;
		const res = await Service.deleteLocalAgentConfig(localForm.id);
		if (!res.success) {
			setError(res.message ?? t('llm.localSaveFailed'));
			return;
		}
		setLocalFormOpen(false);
		await loadLocalItems();
		window.dispatchEvent(new Event('local-agent-configs-changed'));
	};

	const openCreateForm = () => {
		setDeveloperMode(false);
		setError(null);
		setMode('create');
		applyTemplate(templateId);
		setShowApiKey(false);
		setFormOpen(true);
	};

	const openEditForm = (item: Service.LLMConfigItem) => {
		setMode('edit');
		setForm({
			...item,
			contextWindow: Number(item.contextWindow) > 0 ? Number(item.contextWindow) : DEFAULT_CONTEXT_WINDOW,
			temperature: normalizeFormNumber(item.temperature, DEFAULT_TEMPERATURE),
			maxTokens: Number(item.maxTokens) > 0 ? Number(item.maxTokens) : DEFAULT_MAX_TOKENS,
			reasoningEffort: typeof item.reasoningEffort === 'string' ? item.reasoningEffort : '',
			customOptions: normalizeCustomOptions(item.customOptions),
		});
		setShowApiKey(false);
		setFormOpen(true);
	};

	const onDelete = async (id: number) => {
		const res = await Service.deleteLLMConfig(id);
		if (!res.success) {
			setError(res.message ?? t('llm.saveFailed'));
			return;
		}
		window.dispatchEvent(new Event('llm-configs-changed'));
		loadItems();
	};

	const onSave = async () => {
		const payload = {
			name: form.name.trim(),
			url: form.url.trim(),
			model: form.model.trim(),
			key: form.key.trim(),
			contextWindow: Math.floor(normalizeFormNumber(form.contextWindow, DEFAULT_CONTEXT_WINDOW)),
			temperature: normalizeFormNumber(form.temperature, DEFAULT_TEMPERATURE),
			maxTokens: Math.floor(normalizeFormNumber(form.maxTokens, DEFAULT_MAX_TOKENS)),
			reasoningEffort: (form.reasoningEffort ?? '').trim(),
			customOptions: normalizeCustomOptions(form.customOptions).trim(),
		};
		if (!payload.name || !payload.url || !payload.model || !payload.key) {
			setError(t('llm.validationFailed'));
			return;
		}
		if (!validateCustomOptions(payload.customOptions)) {
			setError(t('llm.customOptionsInvalid'));
			return;
		}
		const visionModel = parseCustomOptionsObject(payload.customOptions)?.visionModel;
		if (visionModel !== undefined && visionModel !== null && typeof visionModel !== 'string') {
			setError(t('llm.visionModelInvalid'));
			return;
		}
		if (!validateAuxiliaryOptions(payload.customOptions)) {
			setError(t('llm.auxiliaryOptionsInvalid'));
			return;
		}
		const res = mode === 'create'
			? await Service.createLLMConfig(payload)
			: await Service.updateLLMConfig({ ...payload, id: form.id });
		if (!res.success) {
			setError(res.code === 'LLM_CONFIG_NAME_EXISTS' ? t('llm.nameExists') : res.message ?? t('llm.saveFailed'));
			return;
		}
		window.dispatchEvent(new Event('llm-configs-changed'));
		await loadItems();
		setFormOpen(false);
		setMode('create');
		applyTemplate('deepseek');
	};

	const columns: ColumnsType<Service.LLMConfigItem> = [
		{ title: t('llm.name'), dataIndex: 'name', key: 'name', ellipsis: {showTitle: true} },
		{ title: t('llm.model'), dataIndex: 'model', key: 'model', ellipsis: {showTitle: true} },
		{
			title: t('llm.contextWindow'),
			dataIndex: 'contextWindow',
			key: 'contextWindow',
			width: 120,
			align: 'right',
			onCell: () => ({style: {fontVariantNumeric: 'tabular-nums'}}),
		},
		{ title: t('llm.url'), dataIndex: 'url', key: 'url', ellipsis: {showTitle: true} },
		{
			title: t('llm.actions'),
			key: 'actions',
			width: 80,
			align: 'right',
			render: (_, record) => (
				<Stack
					direction="row"
					spacing={0}
					alignItems="center"
					justifyContent="flex-end"
				>
					<Tooltip title={t('llm.edit')}>
						<IconButton
							size="small"
							onClick={() => openEditForm(record)}
							sx={{
								color: Color.Secondary,
								"&:hover": {
									backgroundColor: Color.Theme + '22',
								},
							}}
						>
							<EditIcon fontSize="small" />
						</IconButton>
					</Tooltip>
					<Tooltip title={t('llm.delete')}>
						<IconButton
							size="small"
							onClick={() => setPendingDelete(record)}
							sx={{
								color: Color.Secondary,
								"&:hover": {
									backgroundColor: Color.Theme + '22',
								},
							}}
						>
							<DeleteIcon fontSize="small" />
						</IconButton>
					</Tooltip>
				</Stack>
			)
		}
	];

	const isEditing = mode === 'edit';
	const advanced = isEditing || developerMode;

	return (
		<Dialog
			open={open}
			onClose={onClose}
			fullWidth
			maxWidth="md"
			aria-labelledby="engine-config-title"
			closeAfterTransition={false}
			transitionDuration={0}
			slotProps={{
				transition: {appear: false, enter: false, exit: false},
				paper: {
					sx: {
						// Size the dialog from the viewport, independently of tab contents.
						height: 'min(640px, calc(var(--dora-viewport-height, 100dvh) - 32px))',
						maxHeight: 'calc(var(--dora-viewport-height, 100dvh) - 32px)',
						width: 'calc(100% - 32px)',
						m: 2,
						overflow: 'hidden',
					},
				},
			}}
		>
			<DialogTitle id="engine-config-title" sx={{px: {xs: 2, sm: 3}, pb: 1, fontSize: 18, fontWeight: 600}}>{t('settings.engineConfig')}</DialogTitle>
			<Tabs value={tab} onChange={(_, value: EngineConfigTab) => onTabChange(value)} variant="scrollable" aria-label={t('settings.engineConfig')} sx={{
				px: {xs: 2, sm: 3},
				mb: 0,
				flexShrink: 0,
				borderBottom: `1px solid ${Color.Line}`,
				'& .MuiTab-root': {
					textTransform: 'none',
					color: Color.TextSecondary,
					'&.Mui-selected': {color: Color.TextPrimary},
				},
				'& .MuiTabs-indicator': {height: 2, backgroundColor: Color.Theme},
			}}>
				<Tab value="agent" id="engine-config-tab-agent" aria-controls="engine-config-panel-agent" label={t('settings.agentConfig')} />
				<Tab value="general" id="engine-config-tab-general" aria-controls="engine-config-panel-general" label={t('settings.general')} />
				<Tab value="about" id="engine-config-tab-about" aria-controls="engine-config-panel-about" label={t('settings.about')} />
			</Tabs>
			<DialogContent sx={{p: 0, display: 'flex', minHeight: 0, overflow: 'hidden'}}>
				<Box role="tabpanel" id="engine-config-panel-general" aria-labelledby="engine-config-tab-general" hidden={tab !== 'general'} sx={tabPanelSx}>
					{open && tab === 'general' && <GeneralSettings {...workspace} />}
				</Box>
				<Box role="tabpanel" id="engine-config-panel-about" aria-labelledby="engine-config-tab-about" hidden={tab !== 'about'} sx={tabPanelSx}>
					{open && tab === 'about' && <EngineAbout />}
				</Box>
				<Box role="tabpanel" id="engine-config-panel-agent" aria-labelledby="engine-config-tab-agent" hidden={tab !== 'agent'} sx={tabPanelSx}>
					<Stack spacing={3}>
						{error ? <Typography role="alert" color={Color.Error}>{error}</Typography> : null}
						<Stack component="section" aria-labelledby="engine-config-llm-heading" spacing={2}>
							<Stack direction="row" spacing={1} alignItems="center" justifyContent="space-between">
								<Typography component="h3" id="engine-config-llm-heading" variant="subtitle1" fontWeight={600}>{t('llm.llmApiSection')}</Typography>
								<Button variant="text" size="small" startIcon={<AddIcon />} onClick={openCreateForm} sx={primaryActionSx}>
									{t('llm.add')}
								</Button>
							</Stack>
							<ConfigProvider
								theme={{
									algorithm: [theme.darkAlgorithm, theme.compactAlgorithm],
									token: {
										colorBgContainer: Color.BackgroundDark,
										colorBorderSecondary: tableBorder,
									},
									components: {
										Table: {
											headerBg: Color.Background,
											headerColor: Color.TextSecondary,
											rowHoverBg: Color.SurfaceHover,
											borderColor: tableBorder,
										},
										Radio: {
											colorPrimary: Color.Theme + 'aa',
										},
										Checkbox: {
											colorPrimary: Color.Theme + 'aa',
											colorPrimaryHover: Color.Theme,
										}
									}
								}}
							>
								<Box sx={{border: `1px solid ${Color.Line}`, borderRadius: '6px', overflow: 'hidden'}}>
									<MacScrollbar skin="dark" style={{ maxHeight: 360 }}>
										<div style={{ minWidth: 520 }}>
											<Table
												rowKey="id"
												columns={columns}
												dataSource={items}
												loading={loading}
												pagination={false}
												tableLayout="fixed"
												size="small"
												locale={{ emptyText: t('llm.empty') }}
											/>
										</div>
									</MacScrollbar>
								</Box>
							</ConfigProvider>
						</Stack>
						<Stack component="section" aria-labelledby="engine-config-local-heading" spacing={2} sx={{pt: 2, borderTop: `1px solid ${Color.Line}`}}>
							<Typography component="h3" id="engine-config-local-heading" variant="subtitle1" fontWeight={600}>{t('llm.localAgentSection')}</Typography>
							<Typography color={Color.TextSecondary}>{t('llm.localAgentDescription')}</Typography>
							{localSupported ? <Stack sx={{display: 'grid', gridTemplateColumns: {xs: '1fr', sm: 'repeat(2, minmax(0, 1fr))'}, gap: 1}}>
								{LOCAL_AGENT_PROVIDERS.map(provider => {
									const template = LOCAL_AGENT_TEMPLATES[provider];
									const configured = localItems.find(item => item.provider === provider && item.verifiedAt)
										?? localItems.find(item => item.provider === provider);
									const verified = Boolean(configured?.verifiedAt);
									return <Button
										key={provider}
										data-local-agent-card={provider}
										onClick={() => openLocalAgent(provider)}
										sx={{
											minHeight: 88,
											p: 1.25,
											border: `1px solid ${Color.Line}`,
											borderRadius: '10px',
											background: `linear-gradient(145deg, ${Color.SurfaceRaised} 0%, #1b1b1b 72%)`,
											textTransform: 'none',
											justifyContent: 'flex-start',
											boxShadow: '0 1px 0 rgba(255,255,255,0.025) inset, 0 8px 24px rgba(0,0,0,0.12)',
											transition: 'transform 160ms ease, border-color 160ms ease, background-color 160ms ease, box-shadow 160ms ease',
											'&:hover': {
												transform: 'translateY(-2px)',
												borderColor: Color.LineStrong,
												background: `linear-gradient(145deg, #292929 0%, ${Color.SurfaceRaised} 72%)`,
												boxShadow: '0 1px 0 rgba(255,255,255,0.04) inset, 0 12px 28px rgba(0,0,0,0.2)',
											},
										}}
									>
										<Stack direction="row" spacing={1.25} alignItems="center" sx={{width: '100%'}}>
											<Box sx={{
												width: 38,
												height: 38,
												flex: '0 0 auto',
												display: 'grid',
												placeItems: 'center',
												borderRadius: '8px',
												backgroundColor: '#252525',
												border: '1px solid #303030',
											}}>
												<img src={template.icon} alt="" width={30} height={30} />
											</Box>
											<Stack spacing={0.35} alignItems="flex-start" sx={{minWidth: 0, flex: 1}}>
												<Typography color={Color.TextPrimary} fontWeight={600} fontSize={14} noWrap>{template.name}</Typography>
												<Typography variant="caption" color={Color.TextSecondary} noWrap sx={{width: '100%', opacity: 0.72, textAlign: 'left'}}>{verified && configured?.verifiedVersion ? configured.verifiedVersion : configured?.executable ?? template.executable}</Typography>
											</Stack>
											<Stack direction="row" spacing={0.6} alignItems="center" sx={{
												flex: '0 0 auto',
												ml: '8px !important',
												px: {xs: 0.75, sm: 1},
												py: 0.45,
												borderRadius: '999px',
												border: `1px solid ${verified ? 'rgba(112,201,149,0.24)' : Color.Line}`,
												backgroundColor: verified ? 'rgba(112,201,149,0.08)' : 'rgba(255,255,255,0.025)',
											}}>
												<Box sx={{width: 6, height: 6, borderRadius: '50%', backgroundColor: verified ? '#70c995' : configured ? Color.Warning : Color.TextSecondary, boxShadow: verified ? '0 0 0 2px rgba(112,201,149,0.10)' : 'none'}} />
												<Typography variant="caption" color={verified ? '#8ed7aa' : Color.TextSecondary} whiteSpace="nowrap">{verified ? t('llm.localActivated') : configured ? t('llm.localNeedsVerification') : t('llm.localNotConfigured')}</Typography>
											</Stack>
										</Stack>
									</Button>;
								})}
							</Stack> : <Typography color={Color.Warning}>{t('llm.localUnsupported')}</Typography>}
						</Stack>
						{open && tab === 'agent' && <AgentStorageSettings />}
					</Stack>
				</Box>
			</DialogContent>
			<DialogActions sx={dialogActionsSx}>
				<Button variant="text" sx={neutralActionSx} onClick={onClose}>{t('action.close')}</Button>
			</DialogActions>
			<Dialog open={pendingDelete !== null} onClose={() => setPendingDelete(null)} fullWidth maxWidth="xs">
				<DialogTitle>{t('llm.deleteTitle')}</DialogTitle>
				<DialogContent>
					<DialogContentText color={Color.TextPrimary}>
						{t('llm.deleteConfirm', { name: pendingDelete?.name ?? '' })}
					</DialogContentText>
				</DialogContent>
				<DialogActions sx={dialogActionsSx}>
					<Button variant="text" sx={neutralActionSx} onClick={() => setPendingDelete(null)}>{t('action.cancel')}</Button>
					<Button
						variant="text"
						sx={deleteActionSx}
						onClick={async () => {
							const target = pendingDelete;
							setPendingDelete(null);
							if (target) {
								await onDelete(target.id);
							}
						}}
					>
						{t('action.confirm')}
					</Button>
				</DialogActions>
			</Dialog>
			<Dialog open={localFormOpen} onClose={() => setLocalFormOpen(false)} fullWidth maxWidth="sm">
				<DialogTitle>{localEditing ? t('llm.localEditTitle') : t('llm.localCreateTitle')}</DialogTitle>
				<DialogContent><Stack spacing={2} sx={{mt: 1}}>
					<TextField size="small" sx={inputStyle} select label={t('llm.localTemplate')} value={localForm.provider} onChange={event => applyLocalAgentTemplate(event.target.value as Service.LocalAgentProvider)}>{LOCAL_AGENT_PROVIDERS.map(provider => <MenuItem key={provider} value={provider}>{LOCAL_AGENT_TEMPLATES[provider].name}</MenuItem>)}</TextField>
					<TextField size="small" sx={inputStyle} label={t('llm.name')} value={localForm.name} onChange={event => setLocalForm({...localForm, name: event.target.value})} />
					<TextField size="small" sx={inputStyle} label={t('llm.localExecutable')} value={localForm.executable} onChange={event => setLocalForm({...localForm, executable: event.target.value})} helperText={t('llm.localExecutableHint')} />
					<TextField size="small" sx={inputStyle} label={t('llm.localCommandPreview')} value={LOCAL_AGENT_TEMPLATES[localForm.provider].commandPreview} slotProps={{input: {readOnly: true}}} helperText={t('llm.localCommandPreviewHint')} />
					<TextField size="small" sx={inputStyle} label={t('llm.localExtraArgs')} multiline minRows={3} value={localForm.extraArgs} onChange={event => setLocalForm({...localForm, extraArgs: event.target.value})} helperText={t('llm.localExtraArgsHint')} />
				</Stack></DialogContent>
				<DialogActions sx={dialogActionsSx}>
					{localEditing ? <Button variant="text" sx={deleteActionSx} onClick={() => void removeLocal()}>{t('llm.localRemove')}</Button> : null}
					<Button variant="text" sx={neutralActionSx} onClick={() => setLocalFormOpen(false)}>{t('action.cancel')}</Button>
					<Button variant="text" sx={primaryActionSx} disabled={localVerifying || !localForm.name.trim() || !localForm.executable.trim()} onClick={() => void verifyAndActivateLocal()}>{localVerifying ? <CircularProgress size={18} /> : t('llm.localVerifyActivate')}</Button>
				</DialogActions>
			</Dialog>
			<Dialog open={formOpen} onClose={() => setFormOpen(false)} fullWidth maxWidth="sm">
				<DialogTitle>{isEditing ? t('llm.editTitle') : t('llm.createTitle')}</DialogTitle>
				{!isEditing && <Tabs value={developerMode ? 1 : 0} onChange={(_, index) => setDeveloperMode(index === 1)}
					variant="fullWidth" sx={{mx: 3, '& .MuiTabs-indicator': {backgroundColor: Color.Theme}, '& .Mui-selected': {color: Color.Theme}}}>
					<Tab label={t('llm.simpleMode')} />
					<Tab label={t('llm.developerMode')} />
				</Tabs>}
				<DialogContent>
					<Stack spacing={2} sx={{ marginTop: 1 }}>
						{isEditing ? null : (
							<TextField
								select
								label={t(advanced ? 'llm.template' : 'llm.providerLabel')}
								value={templateId}
								onChange={(event) => applyTemplate(event.target.value)}
								fullWidth
								size="small"
								sx={inputStyle}
							>
								{templates.map((template) => (
									<MenuItem key={template.id} value={template.id}>{template.label}</MenuItem>
								))}
							</TextField>
						)}
						{advanced && <>
						<Stack direction="row" spacing={2}>
							<TextField
								label={t('llm.name')}
								value={form.name}
								onChange={(event) => setForm({ ...form, name: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								sx={inputStyle}
							/>
						</Stack>
						<TextField
							label={t('llm.url')}
							value={form.url}
							onChange={(event) => setForm({ ...form, url: event.target.value })}
							fullWidth
							autoComplete="off"
							size="small"
							sx={inputStyle}
						/>
						</>}
						<Stack direction="row" spacing={2}>
							<TextField
								label={t('llm.model')}
								slotProps={{input: {endAdornment: <ConfigHelp label={t('llm.fieldHelp', {field: t('llm.model')})} text={t('llm.functionCallingRequired')} />}}}
								value={form.model}
								onChange={(event) => setForm({ ...form, model: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								sx={inputStyle}
							/>
							{advanced && <TextField
								label={t('llm.contextWindow')}
								value={form.contextWindow}
								onChange={(event) => setForm({ ...form, contextWindow: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								type="number"
								slotProps={{ htmlInput: { min: DEFAULT_CONTEXT_WINDOW, step: 1000 } }}
								sx={inputStyle}
							/>}
						</Stack>
						{advanced && <>
						<TextField
							label={t('llm.visionModel')}
							slotProps={{input: {endAdornment: <ConfigHelp label={t('llm.fieldHelp', {field: t('llm.visionModel')})} text={t('llm.visionModelHelp')} />}}}
							value={typeof parseCustomOptionsObject(form.customOptions ?? '')?.visionModel === 'string' ? parseCustomOptionsObject(form.customOptions ?? '')!.visionModel : ''}
							disabled={parseCustomOptionsObject(form.customOptions ?? '') === undefined}
							onChange={(event) => {
								const options = parseCustomOptionsObject(form.customOptions ?? '');
								if (!options) return;
								if (event.target.value.trim() === '') delete options.visionModel;
								else options.visionModel = event.target.value;
								setForm({...form, customOptions: JSON.stringify(options, null, 2)});
							}}
							fullWidth autoComplete="off" size="small" sx={inputStyle}
						/>
						<Stack direction="row" spacing={2}>
							<TextField
								label={t('llm.temperature')}
								value={form.temperature}
								onChange={(event) => setForm({ ...form, temperature: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								type="number"
								slotProps={{ htmlInput: { min: 0, max: 2, step: 0.1 } }}
								sx={inputStyle}
							/>
							<TextField
								label={t('llm.maxTokens')}
								value={form.maxTokens}
								onChange={(event) => setForm({ ...form, maxTokens: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								type="number"
								slotProps={{ htmlInput: { min: 1, step: 256 } }}
								sx={inputStyle}
							/>
							<TextField
								label={t('llm.reasoningEffort')}
								value={form.reasoningEffort ?? ''}
								onChange={(event) => setForm({ ...form, reasoningEffort: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								sx={inputStyle}
							/>
						</Stack>
						<TextField
							label={t('llm.customOptions')}
							slotProps={{input: {endAdornment: <ConfigHelp label={t('llm.fieldHelp', {field: t('llm.customOptions')})} text={t('llm.customOptionsHelp')} />}}}
							value={form.customOptions ?? ''}
							onChange={(event) => setForm({ ...form, customOptions: event.target.value })}
							fullWidth
							autoComplete="off"
							size="small"
							multiline
							minRows={4}
							placeholder={'{\n  "max_tokens": null,\n  "top_p": 0.95\n}'}
							sx={inputStyle}
						/>
						</>}
						<Stack direction="row" spacing={2}>
							<TextField
								label={t('llm.key')}
								value={form.key}
								onChange={(event) => setForm({ ...form, key: event.target.value })}
								fullWidth
								autoComplete="off"
								size="small"
								type="text"
								slotProps={{
									input: {
										endAdornment: (
											<InputAdornment position="end">
												<IconButton
													edge="end"
													size="small"
													sx={inputIconSx}
													onClick={() => setShowApiKey((value) => !value)}
												>
													{showApiKey ? <VisibilityOffIcon fontSize="small" /> : <VisibilityIcon fontSize="small" />}
												</IconButton>
											</InputAdornment>
										),
									},
									htmlInput: {
										style: showApiKey ? undefined : {
											WebkitTextSecurity: 'disc',
										} as CSSProperties,
									},
								}}
								sx={inputStyle}
							/>
						</Stack>
						{error ? <Typography color={Color.Error}>{error}</Typography> : null}
					</Stack>
				</DialogContent>
				<DialogActions sx={dialogActionsSx}>
					<Button variant="text" sx={neutralActionSx} onClick={() => setFormOpen(false)}>{t('action.close')}</Button>
					<Button onClick={onSave} variant="text" sx={primaryActionSx} disabled={loading}>
						{isEditing ? t('llm.save') : t('llm.create')}
					</Button>
				</DialogActions>
			</Dialog>
		</Dialog>
	);
};

export default EngineConfigDialog;
