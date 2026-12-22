import { useCallback, useEffect, useState } from 'react';
import { Alert, Button, LinearProgress, MenuItem, Stack, TextField, Typography } from '@mui/material';
import { LuDownload, LuExternalLink, LuFolderOpen, LuRefreshCw } from 'react-icons/lu';
import { useTranslation } from 'react-i18next';
import HomeNavigation, { HomeNavigationProps } from './HomeNavigation';
import { addr, community, CommunityItem } from './Service';

interface Props extends Omit<HomeNavigationProps, 'active'> {
	onOpen: (path: string) => void;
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
	const [error, setError] = useState('');

	const request = useCallback(async (action: 'list' | 'refresh' | 'install', id?: string, version?: string) => {
		setBusy(id || action);
		setError('');
		try {
			const result = await community(action, id, version);
			if (!result.success) throw new Error(result.message || t('home.catalog.error'));
			if (result.items) setItems(result.items);
			if (result.targetPath) setItems(list => list.map(item => item.id === id ? { ...item, installedPath: result.targetPath } : item));
		} catch (e) {
			setError(String(e));
		} finally {
			setBusy('');
		}
	}, [t]);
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
				<Button startIcon={<LuRefreshCw />} disabled={!!busy} onClick={() => void request('refresh')}>{t('home.catalog.refresh')}</Button>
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
			{busy && <LinearProgress />}
			{error && <Alert severity="error">{error}</Alert>}
			{!busy && !error && !filtered.length && <Typography>{t('home.catalog.empty')}</Typography>}
			<div className="home-grid">
				{filtered.map(item => {
					const release = item.versions.find(v => v.name === versions[item.id]) ?? item.versions[0];
					const path = item.installedPath;
					return <Stack component="article" key={item.id} gap={1} sx={{ minWidth: 0, overflowWrap: 'anywhere' }}>
						<img loading="lazy" alt="" src={item.banner ? addr(item.banner) : '/logo.svg'} style={{ width: '100%', aspectRatio: '16/9', objectFit: 'cover', borderRadius: 6 }} />
						<Typography component="h2" fontWeight={700}>{item.title[locale] || item.id}</Typography>
						<Typography variant="body2" color="text.secondary" flex={1}>{item.description[locale]}</Typography>
						<Stack direction="row" flexWrap="wrap" alignItems="center" gap={1}>
							<Button href={release.sources[0].url} target="_blank" rel="noopener noreferrer" startIcon={<LuExternalLink />}>{t('home.catalog.repo')}</Button>
							{!path && item.versions.length > 1 && <TextField select size="small" label={t('home.catalog.version')} value={release.name}
								onChange={e => setVersions({...versions, [item.id]: e.target.value})}>
								{item.versions.map(v => <MenuItem key={v.name} value={v.name}>{v.name}</MenuItem>)}
							</TextField>}
							<Button variant="outlined" sx={{ ml: 'auto' }} startIcon={path ? <LuFolderOpen /> : <LuDownload />}
								disabled={!!busy || (!path && item.status === 'unavailable')}
								onClick={() => path ? props.onOpen(path) : void request('install', item.id, release.name)}>
								{t(path ? 'home.catalog.open' : 'home.catalog.install')}
							</Button>
						</Stack>
					</Stack>;
				})}
			</div>
		</main>
	</div>;
}
