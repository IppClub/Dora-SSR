/* Copyright (c) 2017-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

import React from 'react';
import Box from '@mui/material/Box';
import Button from '@mui/material/Button';
import CircularProgress from '@mui/material/CircularProgress';
import Tooltip from '@mui/material/Tooltip';
import AddCommentOutlinedIcon from '@mui/icons-material/AddCommentOutlined';
import {useTranslation} from 'react-i18next';
import {SharedAgentComposer,type AgentActualUsage,type AgentInputControls,type AgentInputDelivery} from '@dora-studio/agent-ui';
import {Color} from './Theme';
import '@dora-studio/agent-ui/style.css';

interface AgentComposerProps extends AgentInputControls {
	onVoiceAlert?:(message:string,type:"info"|"warning"|"error")=>void;
	transcribeVoice?:(wav:Blob,signal:AbortSignal)=>Promise<string>;
	compact?:boolean;prompt:string;loading:boolean;running:boolean;stopping?:boolean;canStop?:boolean;
	contextRatio?:number;usedTokens?:number;maxTokens?:number;actualUsage?:AgentActualUsage;
	hideContextUsage?:boolean;
	promptPlaceholder?:string;
	planMode?:boolean;
	llmConfigs?:Array<{id:string|number;name:string}>;llmConfigId?:string|number;
	status?:string;newSessionLabel?:string;newSessionLoading?:boolean;newSessionDisabled?:boolean;
	onPromptChange:(value:string)=>void;onSend:(delivery?:AgentInputDelivery,text?:string,requestId?:string)=>void|boolean|Promise<void|boolean>;
	onUploadAttachment?:(file:File,id:string,signal:AbortSignal)=>Promise<string>;attachmentScopeKey?:string;onStop:()=>void|Promise<void>;
	onNewSession?:()=>void|Promise<void>;
	onPlanModeChange?:(value:boolean)=>void|Promise<void>;onLLMConfigChange?:(value:string|number)=>void;
}

function compactNumber(value:number){if(value>=1_000_000)return`${(value/1_000_000).toFixed(1)}m`;if(value>=1_000)return`${(value/1_000).toFixed(1)}k`;return String(Math.max(0,Math.round(value)));}

const hiddenContextUsageLabel="dora-hidden-context-usage";

/** The Web IDE and Studio share the original MUI composer; this wrapper only adapts i18n and numeric model IDs. */
export default function AgentComposer(props:AgentComposerProps){
	const {t}=useTranslation();
	const compact=props.compact??false;
	const hideContextUsage=props.hideContextUsage===true;
	return <Box sx={{
		position:'relative',
		'& [data-agent-composer-compact] > :has(> textarea)':{
			'&:hover':{borderColor:Color.LineStrong},
			'&:focus-within':{borderColor:Color.TextPrimary},
		},
		...(hideContextUsage?{[`& [aria-label="${hiddenContextUsageLabel}"]`]:{display:'none'}}:{}),
	}}><SharedAgentComposer
		compact={props.compact??false} prompt={props.prompt} loading={props.loading} running={props.running}
		stopping={props.stopping??false} canStop={props.canStop??true}
		{...(props.status?{status:props.status}:{})}
		{...(!hideContextUsage?{contextRatio:props.contextRatio??0,usedTokens:props.usedTokens??0,maxTokens:props.maxTokens??64000}:{})}
		{...(!hideContextUsage&&props.actualUsage?{actualUsage:props.actualUsage}:{})}
		planMode={props.planMode??false}
		models={props.llmConfigs??[]} {...(props.llmConfigId===undefined?{}:{modelId:props.llmConfigId})}
		voice={props.transcribeVoice?{
			transcribe:props.transcribeVoice,
			onIssue:issue=>{
				const severity=issue==='noSpeech'?'info':issue==='permission'||issue==='unsupported'?'warning':'error';
				props.onVoiceAlert?.(t(`agent.voice.${issue}`),severity);
			},
			labels:{
				start:t('agent.voice.start'),cancel:t('agent.voice.cancel'),finish:t('agent.voice.finish'),
				opening:t('agent.voice.opening'),waiting:t('agent.voice.waiting'),recording:t('agent.voice.recording'),
				transcribing:t('agent.voice.transcribing'),
			},
		}:undefined}
		labels={{
            attachFiles:t('agent.attachFiles'),attachmentList:t('agent.attachmentList'),removeAttachment:name=>t('agent.removeAttachment',{name}),sendFailed:t('agent.attachmentSendFailed'),attachmentContext:t('agent.attachmentContext'),
			promptPlaceholder:props.promptPlaceholder??t('agent.promptPlaceholder'),planPromptPlaceholder:t('agent.planPromptPlaceholder'),send:t('agent.send'),stop:t('menu.stop'),stopping:t('agent.stopping'),
			planMode:t('agent.planMode'),planModeInactive:t('agent.planModeInactive'),planModeToggle:t('agent.planModeToggle'),
			selectModel:t('agent.selectModel'),modelForNextRun:t('agent.modelForNextRun'),contextUsage:(used,max,percent)=>hideContextUsage?hiddenContextUsageLabel:t('agent.contextEstimateTitle',{used,max,percent}),
			actualUsage:usage=>t(usage.cachedInputTokens===undefined?'agent.actualUsageTitle':'agent.actualUsageWithCacheTitle',{input:compactNumber(usage.inputTokens),output:compactNumber(usage.outputTokens),cached:compactNumber(usage.cachedInputTokens??0),cachePercent:usage.inputTokens>0?Math.round(((usage.cachedInputTokens??0)/usage.inputTokens)*100):0,requests:compactNumber(usage.requestCount??0)}),
		}}
        {...(props.pendingInputs?{pendingInputs:props.pendingInputs}:{})} canSteer={props.canSteer!==false}
        {...(props.onInputAction?{onInputAction:props.onInputAction}:{})}
        leadingAction={props.onNewSession?runAction=><Tooltip title={t('agent.newSessionHint')}><span><Button data-agent-new-session="true" size="small" aria-label={props.newSessionLabel} disabled={props.newSessionDisabled||props.newSessionLoading} onClick={()=>void runAction(()=>props.onNewSession?.())} sx={{minWidth:0,color:Color.TextSecondary}}>{props.newSessionLoading?<CircularProgress size={14}/>:<AddCommentOutlinedIcon sx={{fontSize:16}}/>}{!compact&&props.newSessionLabel}</Button></span></Tooltip>:undefined}
		onUploadAttachment={props.onUploadAttachment} attachmentScopeKey={props.attachmentScopeKey} onPromptChange={props.onPromptChange} onSend={props.onSend} onStop={props.onStop}
		{...(props.onPlanModeChange?{onPlanModeChange:props.onPlanModeChange}:{})}
		{...(props.onLLMConfigChange?{onModelChange:(value:string|number)=>props.onLLMConfigChange?.(value)}:{})}
	/></Box>;
}
