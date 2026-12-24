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

import { Box, Button, Dialog, DialogActions, DialogContent, DialogTitle, MenuItem, TextField } from '@mui/material';
import { useTranslation } from 'react-i18next';
import { Color } from './Theme';

export const folderProjectTypes = ["TypeScript", "TSX", "Teal", "Lua", "YueScript", "Wa", "Godot 2D", "Godot 3D"] as const;
export type FolderProjectType = typeof folderProjectTypes[number];

export function isValidProjectName(name: string) {
	const trimmed = name.trim();
	return trimmed.length > 0 && !trimmed.startsWith(".") && !trimmed.endsWith(".") && trimmed.toLowerCase() !== "node_modules"
		&& !/[<>:"/\\|?*]/u.test(trimmed) && !Array.from(trimmed).some(char => char.charCodeAt(0) < 32)
		&& !/^(con|prn|aux|nul|com[1-9]|lpt[1-9])(?:\.|$)/i.test(trimmed);
}

interface NewProjectDialogProps {
	open: boolean;
	name: string;
	projectType: FolderProjectType;
	creating: boolean;
	error: string | null;
	touring: boolean;
	onNameChange: (name: string) => void;
	onTypeChange: (type: FolderProjectType) => void;
	onCancel: () => void;
	onCreate: () => void;
}

export default function NewProjectDialog({
	open, name, projectType, creating, error, touring, onNameChange, onTypeChange, onCancel, onCreate,
}: NewProjectDialogProps) {
	const { t } = useTranslation();
	const valid = isValidProjectName(name);
	const nameError = name.trim() && !valid ? t("menu.invalidProjectName") : undefined;
	return (
		<Dialog open={open} onClose={creating ? undefined : onCancel} fullWidth maxWidth="xs" transitionDuration={0}
			disableEnforceFocus={touring} aria-labelledby="new-project-title">
			<Box component="form" onSubmit={(event) => {
				event.preventDefault();
				if (valid && !creating) onCreate();
			}}>
				<DialogTitle id="new-project-title">{t("menu.newProject")}</DialogTitle>
				<DialogContent sx={{ display: 'grid', gap: 2, pt: '8px !important' }}>
					<TextField autoFocus autoComplete="off" fullWidth size="small" label={t("menu.projectName")}
						value={name} disabled={creating} error={Boolean(nameError || error)} helperText={nameError ?? error}
						slotProps={{ htmlInput: { "data-first-project-name": "true" } }}
						onChange={(event) => onNameChange(event.target.value)} />
					<TextField select fullWidth size="small" label={t("file.projectType")} value={projectType}
						disabled={creating} onChange={(event) => onTypeChange(event.target.value as FolderProjectType)}>
						{folderProjectTypes.map(type => <MenuItem key={type} value={type}>{type}</MenuItem>)}
					</TextField>
				</DialogContent>
				<DialogActions sx={{ px: 2, py: 1.25, borderTop: `1px solid ${Color.Line}` }}>
					<Button variant="text" onClick={onCancel} disabled={creating} sx={{ color: Color.TextSecondary, '&:hover': { color: Color.TextPrimary, backgroundColor: Color.SurfaceHover } }}>
						{t("action.cancel")}
					</Button>
					<Button type="submit" variant="text" disabled={!valid || creating} data-first-project-create="true" sx={{ color: Color.Theme, '&:hover': { backgroundColor: Color.ThemeMuted } }}>
						{t(creating ? "menu.creatingProject" : "menu.createProject")}
					</Button>
				</DialogActions>
			</Box>
		</Dialog>
	);
}
