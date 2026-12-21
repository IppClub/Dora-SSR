import { Box, Button, ButtonBase, Stack, Typography } from '@mui/material';
import FolderOpen from '@mui/icons-material/FolderOpen';
import Add from '@mui/icons-material/Add';
import { useTranslation } from 'react-i18next';
import type { EntryLaunchInfo } from './Service';
import logo from './logo.svg';
import HomeNavigation from './HomeNavigation';

interface ProjectHomeProps {
	projects: EntryLaunchInfo[];
	workspaceReady: boolean;
	communityAvailable: boolean;
	onOpenProject: (entry: EntryLaunchInfo) => void;
	onEnterWorkspace: () => void;
	onNewProject: () => void;
	onReload: () => void;
	onTools: () => void;
	onCommunity: () => void;
	onSettings: () => void;
}

export default function ProjectHome(props: ProjectHomeProps) {
	const { t } = useTranslation();
	const buttonStyle = { color: '#bbc0c7', textTransform: 'none', borderRadius: 2, px: 2 };
	return <Box sx={{ width: '100%', height: '100%', overflow: 'auto', bgcolor: '#121416', color: '#f0f1f3' }}>
		<HomeNavigation active="projects" communityAvailable={props.communityAvailable} onTools={props.onTools} onCommunity={props.onCommunity} onSettings={props.onSettings} />
		<Box component="main" aria-label={t('menu.projects')} sx={{ maxWidth: 1280, mx: 'auto', px: { xs: 2, md: 5 }, py: { xs: 3, md: 6 } }}>
			<Stack direction="row" alignItems="center" justifyContent="space-between" flexWrap="wrap" gap={2} sx={{ mb: 4 }}>
				<Box>
					<Typography component="h1" sx={{ fontSize: 30, fontWeight: 700 }}>{t('menu.projects')}</Typography>
					<Typography sx={{ color: '#969da7', mt: 1, fontSize: 14 }}>{t('home.description')}</Typography>
				</Box>
				<Stack direction="row" gap={1} flexWrap="wrap">
					<Button variant="outlined" startIcon={<FolderOpen />} disabled={!props.workspaceReady} onClick={props.onEnterWorkspace} sx={{ ...buttonStyle, borderColor: '#3a4048', color: '#e1e4e8' }}>{t('home.enterWorkspace')}</Button>
					<Button variant="contained" startIcon={<Add />} disabled={!props.workspaceReady} onClick={props.onNewProject} sx={{ ...buttonStyle, bgcolor: '#fac03d', color: '#17191c', fontWeight: 700, '&:hover': { bgcolor: '#ffd365' } }}>{t('home.newProject')}</Button>
				</Stack>
			</Stack>
			<Stack direction="row" alignItems="center" justifyContent="space-between" sx={{ mb: 2 }}>
				<Typography sx={{ color: '#969da7', fontSize: 13 }}>{t('home.currentDirectory')}</Typography>
				<Button onClick={props.onReload} sx={buttonStyle}>{t('menu.reload')}</Button>
			</Stack>
			{props.projects.length === 0 ? <Box sx={{ py: 10, px: 3, textAlign: 'center', border: '1px dashed #343941', borderRadius: 3 }}>
				<FolderOpen sx={{ fontSize: 40, color: '#fac03d', mb: 2 }} />
				<Typography>{t('menu.noProjects')}</Typography>
			</Box> : <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, minmax(0, 1fr))', md: 'repeat(3, minmax(0, 1fr))' }, gap: 3 }}>
				{props.projects.map(project => <ButtonBase key={project.file} onClick={() => props.onOpenProject(project)} aria-label={project.name} sx={{ display: 'block', textAlign: 'left', overflow: 'hidden', borderRadius: 3, border: '1px solid #2d3239', bgcolor: '#1b1e22', '&:hover': { borderColor: '#fac03d88' }, '&.Mui-focusVisible': { outline: '2px solid #fac03d' } }}>
					<Box sx={{ height: 160, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: '#22262b', backgroundImage: 'radial-gradient(ellipse at 50% 100%, #fac03d12, transparent 80%)' }}>
						<img src={logo} alt="" width={160} height={56} />
					</Box>
					<Box sx={{ p: 2.5 }}><Typography noWrap sx={{ fontWeight: 600, fontSize: 16 }}>{project.name}</Typography></Box>
				</ButtonBase>)}
			</Box>}
		</Box>
	</Box>;
}
