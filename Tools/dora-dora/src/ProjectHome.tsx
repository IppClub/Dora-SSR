import { useState } from 'react';
import { Box, Button, ButtonBase, IconButton, Menu, MenuItem, Stack, Typography, TextField } from '@mui/material';
import FolderOpen from '@mui/icons-material/FolderOpen';
import Add from '@mui/icons-material/Add';
import { useTranslation } from 'react-i18next';
import type { FolderProjectType } from './App';
import type { EntryLaunchInfo, RecentProjectRecord } from './Service';
import { getProjectRoot } from './ProjectListPanel';
import History from '@mui/icons-material/History';
import Search from '@mui/icons-material/Search';
import Sort from '@mui/icons-material/Sort';
import NorthEast from '@mui/icons-material/NorthEast';
import MoreHoriz from '@mui/icons-material/MoreHoriz';
import PlayArrowOutlined from '@mui/icons-material/PlayArrowOutlined';
import cover1 from './project-1.png';
import cover2 from './project-2.png';
import cover3 from './project-3.png';
import tsArt from './template-ts.png';
import tsxArt from './template-tsx.png';
import tealArt from './template-teal.png';
import luaArt from './template-lua.png';
import yueArt from './template-yue.png';
import Info from './Info';
import { isNativeIDE } from './NativeIDERun';
import HomeNavigation, { HomeNavigationProps } from './HomeNavigation';

interface ProjectHomeProps extends Omit<HomeNavigationProps, 'active'> {
	projects: EntryLaunchInfo[];
	workspacePath: string;
	workspaceChanging: boolean;
	workspaceError: string | null;
	onOpenExternalProject: () => void;
	onOpenProject: (entry: EntryLaunchInfo) => void;
	onRunProject: (entry: EntryLaunchInfo) => void;
	onEnterWorkspace: () => void;
	projectTypes: readonly FolderProjectType[];
	recentProjects: RecentProjectRecord[];
	onNewProject: (projectType?: FolderProjectType) => void;
	onReload: () => void;
}

const templateArt: Record<FolderProjectType, [string, string, string]> = {
	Wa: ['Wa', '#79beff', tsArt],
	TypeScript: ['TS', '#79beff', tsArt],
	TSX: ['<>', '#72e1ec', tsxArt],
	Teal: ['Tl', '#52dbb0', tealArt],
	Lua: ['Lu', '#a9b4ff', luaArt],
	YueScript: ['Ys', '#ffcd66', yueArt],
	'Godot 2D': ['2D', '#84ccff', tsArt],
	'Godot 3D': ['3D', '#bfa8ff', tsxArt],
};

const covers = [cover1, cover2, cover3];
type ProjectSort = 'recent' | 'name' | 'name-desc';
interface WorkbenchRecord { sort: ProjectSort; opened: Record<string, number> }
const storageKey = 'dora.projectWorkbench.v1';

function readRecord(): WorkbenchRecord {
	const record: WorkbenchRecord = { sort: 'recent', opened: {} };
	try {
		const saved = JSON.parse(localStorage.getItem(storageKey) ?? 'null');
		if (saved?.sort === 'name' || saved?.sort === 'name-desc') record.sort = saved.sort;
		if (saved?.opened && typeof saved.opened === 'object') {
			for (const [file, time] of Object.entries(saved.opened)) {
				if (typeof time === 'number' && Number.isFinite(time) && time > 0) record.opened[file] = time;
			}
		}
	} catch { /* Local preferences are optional. */ }
	return record;
}

