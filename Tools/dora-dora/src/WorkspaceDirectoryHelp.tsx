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

import { Box, Button, Dialog, DialogActions, DialogContent, DialogTitle, Typography } from '@mui/material';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import Info from './Info';
import { Color } from './Theme';

export default function WorkspaceDirectoryHelp() {
	const { t } = useTranslation();
	const [open, setOpen] = useState(false);
	if (!["Windows", "macOS", "Linux"].includes(Info.platform)) return null;

	return <>
		<Box sx={{ px: 1.5, py: 0.5, flexShrink: 0 }}>
			<Typography variant="caption" sx={{ color: Color.TextSecondary }}>
				{t("workspaceDirectory.hint")}{' '}
				<Button size="small" onClick={() => setOpen(true)} sx={{ fontSize: 'inherit', textTransform: 'none', minWidth: 0 }}>
					{t("workspaceDirectory.showSteps")}
				</Button>
			</Typography>
		</Box>
		<Dialog open={open} onClose={() => setOpen(false)} aria-labelledby="workspace-directory-title" maxWidth="sm" fullWidth>
			<DialogTitle id="workspace-directory-title">{t("workspaceDirectory.title")}</DialogTitle>
			<DialogContent>
				<Typography>{t("workspaceDirectory.host")}</Typography>
				<Box component="ol" sx={{ pl: 3, mb: 0, '& li + li': { mt: 1.5 } }}>
					<Typography component="li">
						{t("workspaceDirectory.closePages")}
						{Info.platform !== "Linux" && <> {t("workspaceDirectory.closeEmbedded")}</>}
					</Typography>
					<Typography component="li">{t("workspaceDirectory.openSettings")}</Typography>
					<Typography component="li">{t("workspaceDirectory.selectFolder")}</Typography>
				</Box>
			</DialogContent>
			<DialogActions>
				<Button onClick={() => setOpen(false)}>{t("menu.close")}</Button>
			</DialogActions>
		</Dialog>
	</>;
}
