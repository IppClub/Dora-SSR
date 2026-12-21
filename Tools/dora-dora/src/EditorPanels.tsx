import { useEffect, useRef, useState, type ReactNode } from 'react';
import { Splitter } from 'antd';
import { useTranslation } from 'react-i18next';
import { LuChevronRight, LuChevronsLeft, LuChevronsRight, LuMaximize2, LuMinimize2, LuPanelBottomClose, LuPanelBottomOpen, LuPanelRightClose, LuPanelRightOpen } from 'react-icons/lu';
import './EditorPanels.css';

export type WorkspacePanel = 'files' | 'editor' | 'preview' | 'log';

interface LayoutProps {
	children: ReactNode;
	maximized: WorkspacePanel | null;
	onMaximize: (panel: WorkspacePanel | null) => void;
}

function Maximize({ panel, maximized, onMaximize }: Omit<LayoutProps, 'children'> & {panel: WorkspacePanel}) {
	const {t} = useTranslation();
	const active = maximized === panel;
	const label = active ? t('shell.restore') : t('shell.maximize', {panel: t(`shell.${panel}`)});
	return <button title={label} aria-label={label} onClick={() => onMaximize(active ? null : panel)}>
		{active ? <LuMinimize2 /> : <LuMaximize2 />}
	</button>;
}

interface LogProps extends LayoutProps {
	log: (height: number) => ReactNode;
	logOpen: boolean;
	onLogToggle: () => void;
	onStop: () => void;
	onFullLog: () => void;
}

export function WorkspaceLog(props: LogProps) {
	const {t} = useTranslation();
	const [height, setHeight] = useState(220);
	const [actualHeight, setActualHeight] = useState(180);
	const logRef = useRef<HTMLDivElement>(null);
	useEffect(() => {
		const observer = new ResizeObserver(([entry]) => setActualHeight(Math.round(entry.contentRect.height)));
		observer.observe(logRef.current!);
		return () => observer.disconnect();
	}, []);
	const full = props.maximized === 'log';
	const visible = full || !props.maximized;
	const resize = props.logOpen && !props.maximized;
	const toggle = () => {
		if (full) props.onMaximize(null);
		props.onLogToggle();
	};
	return <Splitter orientation="vertical" style={{flex:1,minHeight:0}} onResize={sizes => { if (resize) setHeight(sizes[1]); }}>
		<Splitter.Panel size={full ? 0 : undefined} min={0} destroyOnHidden={false} style={{overflow:'hidden'}}>
			{props.children}
		</Splitter.Panel>
		<Splitter.Panel size={full ? '100%' : !visible ? 0 : props.logOpen ? height : 40}
			min={resize ? 80 : 0} max={resize ? '80%' : undefined} resizable={resize} destroyOnHidden={false}>
			<section className="ide-panel" aria-hidden={!visible} aria-label={t('shell.log')}>
				<div className="ide-strip ide-log">
					<button className="ide-log-label" onClick={toggle} aria-expanded={props.logOpen}>{t('shell.log')}</button>
					{props.logOpen && <>
						<button onClick={props.onFullLog}>{t('menu.viewLog')}</button>
						<button onClick={props.onStop}>{t('menu.stop')}</button>
						<Maximize {...props} panel="log" />
					</>}
					<button title={props.logOpen ? t('shell.collapse',{panel:t('shell.log')}) : t('menu.viewLog')} onClick={toggle}>
						{props.logOpen ? <LuPanelBottomClose /> : <LuPanelBottomOpen />}
					</button>
				</div>
				<div ref={logRef} className="ide-surface">{props.log(actualHeight)}</div>
			</section>
		</Splitter.Panel>
	</Splitter>;
}

interface Props extends LayoutProps {
	filePath?: string;
	tabs: ReactNode;
	actions: ReactNode;
	preview?: ReactNode;
	onEditorResize: (size: {width: number; height: number}) => void;
}

export default function EditorPanels(props: Props) {
	const {t} = useTranslation();
	const [editorOpen, setEditorOpen] = useState(true);
	const [previewOpen, setPreviewOpen] = useState(false);
	const [previewWidth, setPreviewWidth] = useState(320);
	const editorRef = useRef<HTMLDivElement>(null);
	const {onEditorResize, maximized, onMaximize} = props;
	const hasPreview = !!props.preview;
	useEffect(() => {
		if (!hasPreview && maximized === 'preview') onMaximize(null);
	}, [hasPreview, maximized, onMaximize]);
	useEffect(() => {
		const observer = new ResizeObserver(([{contentRect}]) => {
			onEditorResize({width: Math.round(contentRect.width), height: Math.round(contentRect.height)});
		});
		observer.observe(editorRef.current!);
		return () => observer.disconnect();
	}, [onEditorResize]);
	const editor = editorOpen && (!props.maximized || props.maximized === 'editor');
	const preview = previewOpen && !!props.preview && (!props.maximized || props.maximized === 'preview');
	const toggleEditor = () => {
		props.onMaximize(null);
		setEditorOpen(!editor);
	};
	const togglePreview = () => {
		props.onMaximize(null);
		setPreviewOpen(!preview);
	};
	const resize = editor && preview && !props.maximized;
	return <Splitter onResize={sizes => { if (resize) setPreviewWidth(sizes[1]); }}>
		<Splitter.Panel size={props.maximized === 'preview' ? 0 : editor ? undefined : 48} min={0} resizable={resize} destroyOnHidden={false}>
			<section className="ide-panel" aria-label={t('shell.editor')}>
				<div className={editor ? 'ide-strip' : 'ide-strip ide-rail'}>
					{editor && <div style={{flex:1,minWidth:0}}>{props.tabs}</div>}
					<button title={editor ? t('shell.collapse',{panel:t('shell.editor')}) : t('shell.editor')} aria-pressed={editor} onClick={toggleEditor}>
						{editor ? <LuChevronsLeft /> : <LuChevronsRight />}
					</button>
					{editor && <Maximize {...props} panel="editor" />}
					{props.actions}
				</div>
				{editor && props.filePath && <div className="ide-path" title={props.filePath}>
					{props.filePath.split(/[\\/]/).map((name, index) => <span key={index}>
						{index > 0 && <LuChevronRight size={12} />}{name}
					</span>)}
				</div>}
				<div ref={editorRef} hidden={!editor} className="ide-surface">{props.children}</div>
			</section>
		</Splitter.Panel>
		<Splitter.Panel size={props.maximized === 'editor' ? 0 : !editor ? undefined : preview ? previewWidth : 48}
			min={resize ? 112 : 0} max={resize ? '70%' : undefined} resizable={resize} destroyOnHidden={false}>
			<section className="ide-panel" aria-label={t('shell.preview')}>
				<div className={preview ? 'ide-strip' : 'ide-strip ide-rail'}>
					<button disabled={!props.preview} aria-pressed={preview} title={preview ? t('shell.collapse',{panel:t('shell.preview')}) : t('shell.preview')} onClick={togglePreview}>
						{preview ? <LuPanelRightClose /> : <LuPanelRightOpen />}
					</button>
					<span>{t('shell.preview')}</span>
					{preview && <Maximize {...props} panel="preview" />}
				</div>
				<div hidden={!preview} style={{flex:1,minHeight:0,overflow:'auto'}}>{props.preview}</div>
			</section>
		</Splitter.Panel>
	</Splitter>;
}
