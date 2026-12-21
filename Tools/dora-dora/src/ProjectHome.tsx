import { useState } from 'react';
import { Box, Button, ButtonBase, Stack, Typography, TextField } from '@mui/material';
import FolderOpen from '@mui/icons-material/FolderOpen';
import Add from '@mui/icons-material/Add';
import { useTranslation } from 'react-i18next';
import type { EntryLaunchInfo } from './Service';
import logo from './logo.svg';
import Info from './Info';
import { isNativeIDE } from './NativeIDERun';

interface ProjectHomeProps {
	projects: EntryLaunchInfo[];
	workspaceReady: boolean;
	workspaceChanging: boolean;
	workspaceError: string | null;
	onOpenExternalProject: () => void;
	communityAvailable: boolean;
	onOpenProject: (entry: EntryLaunchInfo) => void;
	onEnterWorkspace: () => void;
	onNewProject: () => void;
	onReload: () => void;
	onTools: () => void;
	onCommunity: () => void;
	onSettings: () => void;
}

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
	const openProject = (project: EntryLaunchInfo) => {
		saveRecord({ ...record, opened: { ...record.opened, [project.file]: Date.now() } });
		props.onOpenProject(project);
	};
	const byName = (a: EntryLaunchInfo, b: EntryLaunchInfo) => a.name.localeCompare(b.name, i18n.language) || a.file.localeCompare(b.file);
	const recentProjects = props.projects.filter(project => record.opened[project.file] > 0)
		.sort((a, b) => record.opened[b.file] - record.opened[a.file] || byName(a, b));
	const resume = recentProjects[0];
	const projects = props.projects.filter(project => project.name.toLocaleLowerCase().includes(query.trim().toLocaleLowerCase()))
		.sort((a, b) => record.sort === 'recent'
			? (record.opened[b.file] ?? 0) - (record.opened[a.file] ?? 0) || byName(a, b)
			: byName(a, b) * (record.sort === 'name-desc' ? -1 : 1));
	const openedLabel = (project: EntryLaunchInfo) => t('home.openedInBrowser', {
		time: new Date(record.opened[project.file]).toLocaleString(i18n.language),
	});
	const buttonStyle = { color: '#bbc0c7', textTransform: 'none', borderRadius: 2, px: 2 };
	const canOpenExternalProject = Info.localAccess && ['Windows', 'macOS', 'Linux'].includes(Info.platform) && isNativeIDE();
	return <Box sx={{ width: '100%', height: '100%', overflow: 'auto', bgcolor: '#121416', color: '#f0f1f3' }}>
		<Box component="header" sx={{ borderBottom: '1px solid #292d32', px: { xs: 2, md: 5 } }}>
			<Stack direction="row" alignItems="center" flexWrap="wrap" sx={{ maxWidth: 1280, minHeight: 76, mx: 'auto', gap: { xs: 1, md: 5 }, py: 1 }}>
				<Stack direction="row" alignItems="center" spacing={1.5} sx={{ mr: { xs: 0, md: 2 } }}>
					<img src={logo} alt="Dora SSR" width={112} height={36} />
				</Stack>
				<Stack component="nav" aria-label={t('home.navigation')} direction="row" flexWrap="wrap" spacing={0.5}>
					<Button aria-current="page" sx={{ ...buttonStyle, color: '#fac03d', bgcolor: '#fac03d12' }}>{t('menu.projects')}</Button>
					{props.communityAvailable && <Button onClick={props.onCommunity} sx={buttonStyle}>{t('home.community')}</Button>}
					<Button onClick={props.onTools} sx={buttonStyle}>{t('menu.tools')}</Button>
					<Button onClick={props.onSettings} sx={buttonStyle}>{t('home.settings')}</Button>
				</Stack>
			</Stack>
		</Box>
		<Box component="main" aria-label={t('menu.projects')} sx={{ maxWidth: 1280, mx: 'auto', px: { xs: 2, md: 5 }, py: { xs: 3, md: 6 } }}>
			<Stack direction="row" alignItems="center" justifyContent="space-between" flexWrap="wrap" gap={2} sx={{ mb: 4 }}>
				<Box>
					<Typography component="h1" sx={{ fontSize: 30, fontWeight: 700 }}>{t('menu.projects')}</Typography>
					<Typography sx={{ color: '#969da7', mt: 1, fontSize: 14 }}>{t('home.description')}</Typography>
				</Box>
				<Stack direction="row" gap={1} flexWrap="wrap">
					{canOpenExternalProject && <Button variant="outlined" startIcon={<FolderOpen />} disabled={props.workspaceChanging} onClick={props.onOpenExternalProject} sx={{ ...buttonStyle, borderColor: '#3a4048', color: '#e1e4e8' }}>{t('home.openExternalProject')}</Button>}
					<Button variant="outlined" startIcon={<FolderOpen />} disabled={!props.workspaceReady} onClick={props.onEnterWorkspace} sx={{ ...buttonStyle, borderColor: '#3a4048', color: '#e1e4e8' }}>{t('home.enterWorkspace')}</Button>
					<Button variant="contained" startIcon={<Add />} disabled={!props.workspaceReady} onClick={props.onNewProject} sx={{ ...buttonStyle, bgcolor: '#fac03d', color: '#17191c', fontWeight: 700, '&:hover': { bgcolor: '#ffd365' } }}>{t('home.newProject')}</Button>
				</Stack>
			</Stack>
			{props.workspaceError && <Typography role="alert" color="error" sx={{ mb: 3 }}>{t(props.workspaceError)}</Typography>}
			{resume && <Stack component="section" aria-label={t('home.continueDevelopment')} direction={{ xs: 'column', sm: 'row' }} alignItems={{ sm: 'center' }} gap={3} sx={{ mb: 5, p: { xs: 3, md: 4 }, border: '1px solid #fac03d40', borderRadius: 3, bgcolor: '#202018', backgroundImage: 'radial-gradient(ellipse at 100% 50%, #fac03d10, transparent 75%)' }}>
				<Box sx={{ flex: 1, minWidth: 0 }}>
					<Typography sx={{ color: '#fac03d', fontSize: 13, mb: 1 }}>{t('home.continueDevelopment')}</Typography>
					<Typography component="h2" noWrap sx={{ fontSize: 25, fontWeight: 700 }}>{resume.name}</Typography>
					<Typography sx={{ color: '#969da7', fontSize: 12, mt: 1 }}>{openedLabel(resume)}</Typography>
				</Box>
				<Button variant="contained" onClick={() => openProject(resume)} sx={{ ...buttonStyle, bgcolor: '#fac03d', color: '#17191c', fontWeight: 700, '&:hover': { bgcolor: '#ffd365' } }}>{t('home.continueDevelopment')}</Button>
			</Stack>}
			<Stack direction={{ xs: 'column', sm: 'row' }} gap={2} sx={{ mb: 3 }}>
				<TextField type="search" size="small" value={query} onChange={event => setQuery(event.target.value)} placeholder={t('home.searchProjects')} slotProps={{ htmlInput: { 'aria-label': t('home.searchProjects') } }} sx={{ flex: 1, '& .MuiOutlinedInput-root': { bgcolor: '#1b1e22', borderRadius: 2 } }} />
				<TextField select size="small" value={record.sort} onChange={event => saveRecord({ ...record, sort: event.target.value as ProjectSort })} slotProps={{ select: { native: true }, htmlInput: { 'aria-label': t('home.sortProjects') } }} sx={{ minWidth: 180, '& .MuiOutlinedInput-root': { bgcolor: '#1b1e22', borderRadius: 2 } }}>
					<option value="recent">{t('home.sortRecent')}</option>
					<option value="name">{t('home.sortName')}</option>
					<option value="name-desc">{t('home.sortNameDesc')}</option>
				</TextField>
			</Stack>
			<Typography sx={{ color: '#969da7', fontSize: 12, mb: 2 }}>{t('home.localPreferences')}</Typography>
			<Stack direction="row" alignItems="center" justifyContent="space-between" sx={{ mb: 2 }}>
				<Typography sx={{ color: '#969da7', fontSize: 13 }}>{t('home.currentDirectory')}</Typography>
				<Button onClick={props.onReload} sx={buttonStyle}>{t('menu.reload')}</Button>
			</Stack>
			{projects.length === 0 ? <Box sx={{ py: 10, px: 3, textAlign: 'center', border: '1px dashed #343941', borderRadius: 3 }}>
				<FolderOpen sx={{ fontSize: 40, color: '#fac03d', mb: 2 }} />
				<Typography>{t(props.projects.length === 0 ? 'menu.noProjects' : 'home.noSearchResults')}</Typography>
			</Box> : <Box role="list" aria-label={t('home.projectList')} sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, minmax(0, 1fr))', md: 'repeat(3, minmax(0, 1fr))' }, gap: 3 }}>
				{projects.map(project => <Box role="listitem" key={project.file}><ButtonBase onClick={() => openProject(project)} aria-label={project.name} sx={{ display: 'block', width: '100%', textAlign: 'left', overflow: 'hidden', borderRadius: 3, border: '1px solid #2d3239', bgcolor: '#1b1e22', '&:hover': { borderColor: '#fac03d88' }, '&.Mui-focusVisible': { outline: '2px solid #fac03d' } }}>
					<Box sx={{ height: 160, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: '#22262b', backgroundImage: 'radial-gradient(ellipse at 50% 100%, #fac03d12, transparent 80%)' }}>
						<img src={logo} alt="" width={160} height={56} />
					</Box>
					<Box sx={{ p: 2.5 }}><Typography noWrap sx={{ fontWeight: 600, fontSize: 16 }}>{project.name}</Typography>{record.opened[project.file] > 0 && <Typography sx={{ color: '#969da7', fontSize: 12, mt: 1 }}>{openedLabel(project)}</Typography>}</Box>
				</ButtonBase></Box>)}
			</Box>}
		</Box>
	</Box>;
}
