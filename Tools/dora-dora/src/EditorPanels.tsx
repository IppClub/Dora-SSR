import { useEffect, useRef, useState, type ReactNode } from 'react';
import { Splitter } from 'antd';
import useMediaQuery from '@mui/material/useMediaQuery';
import { useTranslation } from 'react-i18next';
import { LuChevronRight, LuColumns2, LuPanelRightClose, LuPanelRightOpen } from 'react-icons/lu';
import './EditorPanels.css';
import GamePreview, {type PreviewProject} from './GamePreview';

interface Props {
	children: ReactNode;
	filePath?: string;
	tabs: ReactNode;
	drawerButton: ReactNode;
	preview?: ReactNode;
	project?: PreviewProject;
	session?: ReactNode;
	onSplit?: () => void;
	onEditorResize: (size: {width: number; height: number}) => void;
}

export default function EditorPanels(props: Props) {
	const {t} = useTranslation();
	const [previewOpen, setPreviewOpen] = useState<boolean>();
	const [previewWidth, setPreviewWidth] = useState<number|string>('52%');
	const editorRef = useRef<HTMLDivElement>(null);
	const {onEditorResize} = props;
	const runRequested = props.project?.runRequested;
	useEffect(() => {
		if (runRequested) setPreviewOpen(true);
	}, [runRequested]);
	useEffect(() => {
		const observer = new ResizeObserver(([{contentRect}]) => {
			onEditorResize({width: Math.round(contentRect.width), height: Math.round(contentRect.height)});
		});
		observer.observe(editorRef.current!);
		return () => observer.disconnect();
	}, [onEditorResize]);
	const available = !!(props.project || props.preview || props.session);
	const preview = !!props.session || (available && (previewOpen ?? (!!props.project && window.innerWidth >= 960)));
	const compact = useMediaQuery('(max-width: 600px)');
	const resizable = preview && !compact;
	return <Splitter onResize={sizes => { if (resizable) setPreviewWidth(sizes[1]); }}>
		<Splitter.Panel min={0} resizable={resizable} destroyOnHidden={false}>
			<section className="ide-panel" aria-label={t('shell.editor')}>
				<div className="ide-strip">
					{props.drawerButton}
					<div style={{flex:1,minWidth:0}}>{props.tabs}</div>
					{props.onSplit && <button title={props.session ? t('shell.restore') : t('splitDora')} aria-pressed={!!props.session} onClick={props.onSplit}><LuColumns2/></button>}
				</div>
				{props.filePath && <div className="ide-path" title={props.filePath}>
					{props.filePath.split(/[\\/]/).map((name, index) => <span key={index}>
						{index > 0 && <LuChevronRight size={12} />}{name}
					</span>)}
				</div>}
				<div ref={editorRef} className="ide-surface">{props.children}</div>
			</section>
		</Splitter.Panel>
		<Splitter.Panel size={!available ? 0 : !preview ? 48 : compact ? '100%' : previewWidth} destroyOnHidden={false}
			min={resizable ? 176 : 0} max={resizable ? '90%' : undefined} resizable={resizable}>
			{props.project && <div hidden={!preview || !!props.session} style={{height:'100%'}}>
				<GamePreview key={props.project.root} project={props.project} setOpen={setPreviewOpen} texture={props.preview}/>
			</div>}
			{props.session && <section className="ide-panel">
				<div className="ide-strip" style={{padding:'0 12px'}}>
					<span>Dora</span>
					<button title={t('shell.restore')} onClick={props.onSplit}><LuPanelRightClose/></button>
				</div>
				{props.session}
			</section>}
			{available && !props.session && (!props.project || !preview) && <section className="ide-panel" aria-label={t('shell.preview')}>
				<div className={preview ? 'ide-strip' : 'ide-strip ide-rail'}>
					<button aria-pressed={preview} title={preview ? t('shell.collapse',{panel:t('shell.preview')}) : t('shell.preview')} onClick={() => setPreviewOpen(!preview)}>
						{preview ? <LuPanelRightClose /> : <LuPanelRightOpen />}
					</button>
					<span>{t('shell.preview')}</span>
				</div>
				<div hidden={!preview} style={{flex:1,minHeight:0,overflow:'auto'}}>{!props.project && props.preview}</div>
			</section>}
		</Splitter.Panel>
	</Splitter>;
}
