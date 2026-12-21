import { Box, Button, ButtonBase, Stack, Typography } from '@mui/material';
import Build from '@mui/icons-material/Build';
import { useTranslation } from 'react-i18next';
import type { EntryLaunchInfo } from './Service';
import HomeNavigation, { HomeNavigationProps } from './HomeNavigation';

interface HomeToolsProps extends Omit<HomeNavigationProps, 'active'> {
	entries: EntryLaunchInfo[];
	onLaunch: (entry: EntryLaunchInfo) => void;
	onReload: () => void;
}

export default function HomeTools(props: HomeToolsProps) {
	const { t } = useTranslation();
	return <Box sx={{ width: '100%', height: '100%', overflow: 'auto', bgcolor: '#121416', color: '#f0f1f3' }}>
		<HomeNavigation {...props} active="tools" />
		<Box component="main" aria-label={t('menu.tools')} sx={{ maxWidth: 1280, mx: 'auto', px: { xs: 2, md: 5 }, py: { xs: 3, md: 6 } }}>
			<Stack direction="row" alignItems="center" justifyContent="space-between" gap={2} sx={{ mb: 4 }}>
				<Box>
					<Typography component="h1" sx={{ fontSize: 30, fontWeight: 700 }}>{t('menu.tools')}</Typography>
					<Typography sx={{ color: '#969da7', mt: 1, fontSize: 14 }}>{t('homeTools.description')}</Typography>
				</Box>
				<Button onClick={props.onReload} sx={{ color: '#bbc0c7', textTransform: 'none' }}>{t('menu.reload')}</Button>
			</Stack>
			{props.entries.length === 0 ? <Typography sx={{ py: 6, textAlign: 'center', color: '#969da7' }}>{t('menu.noTools')}</Typography>
				: <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, minmax(0, 1fr))', md: 'repeat(3, minmax(0, 1fr))' }, gap: 3 }}>
					{props.entries.map(entry => <ButtonBase key={entry.file} aria-label={entry.name} onClick={() => props.onLaunch(entry)} sx={{ p: 3, gap: 2, justifyContent: 'flex-start', textAlign: 'left', borderRadius: 3, border: '1px solid #2d3239', bgcolor: '#1b1e22', '&:hover': { borderColor: '#fac03d88' }, '&.Mui-focusVisible': { outline: '2px solid #fac03d' } }}>
						<Build sx={{ color: '#fac03d', flexShrink: 0 }} />
						<Typography sx={{ fontWeight: 600, overflowWrap: 'anywhere' }}>{entry.name}</Typography>
					</ButtonBase>)}
				</Box>}
		</Box>
	</Box>;
}
