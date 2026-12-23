import { useCallback, useEffect, useState } from 'react';
import { Alert, Box, Button, CircularProgress, LinearProgress, MenuItem, Stack, TextField, Typography } from '@mui/material';
import { LuDownload, LuExternalLink, LuFolderOpen, LuRefreshCw, LuPlay } from 'react-icons/lu';
import { useTranslation } from 'react-i18next';
import HomeNavigation, { HomeNavigationProps } from './HomeNavigation';
import { addr, community, CommunityItem, CommunityProgress, onCommunityProgress } from './Service';

interface Props extends Omit<HomeNavigationProps, 'active'> {
	onOpen: (path: string) => void;
	onRun: (path: string) => void;
	onInstalled: (path: string, name: string) => void;
}

export default function Community(props: Props) {
	const { t, i18n } = useTranslation();
	const locale = i18n.language.startsWith('zh') ? 'zh-Hans' : 'en';
	const [items, setItems] = useState<CommunityItem[]>([]);
	const [section, setSection] = useState('works');
	const [category, setCategory] = useState('');
	const [query, setQuery] = useState('');
	const [versions, setVersions] = useState<Record<string, string>>({});
	const [busy, setBusy] = useState('');
	const [progress, setProgress] = useState<CommunityProgress>();
	const [error, setError] = useState<{id?: string; message: string}>();

	const {onInstalled} = props;
	const request = useCallback(async (action: 'list' | 'refresh' | 'install', item?: CommunityItem, version?: string) => {
		const id = item?.id;
		setBusy(id || action);
		setProgress(undefined);
		const unsubscribe = id ? onCommunityProgress(status => {
			if (status.id === id) setProgress(status);
		}) : undefined;
		setError(undefined);
		try {
			const result = await community(action, id, version);
			if (!result.success) throw new Error(result.message || t('home.catalog.error'));
			if (result.items) setItems(result.items);
			if (result.targetPath && item?.runnable) onInstalled(result.targetPath, item.title[locale] || item.id);
			if (result.targetPath) setItems(list => list.map(item => item.id === id ? { ...item, installedPath: result.targetPath } : item));
		} catch (e) {
			setError({id, message: e instanceof Error ? e.message : String(e)});
		} finally {
			unsubscribe?.();
			setBusy('');
		}
	}, [t, locale, onInstalled]);
	useEffect(() => { void request('list'); }, [request]);

	const categories = Array.from(new Set(items.flatMap(item => item.categories))).sort();
	const filtered = items.filter(item => {
		if (section !== 'all' && item.tags.includes('minigame') !== (section === 'mini')) return false;
		if (category && !item.categories.includes(category)) return false;
		return [item.id, ...Object.values(item.title), ...Object.values(item.description), ...item.tags, ...item.categories]
			.join(' ').toLowerCase().includes(query.trim().toLowerCase());
	});

	return <div className="home-page">
		<HomeNavigation {...props} active="community" />
		<main className="home-width">
			<div className="home-toolbar">
				<h1>{t('home.community')}</h1>
				<Button startIcon={busy === 'list' || busy === 'refresh' ? <CircularProgress size={16} /> : <LuRefreshCw />} disabled={!!busy} onClick={() => void request('refresh')}>{t('home.catalog.refresh')}</Button>
			</div>
			<Stack direction="row" flexWrap="wrap" gap={1} mb={3}>
				{(['works', 'mini', 'all'] as const).map(key => <Button key={key} aria-pressed={section === key}
					variant={section === key ? 'contained' : 'text'} onClick={() => setSection(key)}>{t('home.catalog.' + key)}</Button>)}
				<TextField select size="small" value={category} onChange={e => setCategory(e.target.value)}
					SelectProps={{ displayEmpty: true }} sx={{ minWidth: 136 }}>
					<MenuItem value="">{t('home.catalog.category')}</MenuItem>
					{categories.map(name => <MenuItem key={name} value={name}>{name}</MenuItem>)}
				</TextField>
				<TextField size="small" label={t('home.catalog.search')} value={query} onChange={e => setQuery(e.target.value)} sx={{ flex: '1 1 180px' }} />
			</Stack>
			{error && !error.id && <Alert severity="error">{error.message}</Alert>}
			{!busy && !error && !filtered.length && <Typography>{t('home.catalog.empty')}</Typography>}
			<div className="home-grid">
				{filtered.map(item => {
					const release = item.versions.find(v => v.name === versions[item.id]) ?? item.versions[0];
					const path = item.installedPath;
					const installing = busy === item.id;
					const percent = Math.round((progress?.progress ?? 0) * 100);
					return <Stack component="article" key={item.id} gap={1} sx={{ minWidth: 0, overflowWrap: 'anywhere' }}>
						<img loading="lazy" alt="" src={item.banner ? addr(item.banner) : '/logo.svg'} style={{ width: '100%', aspectRatio: '16/9', objectFit: 'cover', borderRadius: 6 }} />
						<Typography component="h2" fontWeight={700}>{item.title[locale] || item.id}</Typography>
						<Typography variant="body2" color="text.secondary" flex={1}>{item.description[locale]}</Typography>
						<Stack direction="row" flexWrap="wrap" alignItems="center" gap={1}>
							<Button href={release.sources[0].url} target="_blank" rel="noopener noreferrer" startIcon={<LuExternalLink />}>{t('home.catalog.repo')}</Button>
							{!path && item.versions.length > 1 && <TextField disabled={installing} select size="small" label={t('home.catalog.version')} value={release.name}
								onChange={e => setVersions({...versions, [item.id]: e.target.value})}>
								{item.versions.map(v => <MenuItem key={v.name} value={v.name}>{v.name}</MenuItem>)}
							</TextField>}
							{installing ? <Box sx={{ml: 'auto', position: 'relative', width: 136, height: 36}}>
								<LinearProgress aria-label={t('home.installing')} variant="determinate" value={percent}
									sx={{height: '100%', borderRadius: 1, bgcolor: '#33363a', '& .MuiLinearProgress-bar': {bgcolor: '#825716'}}}/>
								<Typography variant="body2" sx={{position: 'absolute', inset: 0, display: 'grid', placeItems: 'center', fontVariantNumeric: 'tabular-nums'}}>
									{t('home.installing')} {percent}%
								</Typography>
							</Box> : <Button variant="outlined" sx={{ ml: 'auto' }}
								startIcon={path ? <LuFolderOpen /> : <LuDownload />}
								disabled={!path && (!!busy || item.status === 'unavailable')}
								onClick={() => {
									if (!path) return void request('install', item, release.name);
									if (item.runnable) onInstalled(path, item.title[locale] || item.id);
									props.onOpen(path);
								}}>
								{t(path ? 'home.catalog.open' : 'home.catalog.install')}
							</Button>}
							{path && item.runnable && <Button startIcon={<LuPlay />} onClick={() => {
								onInstalled(path, item.title[locale] || item.id);
								props.onRun(path);
							}}>{t('home.runGame')}</Button>}
						</Stack>
						{installing && progress?.message && <Typography variant="caption" color="text.secondary" noWrap align="right" title={progress.message}>{progress.message}</Typography>}
						{error?.id === item.id && <Alert severity="error">{error.message}</Alert>}
					</Stack>;
				})}
			</div>
		</main>
	</div>;
}
