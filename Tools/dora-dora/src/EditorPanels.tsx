import { useEffect, useRef, useState, type ReactNode } from 'react';
import { Splitter } from 'antd';
import { useTranslation } from 'react-i18next';
import { LuChevronRight, LuPanelRightClose, LuPanelRightOpen } from 'react-icons/lu';
import './EditorPanels.css';

interface Props {
	children: ReactNode;
	filePath?: string;
	tabs: ReactNode;
	drawerButton: ReactNode;
	preview?: ReactNode;
	onEditorResize: (size: {width: number; height: number}) => void;
}

export default function EditorPanels(props: Props) {
	const {t} = useTranslation();
	const [previewOpen, setPreviewOpen] = useState(false);
	const [previewWidth, setPreviewWidth] = useState(320);
	const editorRef = useRef<HTMLDivElement>(null);
	const {onEditorResize} = props;
	useEffect(() => {
		const observer = new ResizeObserver(([{contentRect}]) => {
			onEditorResize({width: Math.round(contentRect.width), height: Math.round(contentRect.height)});
		});
		observer.observe(editorRef.current!);
		return () => observer.disconnect();
	}, [onEditorResize]);
	const preview = previewOpen && !!props.preview;
	return <Splitter onResize={sizes => { if (preview) setPreviewWidth(sizes[1]); }}>
		<Splitter.Panel min={0} resizable={preview} destroyOnHidden={false}>
			<section className="ide-panel" aria-label={t('shell.editor')}>
				<div className="ide-strip">
					{props.drawerButton}
					<div style={{flex:1,minWidth:0}}>{props.tabs}</div>
				</div>
				{props.filePath && <div className="ide-path" title={props.filePath}>
					{props.filePath.split(/[\\/]/).map((name, index) => <span key={index}>
						{index > 0 && <LuChevronRight size={12} />}{name}
					</span>)}
				</div>}
				<div ref={editorRef} className="ide-surface">{props.children}</div>
			</section>
		</Splitter.Panel>
		<Splitter.Panel size={!props.preview ? 0 : preview ? previewWidth : 48}
			min={preview ? 112 : 0} max={preview ? '70%' : undefined} resizable={preview}>
			{props.preview && <section className="ide-panel" aria-label={t('shell.preview')}>
				<div className={preview ? 'ide-strip' : 'ide-strip ide-rail'}>
					<button disabled={!props.preview} aria-pressed={preview} title={preview ? t('shell.collapse',{panel:t('shell.preview')}) : t('shell.preview')} onClick={() => setPreviewOpen(!preview)}>
						{preview ? <LuPanelRightClose /> : <LuPanelRightOpen />}
					</button>
					<span>{t('shell.preview')}</span>
				</div>
				<div hidden={!preview} style={{flex:1,minHeight:0,overflow:'auto'}}>{props.preview}</div>
			</section>}
		</Splitter.Panel>
	</Splitter>;
}
