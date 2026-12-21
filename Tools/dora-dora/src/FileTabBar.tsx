/* Copyright (c) 2017-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

import React, { memo, useState } from 'react';
import { styled } from '@mui/material/styles';
import Tabs from '@mui/material/Tabs';
import Tab from '@mui/material/Tab';
import Box from '@mui/material/Box';
import { StyledMenu, StyledMenuItem } from './Menu';
import ListItemIcon from '@mui/material/ListItemIcon';
import ListItemText from '@mui/material/ListItemText';
import { LuFileCode, LuFolder } from "react-icons/lu";
import { IoIosClose } from "react-icons/io";
import {
	AiOutlineClose,
	AiOutlineSave,
	AiFillSave,
	AiFillCloseCircle,
	AiOutlineCloseCircle,
} from 'react-icons/ai';
import { useTranslation } from 'react-i18next';
import { Color } from './Theme';
import { Tooltip } from '@mui/material';

export type TabStatus = "normal" | "warning" | "error";

interface TabItem {
	folder?: boolean;
	key: string;
	title: string;
	contentModified: string | null;
	status: TabStatus;
}

export interface FileTabBarProps {
	index: number | null;
	items: TabItem[];
	onChange: (index: number) => void;
	onMenuClick: (event: TabMenuEvent) => void;
	onTabClose: (key: string) => void;
	compact?: boolean;
};

interface StyledTabsProps {
	children?: React.ReactNode;
	value: number | false;
	scrollButtons?: boolean | 'auto';
	onChange?: (event: React.SyntheticEvent, newValue: number) => void;
	compact?: boolean;
}

export const StyledTabs = styled((props: StyledTabsProps) => {
	const { compact: _compact, ...tabsProps } = props;
	return <Tabs
		variant='scrollable'
		selectionFollowsFocus
		{...tabsProps}
		slotProps={{
			indicator: {
				children: <span className="MuiTabs-indicatorSpan" />
			}
		}}
	/>;
})<{ compact?: boolean }>(({ compact }) => ({
	margin: 0,
	minHeight: compact ? 40 : 48,
	'& .MuiTabs-indicator': {
		top: 0,
		display: 'flex',
		justifyContent: 'center',
		backgroundColor: 'transparent',
	},
	'& .MuiTabs-indicatorSpan': {
		width: '100%',
		backgroundColor: Color.Theme,
	},
}));

interface StyledTabProps {
	label: React.ReactNode;
	tooltip: string;
	status: TabStatus;
	onContextMenu: (event: React.MouseEvent) => void;
	onTabClose?: (key: string) => void;
	compact?: boolean;
}

export const StyledTab = styled((props: StyledTabProps) => {
	const { label, tooltip, onTabClose } = props;
	const newProps = { ...props };
	delete newProps.onTabClose;
	delete newProps.compact;
	return (
		<Tooltip arrow title={tooltip}>
			<Tab
				{...newProps}
				data-file-key={tooltip}
				label={
					<Box component="span" sx={{ display: 'flex', alignItems: 'center', maxWidth: '100%' }}>
						<Box component="span" sx={{ minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', display: 'inline-flex', gap: 1, alignItems: 'center' }}>
							{label}
						</Box>
						<Box
							component="span"
							aria-label="Close tab"
							onClick={(event) => {
								event.preventDefault();
								event.stopPropagation();
								if (onTabClose) {
									onTabClose(tooltip);
								}
							}}
							onMouseDown={(event) => {
								event.preventDefault();
								event.stopPropagation();
							}}
							onPointerDown={(event) => {
								event.preventDefault();
								event.stopPropagation();
							}}
							sx={{
								display: 'inline-flex',
								alignItems: 'center',
								justifyContent: 'center',
								width: 24,
								height: 24,
								marginLeft: 0.5,
								flexShrink: 0,
								color: Color.Secondary,
								opacity: 0.65,
								borderRadius: 1,
								'&:hover': {
									opacity: 1,
									backgroundColor: Color.Line,
								},
							}}
						>
							<IoIosClose size={20} />
						</Box>
					</Box>
				}
			/>
		</Tooltip>
	);
})(({ theme, status, compact }) => {
	let color = '#bbc0c7';
	let selectedColor = '#edf0f5';
	switch (status) {
		case "error":
			color = "rgba(233, 133, 116, 0.7)";
			selectedColor = "rgb(233, 133, 116)";
			break;
		case "warning":
			color = "rgba(200, 177, 136, 0.7)";
			selectedColor = "rgb(200, 177, 136)";
			break;
	}
	return {
		textTransform: 'none',
		fontWeight: theme.typography.fontWeightRegular,
		fontSize: theme.typography.pxToRem(14),
		borderRight: '1px solid #2d3239',
		'&:hover': { backgroundColor: Color.SurfaceHover },
		minHeight: compact ? 40 : 48,
		minWidth: 0,
		maxWidth: `min(240px, calc(100% - ${theme.spacing(1)}))`,
		paddingLeft: theme.spacing(compact ? 1 : 1.5),
		paddingRight: theme.spacing(compact ? 0.5 : 1),
		color,
		'&.Mui-selected': {
			color: selectedColor,
			backgroundColor: '#151619',
		},
		'&.Mui-focusVisible': {
			backgroundColor: 'rgba(250, 192, 61, 0.14)',
		},
	};
});

export type TabMenuEvent =
	"Save" |
	"SaveAll" |
	"Close" |
	"CloseOthers" |
	"CloseAll";

export default memo(function FileTabBar(props: FileTabBarProps) {
	const { index, items = [], onChange, onMenuClick, onTabClose, compact = false } = props;
	const [anchorEl, setAnchorEl] = useState<Element | null>(null);
	const [value, setValue] = useState<number | false>(false);
	const { t } = useTranslation();

	if (index !== null && index !== value) {
		setValue(index);
	} else if (index === null && value !== false) {
		setValue(false);
	}

	const handleChange = (_event: React.SyntheticEvent, newValue: number) => {
		setValue(newValue);
		onChange(newValue);
	};

	const onContextMenu = (event: React.MouseEvent) => {
		setAnchorEl(event.currentTarget);
	};

	const handleClose = (event: TabMenuEvent) => {
		setAnchorEl(null);
		onMenuClick(event);
	};

	return (
		<Box width={'100%'}>
			<StyledTabs
				value={value}
				scrollButtons="auto"
				onChange={handleChange}
				aria-label="styled tabs"
				compact={compact}
			>
				{
					items.map(item =>
						<StyledTab
							onContextMenu={onContextMenu}
							onTabClose={onTabClose}
							key={item.key}
							tooltip={item.key}
							label={<>{item.folder ? <LuFolder /> : <LuFileCode />}<span style={{overflow: 'hidden', textOverflow: 'ellipsis'}}>{item.contentModified !== null ? '*' + item.title : item.title}</span></>}
							status={item.status}
							compact={compact}
						/>
					)
				}
			</StyledTabs>
			<StyledMenu
				id="dora-menu"
				anchorEl={anchorEl}
				keepMounted
				autoFocus={false}
				open={Boolean(anchorEl)}
				onClose={handleClose}
			>
				<StyledMenuItem onClick={() => handleClose('Save')}>
					<ListItemIcon>
						<AiOutlineSave />
					</ListItemIcon>
					<ListItemText primary={t("menu.save")} />
					<div style={{ fontSize: 10, color: Color.TextSecondary }}>Mod+S</div>
				</StyledMenuItem>
				<StyledMenuItem onClick={() => handleClose('SaveAll')}>
					<ListItemIcon>
						<AiFillSave />
					</ListItemIcon>
					<ListItemText primary={t("menu.saveAll")} />
					<div style={{ fontSize: 10, color: Color.TextSecondary }}>Mod+Shift+S</div>
				</StyledMenuItem>
				<StyledMenuItem onClick={() => handleClose('Close')}>
					<ListItemIcon>
						<AiOutlineClose />
					</ListItemIcon>
					<ListItemText primary={t("menu.close")} />
					<div style={{ fontSize: 10, color: Color.TextSecondary }}>Mod+W</div>
				</StyledMenuItem>
				<StyledMenuItem onClick={() => handleClose('CloseAll')}>
					<ListItemIcon>
						<AiFillCloseCircle />
					</ListItemIcon>
					<ListItemText primary={t("menu.closeAll")} />
					<div style={{ fontSize: 10, color: Color.TextSecondary }}>Mod+Shift+W</div>
				</StyledMenuItem>
				<StyledMenuItem onClick={() => handleClose('CloseOthers')}>
					<ListItemIcon>
						<AiOutlineCloseCircle />
					</ListItemIcon>
					<ListItemText primary={t("menu.closeOthers")} />
				</StyledMenuItem>
			</StyledMenu>
		</Box>
	);
}, (prevProps, nextProps) => {
	return prevProps.index === nextProps.index &&
		prevProps.items.length === nextProps.items.length &&
		prevProps.onChange === nextProps.onChange &&
		prevProps.onMenuClick === nextProps.onMenuClick &&
		prevProps.items.every((item, index) => {
			const nextItem = nextProps.items[index];
			return item.key === nextItem.key &&
				item.title === nextItem.title &&
				item.contentModified === nextItem.contentModified &&
				item.status === nextItem.status;
		});
});
