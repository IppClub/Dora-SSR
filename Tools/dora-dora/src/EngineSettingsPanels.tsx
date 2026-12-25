import { useCallback, useEffect, useRef, useState } from 'react';
import { Box, Button, FormControlLabel, MenuItem, Stack, Switch, TextField, Typography } from '@mui/material';
import { useTranslation } from 'react-i18next';
import Info from './Info';
import { isNativeIDE } from './NativeIDERun';
import * as Service from './Service';
import { Color } from './Theme';
import logo from './logo.svg';

// Classic UI exposes workspace actions and native window settings on desktop.
const isDesktopEngine = () => ["Windows", "macOS", "Linux"].includes(Info.platform);
const hasNativeDesktopSettings = () => Info.localAccess && isDesktopEngine() && isNativeIDE();

const actionRow = {direction: 'row', spacing: 1, useFlexGap: true, flexWrap: 'wrap'} as const;
const workspaceActionSx = {
	borderColor: Color.Line,
	'&:hover': {borderColor: Color.LineStrong, backgroundColor: Color.SurfaceHover},
};
const compactSelectSx = {
	minWidth: 160,
};
const settingRow = {direction: 'row', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: 1.5} as const;
const rowDivider = '1px solid rgba(255,255,255,0.06)';
const switchRowSx = {
	justifyContent: 'space-between',
	m: 0,
	width: '100%',
	py: 0.75,
	borderBottom: rowDivider,
};

interface WorkspaceSettingsProps {
	path: string;
	changing: boolean;
	error: string | null;
	onChange: (action: "choose" | "default") => void;
}

function WorkspaceSettings({path, changing, error, onChange}: WorkspaceSettingsProps) {
	const {t} = useTranslation();
	const [status, setStatus] = useState<"copied" | "copyManually" | "openFolderFailed" | null>(null);
	const [opening, setOpening] = useState(false);
	const nativeDesktop = hasNativeDesktopSettings();
	const pathLabel = useRef<HTMLParagraphElement>(null);
	const copy = async () => {
		try {
			if (navigator.clipboard?.writeText) {
				await navigator.clipboard.writeText(path);
				setStatus("copied");
				return;
			}
		} catch {
			// An external IDE may be served over plain HTTP.
		}
		const selection = window.getSelection();
		if (selection && pathLabel.current) {
			const range = document.createRange();
			range.selectNodeContents(pathLabel.current);
			selection.removeAllRanges();
			selection.addRange(range);
			try {
				if (document.execCommand("copy")) {
					selection.removeAllRanges();
					setStatus("copied");
					return;
				}
			} catch {
				// Leave the path selected for manual copying.
			}
		}
		setStatus("copyManually");
	};
	const open = async () => {
		setOpening(true);
		setStatus(null);
		try {
			if (!(await Service.changeEngineSetting({action: "openWorkspace"})).success) {
				setStatus("openFolderFailed");
			}
		} catch {
			setStatus("openFolderFailed");
		} finally {
			setOpening(false);
		}
	};
	return <Stack spacing={1.5}>
		<Typography ref={pathLabel} variant="body2" sx={{
			color: Color.TextSecondary,
			overflowWrap: 'anywhere',
			userSelect: 'text',
			fontFamily: 'ui-monospace, SFMono-Regular, Consolas, monospace',
			fontSize: 13,
			bgcolor: 'rgba(255,255,255,0.03)',
			px: 1.25,
			py: 0.75,
			borderRadius: '6px',
		}}>{path}</Typography>
		{isDesktopEngine() && <Stack {...actionRow}>
			<Button size="small" variant="outlined" sx={workspaceActionSx} disabled={!path} onClick={() => void copy()}>{t("settings.copyPath")}</Button>
			{nativeDesktop && <>
				<Button size="small" variant="outlined" sx={workspaceActionSx} disabled={!path || opening || changing} onClick={() => void open()}>{t("settings.openFolder")}</Button>
				<Button size="small" variant="outlined" sx={workspaceActionSx} disabled={changing} onClick={() => onChange("choose")}>{t("settings.setFolder")}</Button>
				<Button size="small" variant="outlined" sx={workspaceActionSx} disabled={changing} onClick={() => onChange("default")}>{t("settings.useDefault")}</Button>
			</>}
		</Stack>}
		{isDesktopEngine() && !nativeDesktop && <Typography variant="body2" color="text.secondary">{t("settings.nativeIDEOnly")}</Typography>}
		{status && <Typography variant="body2" role="status" color={status === "openFolderFailed" ? Color.Error : "text.secondary"}>{t(`settings.${status}`)}</Typography>}
		{error && <Typography role="alert" variant="body2" color={Color.Error}>{t(error)}</Typography>}
	</Stack>;
}

