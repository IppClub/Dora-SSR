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

import { Box, ButtonBase, Typography } from '@mui/material';
import { useTranslation } from 'react-i18next';
import type { EntryLaunchInfo } from './Service';
import { Color } from './Theme';

interface ToolListProps {
	id?: string;
	tools: EntryLaunchInfo[];
	onLaunchTool: (entry: EntryLaunchInfo) => void;
}

const focusStyle = {
	"&.Mui-focusVisible": { outline: `1px solid ${Color.Theme}`, outlineOffset: -2 },
};

const rowDivider = 'rgba(255, 255, 255, 0.07)';

export function ToolList({tools, onLaunchTool, id}: ToolListProps) {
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
