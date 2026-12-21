import { useEffect, useRef, useState, type ReactNode } from 'react';
import { Button, Stack } from '@mui/material';
import { Splitter } from 'antd';
import { useTranslation } from 'react-i18next';
import { Color } from './Theme';

export type WorkspacePanel = 'files' | 'editor' | 'preview' | 'log';
interface Props {
 children: ReactNode;
 preview?: ReactNode;
 log: (height: number) => ReactNode;
 filesOpen: boolean;
 onFilesToggle: () => void;
 logOpen: boolean;
 onLogToggle: () => void;
 onStop: () => void;
 onFullLog: () => void;
 maximized: WorkspacePanel | null;
 onMaximize: (panel: WorkspacePanel | null) => void;
 onEditorResize: (size: {width: number; height: number}) => void;
 bottom: number;
 top: number;
}

// Layout owns visibility and sizes only; execution and file state stay in App.
export default function EditorPanels(props: Props) {
 const {t} = useTranslation();
 const [editorOpen, setEditorOpen] = useState(true);
 const [previewOpen, setPreviewOpen] = useState(() => window.innerWidth >= 900);
 const [previewWidth, setPreviewWidth] = useState(320);
 const [logHeight, setLogHeight] = useState(220);
 const editorRef = useRef<HTMLDivElement>(null);
 const logRef = useRef<HTMLDivElement>(null);
 const [actualLogHeight, setActualLogHeight] = useState(180);
 const {onEditorResize} = props;
 useEffect(() => {
  const observer = new ResizeObserver(entries => {
   for (const entry of entries) {
    if (entry.target === editorRef.current) onEditorResize({width: Math.round(entry.contentRect.width), height: Math.round(entry.contentRect.height)});
    else setActualLogHeight(Math.round(entry.contentRect.height));
   }
  });
  if (editorRef.current) observer.observe(editorRef.current);
  if (logRef.current) observer.observe(logRef.current);
  return () => observer.disconnect();
 }, [onEditorResize]);
 const show = (panel: WorkspacePanel, open: boolean) => open && (!props.maximized || props.maximized === panel);
 const editorVisible = show('editor', editorOpen);
 const previewVisible = show('preview', previewOpen && !!props.preview);
 const logVisible = show('log', props.logOpen);
 const closePanel = (panel: WorkspacePanel, close: () => void) => { close(); if (props.maximized === panel) props.onMaximize(null); };
 const maximize = (panel: WorkspacePanel) => <Button size="small" aria-label={t('shell.maximize',{panel:t(`shell.${panel}`)})} onClick={() => props.onMaximize(panel)}>⛶</Button>;
 const header = (panel: WorkspacePanel, close: () => void) => <Stack direction="row" alignItems="center" sx={{height:30, flexShrink:0,borderBottom:`1px solid ${Color.Line}`,pl:1}}><span style={{flex:1,fontSize:12}}>{t(`shell.${panel}`)}</span>{panel === "log" && <><Button size="small" onClick={props.onFullLog}>{t("menu.viewLog")}</Button><Button size="small" onClick={props.onStop}>{t("menu.stop")}</Button></>}{maximize(panel)}<Button size="small" aria-label={t('shell.collapse',{panel:t(`shell.${panel}`)})} onClick={() => closePanel(panel, close)}>−</Button></Stack>;
 return <div aria-hidden={props.maximized === 'files'} style={{position:'absolute',top:props.top,bottom:props.bottom,left:0,right:0,display:'flex',flexDirection:'column',background:'#121416'}}>
  <Stack direction="row" sx={{height:32,flexShrink:0,borderBottom:`1px solid ${Color.Line}`,overflowX:'auto'}}>
   <Button size="small" aria-pressed={props.filesOpen} onClick={props.onFilesToggle}>{t('shell.files')}</Button>
   <Button size="small" aria-pressed={editorOpen} onClick={() => closePanel('editor', () => setEditorOpen(value=>!value))}>{t('shell.editor')}</Button>
   <Button size="small" aria-pressed={previewOpen} disabled={!props.preview} onClick={()=>closePanel('preview', () => setPreviewOpen(value=>!value))}>{t('shell.preview')}</Button>
   <Button size="small" aria-pressed={props.logOpen} onClick={()=>closePanel('log', props.onLogToggle)}>{t('shell.log')}</Button>
   {props.maximized && <Button size="small" onClick={()=>props.onMaximize(null)}>{t('shell.restore')}</Button>}
  </Stack>
  <Splitter orientation="vertical" style={{flex:1,minHeight:0}} onResize={sizes=>{if(logVisible && !props.maximized) setLogHeight(sizes[1]);}}>
   <Splitter.Panel size={logVisible ? props.maximized === 'log' ? 0 : undefined : '100%'} min={0} destroyOnHidden={false}>
    <Splitter onResize={sizes=>{if(previewVisible && !props.maximized) setPreviewWidth(sizes[1]);}} style={{height:'100%'}}>
     <Splitter.Panel size={editorVisible ? undefined : 0} min={0} destroyOnHidden={false}>
      <section aria-hidden={!editorVisible} aria-label={t('shell.editor')} style={{height:'100%',display:'flex',flexDirection:'column'}}>{header('editor',()=>setEditorOpen(false))}<div ref={editorRef} style={{flex:1,minHeight:0,position:'relative',overflow:'hidden'}}>{props.children}</div></section>
     </Splitter.Panel>
     <Splitter.Panel size={previewVisible ? !editorVisible ? '100%' : previewWidth : 0} min={0} destroyOnHidden={false}>
      <section aria-hidden={!previewVisible} aria-label={t('shell.preview')} style={{height:'100%',overflow:'hidden',display:'flex',flexDirection:'column'}}>{header('preview',()=>setPreviewOpen(false))}<div style={{flex:1,minHeight:0,overflow:'auto'}}>{props.preview}</div></section>
     </Splitter.Panel>
    </Splitter>
   </Splitter.Panel>
   <Splitter.Panel size={logVisible ? props.maximized === 'log' ? '100%' : logHeight : 0} min={0} destroyOnHidden={false}>
    <section aria-hidden={!logVisible} aria-label={t('shell.log')} style={{height:'100%',display:'flex',flexDirection:'column'}}>{header('log',props.onLogToggle)}<div ref={logRef} style={{flex:1,minHeight:0,overflow:'hidden'}}>{props.log(actualLogHeight)}</div></section>
   </Splitter.Panel>
  </Splitter>
 </div>;
}
