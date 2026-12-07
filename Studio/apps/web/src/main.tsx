import { createRoot } from 'react-dom/client';
import { StudioApp } from './StudioApp';
import { StudioI18nProvider } from './i18n';
import { staticStudio } from './static-mode';
import { followStudioTheme } from './theme';
import './style.css';
import './theme.css';

followStudioTheme(staticStudio);
createRoot(document.getElementById('root')!).render(<StudioI18nProvider><StudioApp /></StudioI18nProvider>);
