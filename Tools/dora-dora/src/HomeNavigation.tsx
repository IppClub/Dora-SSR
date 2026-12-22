import { Box, Button, Stack } from '@mui/material';
import { useTranslation } from 'react-i18next';
import logo from './logo.svg';
import { isNativeIDE } from './NativeIDERun';
import './Home.css';

export interface HomeNavigationProps {
	active: 'projects' | 'tools' | 'community';
	communityAvailable: boolean;
	onProjects?: () => void;
	onTools: () => void;
	onCommunity: () => void;
	onSettings: () => void;
}

export default function HomeNavigation(props: HomeNavigationProps) {
	const { t } = useTranslation();
	return <Box component="header" className="home-header">
		<Stack direction="row" alignItems="center" flexWrap="wrap" className="home-width">
			<Stack direction="row" alignItems="center" className="home-brand">
				<img src={logo} alt="" width={36} height={36} style={{objectFit: 'cover', objectPosition: 'left'}} />
				<span>Dora</span> SSR
			</Stack>
			<Stack component="nav" aria-label={t('home.navigation')} direction="row" flexWrap="wrap">
				<Button aria-current={props.active === 'projects' ? 'page' : undefined} onClick={props.onProjects}>{t('menu.projects')}</Button>
				{props.communityAvailable && <Button aria-current={props.active === 'community' ? 'page' : undefined} onClick={props.onCommunity}>{t('home.community')}</Button>}
				<Button aria-current={props.active === 'tools' ? 'page' : undefined} onClick={props.onTools}>{t('menu.tools')}</Button>
				<Button onClick={props.onSettings}>{t('home.settings')}</Button>
			</Stack>
			<span className="home-access">{t(isNativeIDE() ? 'home.nativeAccess' : 'home.browserAccess')}</span>
		</Stack>
	</Box>;
}
