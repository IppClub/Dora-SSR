/* Copyright (c) 2017-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. */

import { Box, Button, ButtonBase, Collapse, IconButton, InputAdornment, Stack, TextField, Tooltip, Typography } from '@mui/material';
import AddIcon from '@mui/icons-material/Add';
import CloseIcon from '@mui/icons-material/Close';
import CodeIcon from '@mui/icons-material/Code';
import ExpandMoreIcon from '@mui/icons-material/ExpandMore';
import FolderOpenIcon from '@mui/icons-material/FolderOpen';
import PlayArrowIcon from '@mui/icons-material/PlayArrow';
import RefreshIcon from '@mui/icons-material/Refresh';
import SearchIcon from '@mui/icons-material/Search';
import SportsEsportsOutlinedIcon from '@mui/icons-material/SportsEsportsOutlined';
import { useId, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { MacScrollbar } from 'mac-scrollbar';
import Info from './Info';
import type { EntryLaunchInfo, RecentProjectRecord } from './Service';
import { Color } from './Theme';

interface ProjectListPanelProps {
	games: EntryLaunchInfo[];
	tools: EntryLaunchInfo[];
	recentProjects: RecentProjectRecord[];
	activeProjectRoot?: string;
	onNewProject: () => void;
	onRefresh: () => void;
	onOpenProject: (entry: EntryLaunchInfo) => void;
	onRunProject: (entry: EntryLaunchInfo) => void;
	onRevealProject: (entry: EntryLaunchInfo) => void;
	onLaunchTool: (entry: EntryLaunchInfo) => void;
}

export function getProjectRoot(entry: EntryLaunchInfo) {
	return entry.projectRoot ?? Info.path.dirname(entry.file);
}

function formatProjectKind(kind?: string) {
	switch (kind?.toLowerCase()) {
		case "godot": return "Godot";
		case "tic80":
		case "tic-80": return "TIC-80";
		case "dora":
		case undefined:
		case "": return "Dora";
		default: return kind;
	}
}

const focusStyle = {
	"&.Mui-focusVisible": { outline: `1px solid ${Color.Theme}`, outlineOffset: -2 },
};

const iconActionSx = {
	...focusStyle,
	width: 26,
	height: 26,
	borderRadius: '6px',
	color: Color.Secondary,
	'&:hover': { color: Color.TextPrimary, backgroundColor: Color.SurfaceHover },
};

const runActionSx = {
	...iconActionSx,
	'&:hover': { color: Color.Theme, backgroundColor: Color.ThemeMuted },
};

const rowDivider = 'rgba(255, 255, 255, 0.07)';

export default function ProjectListPanel({
	games, tools, recentProjects, activeProjectRoot, onNewProject, onRefresh,
	onOpenProject, onRunProject, onRevealProject, onLaunchTool,
}: ProjectListPanelProps) {
	const { t } = useTranslation();
	const [filter, setFilter] = useState("");
	const [recentOpen, setRecentOpen] = useState(true);
	const [toolsOpen, setToolsOpen] = useState(false);
	const recentId = useId();
	const toolsId = useId();
	const query = filter.trim().toLowerCase();
	const projectsByRoot = new Map(games.map(entry => [getProjectRoot(entry), entry]));
	const recent = query ? [] : [...recentProjects]
		.sort((a, b) => b.lastOpenedAt - a.lastOpenedAt)
		.flatMap(({ projectRoot }) => projectsByRoot.get(projectRoot) ?? [])
		.slice(0, 3);
	const allProjects = query
		? games.filter(entry => entry.name.toLowerCase().includes(query))
		: games;

	const renderRecentCard = (entry: EntryLaunchInfo) => {
		const active = activeProjectRoot === getProjectRoot(entry);
		const kindLabel = formatProjectKind(entry.projectKind);
		const subtitle = entry.builtin ? `${kindLabel} · ${t("menu.exampleBadge")}` : kindLabel;
		const isDefaultKind = kindLabel === "Dora";
		return (
			<Box
				key={`recent-${entry.file}-${entry.name}`}
				sx={{
					display: 'flex',
					alignItems: 'center',
					minWidth: 0,
					borderRadius: '10px',
					border: `1px solid ${active ? `${Color.Theme}66` : Color.Line}`,
					background: active
						? `linear-gradient(145deg, rgba(250, 192, 61, 0.13) 0%, #1b1b1b 78%)`
						: `linear-gradient(145deg, ${Color.SurfaceRaised} 0%, #1b1b1b 72%)`,
					boxShadow: '0 1px 0 rgba(255, 255, 255, 0.025) inset, 0 4px 14px rgba(0, 0, 0, 0.12)',
					transition: 'border-color 150ms ease, background 150ms ease',
					'&:hover': {
						borderColor: active ? `${Color.Theme}88` : Color.LineStrong,
						background: active
							? `linear-gradient(145deg, rgba(250, 192, 61, 0.16) 0%, #1e1e1e 78%)`
							: `linear-gradient(145deg, #292929 0%, ${Color.SurfaceRaised} 72%)`,
						'& .dora-card-actions': { opacity: 1 },
					},
					'&:focus-within .dora-card-actions': { opacity: 1 },
				}}
			>
				<ButtonBase
					onClick={() => onOpenProject(entry)}
					aria-current={active ? "true" : undefined}
					sx={{
						...focusStyle,
						flex: 1,
						minWidth: 0,
						px: 1.1,
						py: 0.9,
						gap: 1,
						justifyContent: 'flex-start',
						textAlign: 'left',
						borderRadius: '10px',
					}}
				>
					<Box sx={{
						width: 30,
						height: 30,
						flexShrink: 0,
						display: 'grid',
						placeItems: 'center',
						borderRadius: '8px',
						backgroundColor: '#252525',
						border: `1px solid ${active ? `${Color.Theme}44` : '#303030'}`,
						color: active ? Color.Theme : Color.Primary,
					}}>
						{isDefaultKind
							? <SportsEsportsOutlinedIcon sx={{ fontSize: 16 }} />
							: <CodeIcon sx={{ fontSize: 16 }} />}
					</Box>
					<Box sx={{ minWidth: 0, flex: 1 }}>
						<Typography
							title={entry.name}
							variant="body2"
							noWrap
							sx={{
								fontSize: '0.825rem',
								lineHeight: 1.35,
								color: Color.TextPrimary,
								fontWeight: 600,
							}}
						>
							{entry.name}
						</Typography>
						<Typography
							variant="caption"
							noWrap
							sx={{
								display: 'block',
								fontSize: '0.7rem',
								lineHeight: 1.3,
								color: Color.TextSecondary,
								opacity: 0.78,
							}}
						>
							{subtitle}
						</Typography>
					</Box>
				</ButtonBase>
				<Stack
					className="dora-card-actions"
					direction="row"
					spacing={0.25}
					sx={{
						pr: 0.65,
						flexShrink: 0,
						opacity: active ? 1 : 0.75,
						transition: 'opacity 140ms ease',
					}}
				>
					<Tooltip title={t("menu.run")}>
						<IconButton
							size="small"
							aria-label={t("menu.run")}
							onClick={(event) => { event.stopPropagation(); onRunProject(entry); }}
							sx={runActionSx}
						>
							<PlayArrowIcon sx={{ fontSize: 16 }} />
						</IconButton>
					</Tooltip>
					<Tooltip title={t("menu.browseProjectFiles")}>
						<IconButton
							size="small"
							aria-label={t("menu.browseProjectFiles")}
							onClick={(event) => { event.stopPropagation(); onRevealProject(entry); }}
							sx={iconActionSx}
						>
							<FolderOpenIcon sx={{ fontSize: 15 }} />
						</IconButton>
					</Tooltip>
				</Stack>
			</Box>
		);
	};

	const renderProjectRow = (entry: EntryLaunchInfo, index: number) => {
		const active = activeProjectRoot === getProjectRoot(entry);
		const kindLabel = formatProjectKind(entry.projectKind);
		const tag = kindLabel !== "Dora" ? kindLabel : entry.builtin ? t("menu.exampleBadge") : undefined;
		return (
			<Box
				key={`${entry.file}-${entry.name}`}
				sx={{
					display: 'flex',
					alignItems: 'center',
					minWidth: 0,
					borderBottom: index < allProjects.length - 1 ? `1px solid ${rowDivider}` : 'none',
					bgcolor: active ? Color.ThemeMuted : 'transparent',
					transition: 'background-color 120ms ease',
					'&:hover': {
						bgcolor: active ? Color.ThemeMuted : Color.SurfaceHover,
						'& .dora-row-actions': { opacity: 1 },
					},
					'&:focus-within .dora-row-actions': { opacity: 1 },
				}}
			>
				<ButtonBase
					onClick={() => onOpenProject(entry)}
					aria-current={active ? "true" : undefined}
					sx={{
						...focusStyle,
						flex: 1,
						minWidth: 0,
						minHeight: 34,
						pl: 1.25,
						pr: 0.5,
						py: 0.5,
						gap: 0.75,
						justifyContent: 'flex-start',
						textAlign: 'left',
					}}
				>
					<Typography
						title={entry.name}
						variant="body2"
						noWrap
						sx={{
							flex: 1,
							minWidth: 0,
							fontSize: '0.8125rem',
							color: active ? Color.Theme : Color.TextPrimary,
							fontWeight: active ? 600 : 400,
						}}
					>
						{entry.name}
					</Typography>
					{tag ? (
						<Typography
							component="span"
							variant="caption"
							sx={{
								flexShrink: 0,
								fontSize: '0.7rem',
								color: Color.TextSecondary,
								opacity: 0.72,
							}}
						>
							{tag}
						</Typography>
					) : null}
				</ButtonBase>
				<Stack
					className="dora-row-actions"
					direction="row"
					spacing={0.15}
					sx={{
						pr: 0.5,
						flexShrink: 0,
						opacity: active ? 1 : 0,
						transition: 'opacity 120ms ease',
						'@media (hover: none)': { opacity: 0.85 },
					}}
				>
					<Tooltip title={t("menu.run")}>
						<IconButton
							size="small"
							aria-label={t("menu.run")}
							onClick={(event) => { event.stopPropagation(); onRunProject(entry); }}
							sx={runActionSx}
						>
							<PlayArrowIcon sx={{ fontSize: 15 }} />
						</IconButton>
					</Tooltip>
					<Tooltip title={t("menu.browseProjectFiles")}>
						<IconButton
							size="small"
							aria-label={t("menu.browseProjectFiles")}
							onClick={(event) => { event.stopPropagation(); onRevealProject(entry); }}
							sx={iconActionSx}
						>
							<FolderOpenIcon sx={{ fontSize: 14 }} />
						</IconButton>
					</Tooltip>
				</Stack>
			</Box>
		);
	};

	return (
		<Stack sx={{ height: '100%', minWidth: 0, overflow: 'hidden' }}>
			<Stack spacing={1} sx={{ px: 1.25, pt: 1.25, pb: 1, flexShrink: 0 }}>
				<Stack direction="row" spacing={0.75} alignItems="center">
					<Button
						variant="outlined"
						size="small"
						startIcon={<AddIcon sx={{ fontSize: 17 }} />}
						onClick={onNewProject}
						data-first-project-new-button="true"
						sx={{
							...focusStyle,
							flex: 1,
							minWidth: 0,
							height: 32,
							px: 1.25,
							borderRadius: '8px',
							fontSize: '0.8125rem',
							fontWeight: 600,
							textTransform: 'none',
							color: Color.Theme,
							bgcolor: Color.ThemeMuted,
							borderColor: `${Color.Theme}4d`,
							'&:hover': {
								bgcolor: 'rgba(250, 192, 61, 0.2)',
								borderColor: `${Color.Theme}88`,
							},
						}}
					>
						{t("menu.newProject")}
					</Button>
					<Tooltip title={t("menu.reload")}>
						<IconButton
							size="small"
							aria-label={t("menu.reload")}
							onClick={onRefresh}
							sx={{
								...focusStyle,
								width: 32,
								height: 32,
								borderRadius: '8px',
								color: Color.Secondary,
								border: `1px solid ${Color.Line}`,
								'&:hover': {
									color: Color.TextPrimary,
									bgcolor: Color.SurfaceHover,
									borderColor: Color.LineStrong,
								},
							}}
						>
							<RefreshIcon sx={{ fontSize: 16 }} />
						</IconButton>
					</Tooltip>
				</Stack>
				<TextField
					size="small"
					value={filter}
					onChange={(event) => setFilter(event.target.value)}
					placeholder={t("menu.filterEntries")}
					sx={{
						'& .MuiOutlinedInput-root': { height: 32 },
						'& .MuiOutlinedInput-input': { py: 0.5, px: 0.5 },
					}}
					slotProps={{
						htmlInput: { 'aria-label': t("menu.filterEntries") },
						input: {
							startAdornment: (
								<InputAdornment position="start" sx={{ mr: 0.25 }}>
									<SearchIcon sx={{ fontSize: 15, color: Color.TextSecondary }} />
								</InputAdornment>
							),
							endAdornment: filter ? (
								<InputAdornment position="end" sx={{ ml: 0 }}>
									<IconButton
										size="small"
										aria-label={t("action.close")}
										onClick={() => setFilter("")}
										sx={{ p: 0.25, color: Color.Secondary, '&:hover': { color: Color.TextPrimary } }}
									>
										<CloseIcon sx={{ fontSize: 14 }} />
									</IconButton>
								</InputAdornment>
							) : undefined,
						},
					}}
				/>
			</Stack>
			{recent.length > 0 && (
				<Box component="section" sx={{
					flexShrink: 0,
					borderTop: `1px solid ${Color.Line}`,
					borderBottom: `1px solid ${Color.Line}`,
				}}>
					<ButtonBase
						onClick={() => setRecentOpen(open => !open)}
						aria-expanded={recentOpen}
						aria-controls={recentId}
						sx={{
							...focusStyle,
							width: '100%',
							minHeight: 34,
							px: 1.25,
							gap: 0.75,
							'&:hover': { bgcolor: Color.SurfaceHover },
						}}
					>
						<Typography
							component="h2"
							variant="body2"
							noWrap
							sx={{
								flex: 1,
								textAlign: 'left',
								fontSize: '0.78rem',
								color: Color.TextPrimary,
								fontWeight: 600,
							}}
						>
							{t("menu.recentProjects")}
						</Typography>
						<Typography component="span" variant="caption" sx={{ color: Color.TextSecondary }}>
							{recent.length}
						</Typography>
						<ExpandMoreIcon sx={{
							color: Color.TextSecondary,
							fontSize: 16,
							transition: 'transform 150ms ease',
							transform: recentOpen ? 'rotate(180deg)' : 'rotate(0deg)',
						}} />
					</ButtonBase>
					<Collapse in={recentOpen}>
						<Stack id={recentId} spacing={0.85} sx={{ px: 1.25, pb: 1.25 }}>
							{recent.map(renderRecentCard)}
						</Stack>
					</Collapse>
				</Box>
			)}
			<Box component="section" sx={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
				{!query && games.length > 0 && (
					<Stack
						direction="row"
						alignItems="center"
						spacing={0.75}
						sx={{
							flexShrink: 0,
							minHeight: 34,
							px: 1.25,
							borderBottom: `1px solid ${rowDivider}`,
						}}
					>
						<Typography
							component="h2"
							variant="body2"
							noWrap
							sx={{
								flex: 1,
								fontSize: '0.78rem',
								color: Color.TextPrimary,
								fontWeight: 600,
							}}
						>
							{t("menu.allProjects")}
						</Typography>
						<Typography component="span" variant="caption" sx={{ color: Color.TextSecondary }}>
							{games.length}
						</Typography>
					</Stack>
				)}
				<MacScrollbar skin="dark" style={{ flex: 1, minHeight: 0 }}>
					<Box sx={{ pb: 1 }}>
						{games.length === 0 ? (
							<Box sx={{
								m: 1.25,
								p: 1.75,
								border: `1px solid ${Color.Line}`,
								borderRadius: '10px',
								background: `linear-gradient(145deg, ${Color.SurfaceRaised} 0%, #1b1b1b 72%)`,
							}}>
								<Typography variant="body2" sx={{ color: Color.TextPrimary, fontWeight: 600 }}>
									{t("menu.noProjects")}
								</Typography>
								<Typography variant="caption" sx={{ display: 'block', mt: 0.5, color: Color.TextSecondary }}>
									{t("menu.noProjectsHint")}
								</Typography>
							</Box>
						) : query && allProjects.length === 0 ? (
							<Typography variant="body2" sx={{ px: 1.25, py: 1.25, fontSize: '0.8rem', color: Color.TextSecondary }}>
								{t("menu.noMatchingProjects")}
							</Typography>
						) : allProjects.map(renderProjectRow)}
					</Box>
				</MacScrollbar>
			</Box>
			<Box sx={{ borderTop: `1px solid ${Color.Line}`, bgcolor: Color.BackgroundDark, flexShrink: 0 }}>
				<ButtonBase
					onClick={() => setToolsOpen(open => !open)}
					aria-expanded={toolsOpen}
					aria-controls={toolsId}
					sx={{
						...focusStyle,
						width: '100%',
						minHeight: 36,
						px: 1.25,
						gap: 0.75,
						'&:hover': { bgcolor: Color.SurfaceHover },
					}}
				>
					<Typography
						variant="body2"
						noWrap
						sx={{
							flex: 1,
							textAlign: 'left',
							fontSize: '0.78rem',
							color: Color.TextPrimary,
							fontWeight: 600,
						}}
					>
						{t("menu.tools")}
					</Typography>
					<Typography component="span" variant="caption" sx={{ color: Color.TextSecondary }}>
						{tools.length}
					</Typography>
					<ExpandMoreIcon sx={{
						color: Color.TextSecondary,
						fontSize: 16,
						transition: 'transform 150ms ease',
						transform: toolsOpen ? 'rotate(180deg)' : 'rotate(0deg)',
					}} />
				</ButtonBase>
				<Collapse in={toolsOpen}>
					<MacScrollbar skin="dark" style={{ maxHeight: 'min(26dvh, 190px)' }}>
						<ToolList tools={tools} onLaunchTool={onLaunchTool} id={toolsId} />
					</MacScrollbar>
				</Collapse>
			</Box>
		</Stack>
	);
}

export function ToolList({tools, onLaunchTool, id}: Pick<ProjectListPanelProps, "tools" | "onLaunchTool"> & {id?: string}) {
	const { t } = useTranslation();
	return (
		<Box id={id} sx={{ borderTop: `1px solid ${rowDivider}` }}>
			{tools.length === 0 ? (
				<Typography variant="caption" sx={{ display: 'block', px: 1.25, py: 0.75, color: Color.TextSecondary }}>
					{t("menu.noTools")}
				</Typography>
			) : tools.map((entry, index) => (
				<ButtonBase
					key={`${entry.file}-${entry.name}`}
					onClick={() => onLaunchTool(entry)}
					sx={{
						...focusStyle,
						width: '100%',
						minHeight: 32,
						px: 1.25,
						py: 0.45,
						justifyContent: 'flex-start',
						borderBottom: index < tools.length - 1 ? `1px solid ${rowDivider}` : 'none',
						color: Color.Primary,
						transition: 'background-color 120ms ease, color 120ms ease',
						'&:hover': {
							bgcolor: Color.SurfaceHover,
							color: Color.TextPrimary,
						},
					}}
				>
					<Typography title={entry.name} variant="body2" noWrap sx={{ fontSize: '0.8rem' }}>
						{entry.name}
					</Typography>
				</ButtonBase>
			))}
		</Box>
	);
}