export default function ProjectHome(props: ProjectHomeProps) {
	const { t, i18n } = useTranslation();
	const [query, setQuery] = useState('');
	const [record, setRecord] = useState(readRecord);
	const saveRecord = (next: WorkbenchRecord) => {
		setRecord(next);
		try { localStorage.setItem(storageKey, JSON.stringify(next)); } catch { /* Browsing works without storage. */ }
	};
	const openProject = props.onOpenProject;
	const recent = new Map(props.recentProjects.map(item => [item.projectRoot, item.lastOpenedAt]));
	const lastOpened = (project: EntryLaunchInfo) => recent.get(getProjectRoot(project)) ?? record.opened[project.file] ?? 0;
	const byName = (a: EntryLaunchInfo, b: EntryLaunchInfo) => a.name.localeCompare(b.name, i18n.language) || a.file.localeCompare(b.file);
	const recentProjects = props.projects.filter(project => lastOpened(project) > 0)
		.sort((a, b) => lastOpened(b) - lastOpened(a) || byName(a, b));
	const empty = props.projects.length === 0;
	const resume = recentProjects[0];
	const projectCovers = new Map(props.projects.map((project, index) => [project, project.banner ?? covers[index % covers.length]]));
	const projects = props.projects.filter(project => project.name.toLocaleLowerCase().includes(query.trim().toLocaleLowerCase()))
		.sort((a, b) => record.sort === 'recent'
			? lastOpened(b) - lastOpened(a) || byName(a, b)
			: byName(a, b) * (record.sort === 'name-desc' ? -1 : 1));
	const openedLabel = (project: EntryLaunchInfo) => t('home.openedInBrowser', {
		time: new Date(lastOpened(project)).toLocaleString(i18n.language),
	});
	const [menu, setMenu] = useState<{ anchor: HTMLElement; project: EntryLaunchInfo } | null>(null);
	const canOpenExternalProject = Info.localAccess && ['Windows', 'macOS', 'Linux'].includes(Info.platform) && isNativeIDE();
	const more = (project: EntryLaunchInfo) => <IconButton title={t('home.actions', { name: project.name })} aria-haspopup="menu"
		onClick={event => setMenu({ anchor: event.currentTarget, project })}><MoreHoriz /></IconButton>;
	const metadata = (project: EntryLaunchInfo) => {
		const ext = /\.([^.\\/]+)$/.exec(project.file)?.[1].toLowerCase();
		const language = ext === 'lua' ? 'Lua' : ext === 'ts' || ext === 'tsx' ? 'TypeScript' : ext === 'yue' ? 'YueScript' : '';
		const opened = lastOpened(project);
		if (!opened && !language) return null;
		const minutes = Math.max(0, Math.floor((Date.now() - (opened ?? Date.now())) / 60000));
		const relative = new Intl.RelativeTimeFormat(i18n.language, { numeric: 'auto' });
		const time = minutes >= 1440 ? relative.format(-Math.floor(minutes / 1440), 'day')
			: minutes >= 60 ? relative.format(-Math.floor(minutes / 60), 'hour') : relative.format(-minutes, 'minute');
		return <Typography noWrap className="project-meta" title={opened ? openedLabel(project) : undefined}>
			{[language, opened && t('home.openedInBrowser', { time })].filter(Boolean).join('   ·   ')}
		</Typography>;
	};
	return <Box className="home-page">
		<HomeNavigation active="projects" communityAvailable={props.communityAvailable} onTools={props.onTools} onCommunity={props.onCommunity} onSettings={props.onSettings} />
		<Box component="main" aria-label={t('menu.projects')} className={empty ? "home-width home-empty" : "home-width"}>
			<div className="home-toolbar">
				<h1 aria-label={t('menu.projects')}>{t(empty ? 'home.newProject' : 'home.workbench')}</h1>
				{props.workspacePath && <Typography noWrap variant="body2" color="text.secondary" title={props.workspacePath}
					sx={{ flex: '1 1 240px', textAlign: 'right' }}>
					{t('home.currentDirectory')} <bdi dir="ltr">{props.workspacePath}</bdi>
				</Typography>}
				<div className="home-actions">
					{canOpenExternalProject && <Button startIcon={<FolderOpen />} disabled={props.workspaceChanging} onClick={props.onOpenExternalProject}>{t('home.openExternalProject')}</Button>}
					<Button startIcon={<FolderOpen />} disabled={!props.workspacePath} onClick={props.onEnterWorkspace}>{t('home.enterWorkspace')}</Button>
					<Button data-first-project-new-button="true" startIcon={<Add />} disabled={!props.workspacePath} onClick={() => props.onNewProject()}>{t('home.newProject')}</Button>
				</div>
			</div>
			{props.workspaceError && <Typography role="alert" color="error" sx={{ mb: 3 }}>{t(props.workspaceError)}</Typography>}
			{resume && <section className="home-resume" aria-label={t('home.continueDevelopment')}
				style={{ backgroundImage: `linear-gradient(90deg, #1a1d20 30%, transparent 80%), url("${projectCovers.get(resume)}")` }}>
				<Stack direction="row" gap={1.5} alignItems="center" sx={{ color: '#ffcd60', fontSize: 14, fontWeight: 700 }}>
					<History sx={{ fontSize: 19 }} />{t('home.continueDevelopment')}
				</Stack>
				<Typography component="h2" noWrap title={resume.name}>{resume.name}</Typography>
				{metadata(resume)}
				<div className="home-actions">
					<Button aria-label={t('home.continueDevelopment')} endIcon={<NorthEast />} onClick={() => openProject(resume)}>{t('home.openProject')}</Button>
					<Button startIcon={<PlayArrowOutlined />} onClick={() => props.onRunProject(resume)}>{t('home.runGame')}</Button>
					{more(resume)}
				</div>
			</section>}
			{empty ? <div className="home-grid template-grid">
				{props.projectTypes.map(type => {
					const [badge, color, artwork] = templateArt[type];
					return <ButtonBase key={type} className="template-option" disabled={!props.workspacePath}
						onClick={() => props.onNewProject(type)} aria-label={type}>
						<img src={artwork} alt="" />
						<span style={{ color, backgroundColor: color + '24' }}>{badge}</span>
						<strong>{type}</strong>
						<small>{t(`home.templates.${type}`)}</small>
					</ButtonBase>;
				})}
			</div> : <div className="home-toolbar">
				<h2>{t('home.allProjects')}</h2>
				<div className="home-filters">
					<TextField type="search" size="small" value={query} onChange={event => setQuery(event.target.value)} placeholder={t('home.searchProjects')}
						slotProps={{ input: { startAdornment: <Search /> }, htmlInput: { 'aria-label': t('home.searchProjects') } }} />
					<TextField select size="small" value={record.sort} onChange={event => saveRecord({ ...record, sort: event.target.value as ProjectSort })}
						slotProps={{ input: { startAdornment: <Sort /> }, select: { native: true }, htmlInput: { 'aria-label': t('home.sortProjects') } }}>
						<option value="recent">{t('home.sortRecent')}</option>
						<option value="name">{t('home.sortName')}</option>
						<option value="name-desc">{t('home.sortNameDesc')}</option>
					</TextField>
				</div>
			</div>}
			{empty ? null : projects.length === 0 ? <Box sx={{ py: 10, px: 3, textAlign: 'center', border: '1px dashed #343941', borderRadius: 3 }}>
				<FolderOpen sx={{ fontSize: 40, color: '#fac03d', mb: 2 }} />
				<Typography>{t('home.noSearchResults')}</Typography>
			</Box> : <div role="list" aria-label={t('home.projectList')} className="home-grid">
				{projects.map(project => <div role="listitem" key={project.file} className="project-tile">
					<ButtonBase onClick={() => openProject(project)} aria-label={project.name} className="project-open">
						<img src={projectCovers.get(project)} alt="" />
						<Box sx={{ pl: '18px', pr: '92px', height: 88, display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 0.75 }}>
							<Typography noWrap title={project.name} sx={{ fontWeight: 600, fontSize: 19 }}>{project.name}</Typography>
							{metadata(project)}
						</Box>
					</ButtonBase>
					<div className="project-actions">
						<IconButton title={t('shell.runNamed', { title: project.name })} onClick={() => props.onRunProject(project)}><PlayArrowOutlined /></IconButton>
						{more(project)}
					</div>
				</div>)}
			</div>}
			<Stack direction="row" alignItems="center" justifyContent="space-between" gap={2} sx={{ mt: 3 }}>
				<Typography sx={{ color: '#969da7', fontSize: 12 }}>{empty ? t('menu.noProjects') : <>{t('home.currentDirectory')} · {t('home.localPreferences')}</>}</Typography>
				<Button onClick={props.onReload} sx={{ color: '#bbc0c7', textTransform: 'none' }}>{t('menu.reload')}</Button>
			</Stack>
			<Menu anchorEl={menu?.anchor} open={!!menu} onClose={() => setMenu(null)}>
				<MenuItem onClick={() => { if (menu) openProject(menu.project); setMenu(null); }}>{t('home.openProject')}</MenuItem>
				<MenuItem onClick={() => { if (menu) props.onRunProject(menu.project); setMenu(null); }}>{t('home.runGame')}</MenuItem>
			</Menu>
		</Box>
	</Box>;
}