export function GeneralSettings(workspace: WorkspaceSettingsProps) {
	const {t, i18n} = useTranslation();
	const [busy, setBusy] = useState(false);
	const [failed, setFailed] = useState(false);
	const saveLanguage = async (locale: "en" | "zh-Hans") => {
		setBusy(true);
		setFailed(false);
		try {
			if (!(await Service.changeEngineSetting({action: "locale", value: locale})).success) {
				setFailed(true);
				return;
			}
			Info.locale = locale;
			await i18n.changeLanguage(locale === "en" ? "en" : "zh");
		} catch {
			setFailed(true);
		} finally {
			setBusy(false);
		}
	};
	const sectionStyle = {pt: 2, borderTop: `1px solid ${Color.Line}`};
	return <Stack spacing={2}>
		<Stack spacing={1.5}>
			<Stack {...settingRow}>
				<Typography id="engine-config-language-label" variant="subtitle1" fontWeight={600}>{t("settings.language")}</Typography>
				<TextField select size="small" value={i18n.language?.startsWith("zh") ? "zh-Hans" : "en"}
					disabled={busy || !Info.localAccess} onChange={event => void saveLanguage(event.target.value === "en" ? "en" : "zh-Hans")}
					sx={compactSelectSx} slotProps={{select: {labelId: "engine-config-language-label"}}}>
					<MenuItem value="en">English</MenuItem>
					<MenuItem value="zh-Hans">简体中文</MenuItem>
				</TextField>
			</Stack>
			{!Info.localAccess && <Typography variant="body2" color="text.secondary">{t("settings.localAccessRequired")}</Typography>}
			{failed && <Typography role="alert" color={Color.Error}>{t("settings.saveFailed")}</Typography>}
		</Stack>
		<Stack component="section" aria-labelledby="engine-config-workspace-heading" spacing={1.5} sx={sectionStyle}>
			<Typography component="h3" id="engine-config-workspace-heading" variant="subtitle1" fontWeight={600}>{t("settings.workspace")}</Typography>
			<WorkspaceSettings {...workspace} />
		</Stack>
		{Info.platform === "Android" && Info.localAccess && isNativeIDE() && <AndroidGraphicsSettings />}
		{hasNativeDesktopSettings() && <Stack component="section" aria-labelledby="engine-config-window-heading" spacing={1.5} sx={sectionStyle}>
			<Typography component="h3" id="engine-config-window-heading" variant="subtitle1" fontWeight={600}>{t("settings.window")}</Typography>
			<WindowSettings />
		</Stack>}
	</Stack>;
}

