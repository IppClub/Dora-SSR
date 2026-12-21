import { Box, Button, Stack } from '@mui/material';
import { useTranslation } from 'react-i18next';
import logo from './logo.svg';

export interface HomeNavigationProps {
	active: 'projects' | 'tools';
	communityAvailable: boolean;
	onProjects?: () => void;
	onTools: () => void;
	onCommunity: () => void;
	onSettings: () => void;
}

export default function HomeNavigation(props: HomeNavigationProps) {
	const { t } = useTranslation();
	const buttonStyle = { color: '#bbc0c7', textTransform: 'none', borderRadius: 2, px: 2 };
	const activeStyle = { ...buttonStyle, color: '#fac03d', bgcolor: '#fac03d12' };
	return <Box component="header" sx={{ borderBottom: '1px solid #292d32', px: { xs: 2, md: 5 } }}>
		<Stack direction="row" alignItems="center" flexWrap="wrap" sx={{ maxWidth: 1280, minHeight: 76, mx: 'auto', gap: { xs: 1, md: 5 }, py: 1 }}>
			<Stack direction="row" alignItems="center" spacing={1.5} sx={{ mr: { xs: 0, md: 2 } }}>
				<img src={logo} alt="Dora SSR" width={112} height={36} />
			</Stack>
			<Stack component="nav" aria-label={t('home.navigation')} direction="row" flexWrap="wrap" spacing={0.5}>
				<Button aria-current={props.active === 'projects' ? 'page' : undefined} onClick={props.onProjects} sx={props.active === 'projects' ? activeStyle : buttonStyle}>{t('menu.projects')}</Button>
				{props.communityAvailable && <Button onClick={props.onCommunity} sx={buttonStyle}>{t('home.community')}</Button>}
				<Button aria-current={props.active === 'tools' ? 'page' : undefined} onClick={props.onTools} sx={props.active === 'tools' ? activeStyle : buttonStyle}>{t('menu.tools')}</Button>
				<Button onClick={props.onSettings} sx={buttonStyle}>{t('home.settings')}</Button>
			</Stack>
		</Stack>
	</Box>;
}
