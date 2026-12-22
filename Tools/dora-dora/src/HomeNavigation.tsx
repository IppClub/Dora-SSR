import { useEffect, useState } from 'react';
import { Box, Button, Stack, Popover, Typography } from '@mui/material';
import { LuArrowUpRight, LuCopy, LuEye, LuEyeOff } from 'react-icons/lu';
import { browserAccess } from './Service';
import Info from './Info';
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
	const [anchor, setAnchor] = useState<HTMLElement | null>(null);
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
			<button className="home-access" onClick={e => setAnchor(e.currentTarget)}>{t('home.browserAccess')}<LuArrowUpRight /></button>
			{anchor && <Popover open anchorEl={anchor} onClose={() => setAnchor(null)}
				anchorOrigin={{vertical: 'bottom', horizontal: 'right'}} transformOrigin={{vertical: 'top', horizontal: 'right'}}>
				<BrowserAccess />
			</Popover>}
		</Stack>
	</Box>;
}

function BrowserAccess() {
	const { t } = useTranslation();
	const [url, setUrl] = useState(window.location.origin);
	const [code, setCode] = useState('');
	const [copied, setCopied] = useState(false);
	const [error, setError] = useState(false);
	const local = Info.localAccess;
	async function load(reveal: boolean) {
		try {
			const result = await browserAccess(reveal);
			if (!result.success) throw new Error();
			setUrl(result.url);
			if (reveal) setCode(result.code || '');
		} catch { setError(true); }
	}
	useEffect(() => { if (local) void load(false); }, [local]);
	const target = new URL(window.location.origin);
	if (isNativeIDE() && target.hostname === 'localhost') target.hostname = '127.0.0.1';
	return <Stack spacing={1.5} sx={{p: 2.5, width: 330, maxWidth: '100%', boxSizing: 'border-box'}}>
		<Typography fontWeight={700}>{t('home.browserAccess')}</Typography>
		<Typography variant="caption">{t('home.access.address')}</Typography>
		<Stack direction="row" alignItems="center" justifyContent="space-between">
			<Typography variant="body2" sx={{overflowWrap:'anywhere',userSelect:'text'}}>{url}</Typography>
			<Button startIcon={<LuCopy />} onClick={async () => {
				try { await navigator.clipboard.writeText(url); setCopied(true); } catch { setError(true); }
			}}>{t(copied ? 'home.access.copied' : 'home.access.copy')}</Button>
		</Stack>
		{local && <Stack direction="row" alignItems="center" justifyContent="space-between">
			<span>{t('home.access.code')}</span><code>{code || '••••••'}</code>
			<Button startIcon={code ? <LuEyeOff /> : <LuEye />} onClick={() => code ? setCode('') : void load(true)}>
				{t(code ? 'home.access.hide' : 'home.access.show')}
			</Button>
		</Stack>}
		{error && <Typography color="error">{t('home.access.error')}</Typography>}
		<Button variant="contained" href={target.href} target="_blank" rel="noopener noreferrer" endIcon={<LuArrowUpRight />}>{t('home.access.open')}</Button>
	</Stack>;
}