function AndroidGraphicsSettings() {
	const {t} = useTranslation();
	const [graphics, setGraphics] = useState<Service.AndroidGraphics>();
	const [busy, setBusy] = useState(false);
	const [error, setError] = useState<"loadFailed" | "saveFailed">();
	useEffect(() => {
		let disposed = false;
		const load = async () => {
			try {
				const result = await Service.readEngineSettings();
				if (disposed) return;
				if (!result.success) throw new Error();
				setGraphics(result.androidGraphics);
				setError(undefined);
			} catch {
				if (!disposed) setError("loadFailed");
			}
		};
		void load();
		window.addEventListener("focus", load);
		return () => {disposed = true; window.removeEventListener("focus", load);};
	}, []);
	const save = async (renderer: Service.AndroidRenderer) => {
		setBusy(true);
		try {
			if (!(await Service.changeEngineSetting({action: "androidRenderer", value: renderer})).success) throw new Error();
			setGraphics(current => current && {...current, renderer});
			setError(undefined);
		} catch {
			setError("saveFailed");
		} finally {
			setBusy(false);
		}
	};
	const failure = error && <Typography role="alert" color={Color.Error}>{t("settings." + error)}</Typography>;
	if (!graphics) return failure ?? null;
	const actual = graphics.actual === "mobile" ? "Mobile" : graphics.actual === "gl_compatibility" ? "Compatibility" : t("settings.godotNotInitialized");
	return <Stack spacing={1.5} sx={{pt: 2, borderTop: rowDivider}}>
		<Stack {...settingRow}>
			<Typography id="android-renderer-label" fontWeight={600}>{t("settings.renderer")}</Typography>
			<TextField select size="small" sx={compactSelectSx} value={graphics.renderer} disabled={busy}
				slotProps={{select: {labelId: "android-renderer-label"}}}
				onChange={event => void save(event.target.value as Service.AndroidRenderer)}>
				<MenuItem value="auto">{t("settings.rendererAuto")} (OpenGL ES)</MenuItem>
				<MenuItem value="gles">OpenGL ES</MenuItem>
				{graphics.vulkan && <MenuItem value="vulkan">Vulkan</MenuItem>}
			</TextField>
		</Stack>
		<Stack {...settingRow}>
			<Typography>{t("settings.godotRenderingMethod")}</Typography>
			<Typography>{graphics.renderer === "vulkan" ? "Mobile" : "Compatibility"}</Typography>
		</Stack>
		<Typography variant="body2" color="text.secondary">{t("settings.androidGraphicsHint", {backend: graphics.active, method: actual})}</Typography>
		{failure}
	</Stack>;
}

const windowSizes = [[4096, 2160], [2560, 1440], [1920, 1080], [1280, 720], [720, 480], [640, 480], [320, 240]];

function WindowSettings() {
	const {t} = useTranslation();
	const [settings, setSettings] = useState<Service.EngineWindowSettings>();
	const [busy, setBusy] = useState(false);
	const [error, setError] = useState<"loadFailed" | "saveFailed" | null>(null);
	const refresh = useCallback(async () => {
		try {
			const result = await Service.readEngineSettings();
			if (!result.success || !result.window) {
				setError("loadFailed");
				return;
			}
			setSettings(result.window);
		} catch {
			setError("loadFailed");
		}
	}, []);
	useEffect(() => { void refresh(); }, [refresh]);

	const apply = async (
		change: {action: "godotRenderingMethod"; value: Service.GodotRenderingMethod} | {action: "renderer"; value: Service.WindowsRenderer} | {action: "alwaysOnTop" | "fullScreen"; value: boolean} | {action: "windowSize"; width: number; height: number},
	) => {
		setBusy(true);
		setError(null);
		try {
			if (!(await Service.changeEngineSetting(change)).success) {
				setError("saveFailed");
			} else {
				setSettings(current => current && (change.action === "windowSize"
					? {...current, width: change.width, height: change.height, fullScreen: false}
					: {...current, [change.action]: change.value}));
			}
		} catch {
			setError("saveFailed");
		} finally {
			setBusy(false);
		}
	};
	const gl = settings?.activeRenderer?.startsWith("OpenGL");
	const methods = {
		auto: t("settings.followProject"),
		forward_plus: "Forward+",
		mobile: "Mobile",
		gl_compatibility: "Compatibility",
	};
	const actual = settings?.activeGodotRenderingMethod;
	const size = settings ? `${settings.width}×${settings.height}` : "";
	const isPreset = windowSizes.some(([width, height]) => size === `${width}×${height}`);
	return <Stack spacing={1.5}>
		<Typography variant="body2" color="text.secondary">{t("settings.nativeWindowDescription")}</Typography>
		{settings ? <Stack>
			{Info.platform === "Windows" && settings.renderer && <Stack {...settingRow} sx={{py: 1, borderBottom: rowDivider}}>
				<Box>
					<Typography>{t("settings.renderer")}</Typography>
					<Typography variant="body2" color="text.secondary">{t("settings.rendererHint", {active: settings.activeRenderer})}</Typography>
				</Box>
				<TextField select size="small" sx={compactSelectSx} disabled={busy} value={settings.renderer}
					SelectProps={{inputProps: {"aria-label": t("settings.renderer")}}}
					onChange={event => void apply({action: "renderer", value: event.target.value as Service.WindowsRenderer})}>
					<MenuItem value="auto">{t("settings.rendererAuto")}</MenuItem>
					<MenuItem value="d3d12">D3D12</MenuItem>
					<MenuItem value="opengl">OpenGL</MenuItem>
				</TextField>
			</Stack>}
			{Info.platform === "Windows" && settings.godotRenderingMethod && <Stack {...settingRow} sx={{py: 1, borderBottom: rowDivider}}>
				<Box sx={{flex: "1 1 240px"}}>
					<Typography id="godot-rendering-method-label">{t("settings.godotRenderingMethod")}</Typography>
					<Typography variant="body2" color="text.secondary">{t("settings.godotRenderingHint", {method: actual ? methods[actual] : t("settings.godotNotInitialized")})}</Typography>
				</Box>
				<TextField select size="small" sx={compactSelectSx} disabled={busy} value={settings.godotRenderingMethod}
					slotProps={{select: {labelId: "godot-rendering-method-label", renderValue: value => methods[value as Service.GodotRenderingMethod]}}}
					onChange={event => void apply({action: "godotRenderingMethod", value: event.target.value as Service.GodotRenderingMethod})}>
					{Object.entries(methods).map(([value, label]) => {
						const needsGL = value === "gl_compatibility";
						const unavailable = value !== "auto" && gl !== needsGL;
						return <MenuItem key={value} value={value}>
							{unavailable ? t("settings.requiresRenderer", {label, backend: needsGL ? "OpenGL" : "D3D12"}) : label}
						</MenuItem>;
					})}
				</TextField>
			</Stack>}
			<FormControlLabel label={t("settings.alwaysOnTop")} labelPlacement="start" sx={switchRowSx} control={<Switch disabled={busy} checked={settings.alwaysOnTop}
				onChange={event => void apply({action: "alwaysOnTop", value: event.target.checked})} />} />
			<FormControlLabel label={t("settings.fullScreen")} labelPlacement="start" sx={switchRowSx} control={<Switch disabled={busy} checked={settings.fullScreen}
				onChange={event => void apply({action: "fullScreen", value: event.target.checked})} />} />
			<Stack {...settingRow} sx={{py: 0.75}}>
				<Typography id="engine-config-window-size-label">{t("settings.windowSize")}</Typography>
				<TextField select size="small" value={size} disabled={busy}
					sx={{...compactSelectSx, width: 160, '& .MuiSelect-select': {fontVariantNumeric: 'tabular-nums'}}}
					slotProps={{select: {labelId: "engine-config-window-size-label", MenuProps: {sx: {fontVariantNumeric: 'tabular-nums'}}}}}
					onChange={event => {
						const [width, height] = event.target.value.split("×").map(Number);
						void apply({action: "windowSize", width, height});
					}}>
					{!isPreset && <MenuItem value={size} disabled>{size}</MenuItem>}
					{windowSizes.map(([width, height]) => <MenuItem key={width} value={`${width}×${height}`}>{width} × {height}</MenuItem>)}
				</TextField>
			</Stack>
		</Stack> : !error && <Typography role="status">{t("settings.loading")}</Typography>}
		{error && <Typography role="alert" color={Color.Error}>{t(`settings.${error}`)}</Typography>}
	</Stack>;
}

export function AgentStorageSettings() {
	const {t, i18n} = useTranslation();
	const [usage, setUsage] = useState<Service.AgentStorageUsage>();
	const [busy, setBusy] = useState<"read" | "clean" | null>(null);
	const [message, setMessage] = useState<{key: string; count?: number; failed?: number}>();
	const bytes = (value: number) => {
		if (value >= 1024 ** 2) return `${(value / 1024 ** 2).toLocaleString(i18n.language, {maximumFractionDigits: 2})} MiB`;
		if (value >= 1024) return `${(value / 1024).toLocaleString(i18n.language, {maximumFractionDigits: 1})} KiB`;
		return `${value.toLocaleString(i18n.language)} B`;
	};
	const refresh = useCallback(async () => {
		try {
			const result = await Service.agentStorageUsage();
			if (!result.success) throw new Error();
			setUsage(result.usage);
		} catch {
			setUsage(undefined);
			setMessage({key: "storageReadFailed"});
		}
	}, []);
	useEffect(() => {
		setBusy("read");
		void refresh().finally(() => setBusy(null));
	}, [refresh]);
	const clean = async () => {
		setBusy("clean");
		setMessage(undefined);
		try {
			const result = await Service.cleanupAgentStorage();
			setMessage(result.success
				? {key: "storageCleaned", count: result.cleaned, failed: result.failed}
				: {key: result.code === "BUSY" ? "storageBusy" : "storageCleanFailed"});
		} catch {
			setMessage({key: "storageCleanFailed"});
		} finally {
			await refresh();
			setBusy(null);
		}
	};
	const stats = usage && [
		["storageAllocated", bytes(usage.database.allocatedBytes)],
		["storageReusable", bytes(usage.database.freeBytes)],
		["storageMessages", `${usage.records.messages} · ${bytes(usage.payload.messageBytes)}`],
		["storageCheckpoints", `${usage.records.checkpoints} · ${bytes(usage.payload.checkpointStoredBytes)}`],
		["storageCheckpointOriginals", bytes(usage.payload.checkpointRawBytes)],
		["storageSteps", `${usage.records.steps} · ${bytes(usage.payload.stepBytes)}`],
		["storageCandidates", usage.orphanHeavyData.success ? usage.orphanHeavyData.taskCount.toLocaleString(i18n.language) : t("settings.storageReadFailed")],
	];
	return <Stack component="section" aria-labelledby="engine-config-storage-heading" spacing={1.5} sx={{pt: 2, borderTop: `1px solid ${Color.Line}`}}>
		<Typography component="h3" id="engine-config-storage-heading" variant="subtitle1" fontWeight={600}>{t("settings.agentStorage")}</Typography>
		{stats && usage && <Stack component="dl" sx={{m: 0}}>
			{stats.map(([key, value]) => <Stack key={key} direction="row" justifyContent="space-between" gap={2}
				sx={{py: 0.6, '&:not(:last-child)': {borderBottom: rowDivider}}}>
				<Typography variant="body2" component="dt" color="text.secondary">{t(`settings.${key}`)}</Typography>
				<Typography variant="body2" component="dd" sx={{
					m: 0, textAlign: 'right', fontVariantNumeric: 'tabular-nums',
					color: key === "storageCandidates" && usage.orphanHeavyData.success && usage.orphanHeavyData.taskCount > 0
						? Color.Theme : undefined,
				}}>{value}</Typography>
			</Stack>)}
		</Stack>}
		<Typography variant="body2" color="text.secondary">{t(Info.localAccess ? "settings.storageScope" : "settings.localAccessRequired")}</Typography>
		<Stack {...actionRow}>
			<Button size="small" variant="outlined" disabled={!!busy} onClick={() => {
				setMessage(undefined);
				setBusy("read");
				void refresh().finally(() => setBusy(null));
			}}>{t("settings.storageRefresh")}</Button>
			{Info.localAccess && <Button size="small" variant="outlined"
				disabled={!!busy || !usage?.orphanHeavyData.success || usage.orphanHeavyData.taskCount === 0}
				onClick={() => void clean()}>{t("settings.storageClean")}</Button>}
		</Stack>
		{(busy || message) && <Typography variant="body2" role="status">
			{busy === "clean" ? t("settings.storageCleaning") : busy === "read" ? t("settings.loading") : message && t(`settings.${message.key}`, {count: message.count ?? 0, failed: message.failed ?? 0})}
		</Typography>}
	</Stack>;
}

function parseLicenses(text: string) {
	// Split only before a software/license header. A delimiter also occurs inside
	// concurrentqueue's dual-license text, which belongs to the same entry.
	return text.replace(/\r\n/g, "\n").trim()
		.split(/\n--------\n(?=\s*[^\n:]+: [^\n]+)/)
		.filter(entry => entry.trim())
		.map(entry => {
			const section = entry.trim();
			const header = /^([^\n:]+): ([^\n]+)\n/.exec(section);
			return header
				? {name: header[1], license: header[2], text: section.slice(header[0].length).trim()}
				: {name: "", license: "", text: section};
		});
}

export function EngineAbout() {
	const {t} = useTranslation();
	const [licenses, setLicenses] = useState<ReturnType<typeof parseLicenses>>();
	const [failed, setFailed] = useState(false);
	useEffect(() => {
		if (!Info.localAccess) return;
		let active = true;
		void Service.engineLicenses().then(result => {
			if (!active) return;
			const entries = result.success ? parseLicenses(result.licenses) : [];
			if (entries.length) setLicenses(entries);
			else setFailed(true);
		}).catch(() => { if (active) setFailed(true); });
		return () => { active = false; };
	}, []);
	return <Stack spacing={1.5}>
		<Stack {...settingRow}>
			<Box component="img" src={logo} alt="Dora SSR" sx={{height: {xs: 34, sm: 40}, width: 'auto', maxWidth: '100%'}} />
			<Typography variant="body2" color="text.secondary" sx={{ml: 'auto', textAlign: 'right'}}>
				{[Info.version, Info.platform].filter(Boolean).join(' · ')}
			</Typography>
		</Stack>
		<Typography component="h3" variant="subtitle2" sx={{pt: 1.5, borderTop: `1px solid ${Color.Line}`}}>{t("settings.licenses")}</Typography>
		{!Info.localAccess ? <Typography variant="body2" color="text.secondary">{t("settings.localAccessRequired")}</Typography> : licenses ? <Stack>
			{licenses.map(({name, license, text}) => (
				<Stack component="details" key={name} sx={{
					display: 'block', borderBottom: `1px solid ${Color.Line}`,
					'& summary': {cursor: 'pointer', py: 0.85, px: 0.75, overflowWrap: 'anywhere'},
					'& summary:hover': {backgroundColor: Color.SurfaceHover},
					'& summary:focus-visible': {outline: `1px solid ${Color.Theme}`, outlineOffset: -1},
				}}>
					<summary>
						<Typography component="span" variant="body2" color={Color.Theme}>{name || t("settings.licenses")}</Typography>
						{license && <Typography component="span" variant="body2" color="text.secondary" sx={{ml: 1.5}}>{license}</Typography>}
					</summary>
					<Typography component="pre" sx={{
						m: 0, mb: 0.75, py: 1, px: 1.5, whiteSpace: 'pre-wrap', overflowWrap: 'anywhere',
						bgcolor: '#121212', borderRadius: '6px',
						fontFamily: 'monospace', fontSize: 12, userSelect: 'text',
					}}>{text}</Typography>
				</Stack>
			))}
		</Stack> : <Typography role={failed ? "alert" : "status"} color={failed ? Color.Error : "text.secondary"}>{t(failed ? "settings.loadFailed" : "settings.loading")}</Typography>}
	</Stack>;
}
