/* Copyright (c) 2017-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

import React, { memo, useEffect, useMemo, useRef, useState } from 'react';
import { StyledMenu, StyledMenuItem } from './Menu';
import ListItemIcon from '@mui/material/ListItemIcon';
import ListItemText from '@mui/material/ListItemText';
import GlobalStyles from '@mui/material/GlobalStyles';
import IconButton from '@mui/material/IconButton';
import Tooltip from '@mui/material/Tooltip';
import Badge from '@mui/material/Badge';
import Stack from '@mui/material/Stack';
import Refresh from '@mui/icons-material/Refresh';
import AutoAwesomeIcon from '@mui/icons-material/AutoAwesome';
import CheckBoxOutlineBlankIcon from '@mui/icons-material/CheckBoxOutlineBlank';
import CheckBoxIcon from '@mui/icons-material/CheckBox';
import DeleteOutlineIcon from '@mui/icons-material/DeleteOutline';
import ContentCopyIcon from '@mui/icons-material/ContentCopy';
import DriveFileMoveIcon from '@mui/icons-material/DriveFileMove';
import DragIndicatorIcon from '@mui/icons-material/DragIndicator';
import CloseIcon from '@mui/icons-material/Close';
import {
	AiOutlineFolder,
	AiOutlineFolderOpen,
	AiOutlineFile,
	AiOutlineFileAdd,
	AiOutlineDelete,
	AiOutlineEdit,
	AiOutlineSetting,
	AiFillFileZip,
	AiOutlineUpload,
	AiOutlineComment,
} from 'react-icons/ai';
import { RiListIndefinite } from "react-icons/ri";
import { RxClipboardCopy } from "react-icons/rx";
import { GoFileCode, GoChecklist } from "react-icons/go";
import { FcImageFile } from 'react-icons/fc';
import { SiWebassembly } from 'react-icons/si';
import { BsBoxSeam, BsGrid3X3Gap } from 'react-icons/bs';
import { CaretDownFilled } from '@ant-design/icons';
import { ConfigProvider, Tree, theme as antdTheme } from 'antd';
import type { TreeDataNode, TreeNodeProps, TreeProps } from 'antd';
import luaLogo from './lua.png';
import yueLogo from './yuescript.png';
import tealLogo from './teal.png';
import typescriptLogo from './typescript.png';
import blocklyLogo from './blockly.png';
import spineLogo from './spine.png';
import waLogo from './wa.svg';
import tic80Logo from './tic80.png';
import yarnLogo from './yarn.png';
import doraAnimationLogo from './dora-animation.png';
import doraBodyLogo from './dora-body.png';
import { getGodotFileIcon } from './GodotIcons';
import { DiCode } from 'react-icons/di';
import { TbMusic, TbSql } from 'react-icons/tb';
import { SiNodered } from 'react-icons/si';
import { VscMarkdown } from 'react-icons/vsc';
import { MacScrollbar } from 'mac-scrollbar';
import { useTranslation } from 'react-i18next';
import Info from './Info';
import { Color } from './Theme';

export interface TreeDataType extends TreeDataNode {
	key: string;
	dir: boolean;
	root?: boolean;
	builtin?: boolean;
	title: string;
	children?: TreeDataType[];
};

const canCheckNode = (node: TreeDataType) =>
	!node.root && !node.builtin && !node.disabled && !node.disableCheckbox && node.checkable !== false;

// Keep inferred parent checks out of batch operations. Explicit folders also
// cover children that are loaded after the folder was checked.
const treeSelection = (tree: TreeDataType[], selected: Set<string>, changes?: Set<string>, checking = false) => {
	const checked = new Set<string>();
	const targets = new Set<string>();
	const visit = (node: TreeDataType, inherited = false, override?: boolean): boolean => {
		if (node.builtin || node.disabled || node.disableCheckbox || node.checkable === false) return false;
		const forced = changes?.has(node.key) ? checking : override;
		const explicit = forced ?? (inherited || selected.has(node.key));
		let full = node.children?.length ? true : explicit;
		for (const child of node.children ?? []) {
			if (!visit(child, explicit, forced)) full = false;
		}
		if (full && !node.root) {
			checked.add(node.key);
			if (explicit) targets.add(node.key);
		}
		return full;
	};
	for (const node of tree) visit(node);
	return { checked, targets };
};

const buildVisibleTreeData = (
	nodes: TreeDataType[],
	expandedKeys: ReadonlySet<string>
): TreeDataType[] => nodes.map((node) => {
	const disableCheckbox = node.root || node.builtin;
	if (!node.dir) {
		if (node.isLeaf && !disableCheckbox) return node;
		return { ...node, isLeaf: true, disableCheckbox };
	}
	if (node.children === undefined || node.children.length === 0) {
		return disableCheckbox ? { ...node, disableCheckbox } : node;
	}
	return {
		...node,
		disableCheckbox,
		isLeaf: false,
		children: expandedKeys.has(node.key)
			? buildVisibleTreeData(node.children, expandedKeys)
			: undefined,
	};
});

const collectLoadedKeys = (nodes: TreeDataType[], loadedKeys: string[]) => {
	for (const node of nodes) {
		if (node.dir && node.children !== undefined) {
			loadedKeys.push(node.key);
			collectLoadedKeys(node.children, loadedKeys);
		}
	}
};

const switcherIcon = (props: TreeNodeProps) => {
	if (props.isLeaf) return null;
	if ((props.data as TreeDataType | undefined)?.root) {
		return <Refresh sx={{ fontSize: 14 }} />;
	}
	return (
		<CaretDownFilled style={{
			fontSize: 10,
			transform: `rotate(${props.expanded ? 0 : -90}deg)`,
			transition: 'transform 0.3s',
		}} />
	);
};

const fileIcon = (props: TreeNodeProps) => {
	if (props.data !== undefined) {
		const data = props.data as TreeDataType;
		if (data.dir) {
			if (props.expanded && data.children !== undefined && data.children.length > 0) {
				return <AiOutlineFolderOpen />;
			} else {
				return <AiOutlineFolder />;
			}
		} else {
			const godotIcon = getGodotFileIcon(data.key);
			if (godotIcon !== undefined) {
				return <img src={godotIcon} alt="Godot resource" width={14} height={14} style={{ objectFit: 'contain' }} />;
			}
			if (data.key.toLowerCase().endsWith(".b.lua")) {
				return <img src={doraBodyLogo} alt="body" width="14px" height="14px" style={{ objectFit: 'contain' }} />;
			}
			switch (Info.path.extname(data.key).toLowerCase()) {
				case ".lua":
					return <img src={luaLogo} alt="lua" width="14px" height="14px" />;
				case ".tl":
					return <img src={tealLogo} alt="teal" width="12px" height="12px" />;
				case ".yue":
					return <img src={yueLogo} alt="yue" width="14px" height="14px" />;
				case ".tsx":
				case ".ts":
					return <img src={typescriptLogo} alt="typescript" width="12px" height="12px" />;
				case ".xml":
					return <DiCode size={14} />;
				case ".model":
					return <img src={doraAnimationLogo} alt="model" width="14px" height="14px" style={{ objectFit: 'contain' }} />;
				case ".par":
					return <AutoAwesomeIcon sx={{ fontSize: 14, color: "#fac03d" }} />;
				case ".clip":
					return <BsGrid3X3Gap size={13} color="#5cc8ff" />;
				case ".db":
					return <TbSql size={14} />;
				case ".md":
					return <VscMarkdown size={14} />;
				case ".png":
				case ".jpg":
					return <FcImageFile size={14} />;
				case ".wav":
				case ".ogg":
				case ".mp3":
					return <TbMusic size={14} color="#fac03d" />;
				case ".wasm":
					return <SiWebassembly size={12} />;
				case ".skel":
					return <img src={spineLogo} alt="spine" width="14px" height="14px" />;
				case ".yarn":
					return <img src={yarnLogo} alt="yarn" width="14px" height="14px" />;
				case ".bl":
					return <img src={blocklyLogo} alt="blockly" width="12px" height="12px" />;
				case ".vs":
					return <SiNodered size={12} />;
				case ".zip":
					return <AiFillFileZip color='fac03d' />;
				case ".wa":
					return <img src={waLogo} alt="wa" width="12px" height="12px" />;
				case ".tic":
					return <img src={tic80Logo} alt="tic80" width="14px" height="14px" />;
				case ".mod":
					return <AiOutlineSetting size={14} />;
			}
		}
	}
	return <AiOutlineFile />;
};

export type TreeMenuEvent = "New" | "Rename" | "Delete" | "Upload" | "Export" | "Cancel" | "Unzip" | "Pack Atlas" | "View Compiled" | "Copy Path" | "Build" | "Declaration" | "Update Dora" | "Dora";

export interface FileTreeProps {
	selectedKeys: string[];
	checkedKeys: string[];
	expandedKeys: string[];
	treeData: TreeDataType[];
	scrollRequest: number;
	resizing: boolean;
	multiSelectMode: boolean;
	batchTargetMode: "copy" | "move" | null;
	onSelect: (selectedNodes: TreeDataType[]) => void;
	onCheck: (checkedKeys: string[]) => void;
	onToggleMultiSelect: () => void;
	onBatchAction: (action: "delete" | "copy" | "move") => void;
	onBatchTarget: (target: TreeDataType) => void;
	onCancelBatchTarget: () => void;
	onMenuClick: (event: TreeMenuEvent, data?: TreeDataType) => void;
	onExpand: (key: string[], info?: { node: TreeDataType; expanded: boolean }) => void;
	loadData: (node: TreeDataType) => Promise<void>;
	onDrop: (self: TreeDataType, target: TreeDataType) => void;
	onImport: (dir: string, data: DataTransfer) => void;
};

export default memo(function FileTree(props: FileTreeProps) {
	const {
		treeData,
		expandedKeys,
		selectedKeys,
		checkedKeys: selectedPaths,
		scrollRequest,
		resizing,
		multiSelectMode,
		batchTargetMode,
	} = props;
	const visibleTreeData = useMemo(
		() => buildVisibleTreeData(treeData, new Set(expandedKeys)),
		[treeData, expandedKeys]
	);
	const loadedKeys = useMemo(() => {
		const keys: string[] = [];
		collectLoadedKeys(treeData, keys);
		return keys;
	}, [treeData]);
	const scrollContainerRef = useRef<HTMLElement>(null);
	const treeRef = useRef<React.ComponentRef<typeof Tree>>(null);
	const checkedKeys = useMemo(() => selectedPaths.length
		? [...treeSelection(treeData, new Set(selectedPaths)).checked] : [], [treeData, selectedPaths]);
	const selectionPropsRef = useRef({ checkedKeys, selectedPaths, onCheck: props.onCheck });
	selectionPropsRef.current = { checkedKeys, selectedPaths, onCheck: props.onCheck };
	useEffect(() => {
		const container = scrollContainerRef.current;
		if (!container || !multiSelectMode || batchTargetMode !== null) return;
		const nodes: TreeDataType[] = [];
		const collect = (items: TreeDataType[]) => {
			for (const item of items) {
				nodes.push(item);
				if (item.children) collect(item.children);
			}
		};
		collect(visibleTreeData);
		const indices = new Map(nodes.map((node, index) => [node.key, index]));
		let gesture: {
			pointerId: number; x: number; y: number; startX: number; startY: number;
			lastIndex: number; selected: Set<string>; changes: Set<string>; checking: boolean; active: boolean;
		} | null = null;
		let frame = 0;
		let suppressClick = false;
		const rowIndex = (target: EventTarget | null) => {
			if (!(target instanceof Element)) return undefined;
			const row = target.closest(".ant-tree-treenode");
			const key = row?.querySelector<HTMLElement>("[data-selection-key]")?.dataset.selectionKey;
			return key === undefined ? undefined : indices.get(key);
		};
		const paint = (index: number) => {
			if (!gesture) return;
			let changed = false;
			for (let i = Math.min(gesture.lastIndex, index); i <= Math.max(gesture.lastIndex, index); i++) {
				const node = nodes[i];
				if (!canCheckNode(node)) continue;
				if (gesture.changes.has(node.key)) continue;
				gesture.changes.add(node.key);
				changed = true;
			}
			gesture.lastIndex = index;
			if (changed) selectionPropsRef.current.onCheck([
				...treeSelection(treeData, gesture.selected, gesture.changes, gesture.checking).targets
			]);
		};
		const tick = () => {
			if (!gesture?.active) return;
			const holder = container.querySelector<HTMLElement>(".ant-tree-list-holder");
			if (holder) {
				const bounds = holder.getBoundingClientRect();
				// Only scroll while the pointer remains near this list horizontally.
				if (gesture.x >= bounds.left && gesture.x <= bounds.right) {
					const edge = Math.min(32, bounds.height / 3);
					const delta = gesture.y < bounds.top + edge
						? -Math.min(12, (bounds.top + edge - gesture.y) / 2)
						: gesture.y > bounds.bottom - edge
							? Math.min(12, (gesture.y - bounds.bottom + edge) / 2) : 0;
					holder.scrollTop += delta;
					const y = Math.max(bounds.top + 1, Math.min(bounds.bottom - 1, gesture.y));
					for (const row of holder.querySelectorAll<HTMLElement>(".ant-tree-treenode")) {
						const rect = row.getBoundingClientRect();
						if (y >= rect.top && y < rect.bottom) {
							const index = rowIndex(row);
							if (index !== undefined) paint(index);
							break;
						}
					}
				}
			}
			frame = window.requestAnimationFrame(tick);
		};
		const finish = () => {
			if (gesture?.active) suppressClick = true;
			gesture = null;
			window.cancelAnimationFrame(frame);
			container.classList.remove("dora-resource-tree-selecting");
		};
		const down = (event: PointerEvent) => {
			if (event.pointerType !== "mouse" || event.button !== 0) return;
			finish();
			suppressClick = false;
			if (!(event.target instanceof Element)
				|| event.target.closest(".ant-tree-switcher, .ant-tree-indent")) return;
			const index = rowIndex(event.target);
			if (index === undefined) return;
			const node = nodes[index];
			if (!canCheckNode(node)) return;
			const { checkedKeys, selectedPaths } = selectionPropsRef.current;
			gesture = {
				pointerId: event.pointerId, x: event.clientX, y: event.clientY,
				startX: event.clientX, startY: event.clientY, lastIndex: index,
				selected: new Set(selectedPaths), changes: new Set(), checking: !checkedKeys.includes(node.key), active: false,
			};
		};
		const move = (event: PointerEvent) => {
			if (!gesture || event.pointerId !== gesture.pointerId) return;
			if ((event.buttons & 1) === 0) { finish(); return; }
			gesture.x = event.clientX;
			gesture.y = event.clientY;
			if (!gesture.active) {
				if (Math.hypot(event.clientX - gesture.startX, event.clientY - gesture.startY) < 4) return;
				gesture.active = true;
				container.classList.add("dora-resource-tree-selecting");
				window.getSelection()?.removeAllRanges();
				paint(gesture.lastIndex);
				frame = window.requestAnimationFrame(tick);
			}
			event.preventDefault();
			const index = container.contains(event.target as Node) ? rowIndex(event.target) : undefined;
			if (index !== undefined) paint(index);
		};
		const up = (event: PointerEvent) => {
			if (event.pointerId === gesture?.pointerId) finish();
		};
		const click = (event: MouseEvent) => {
			if (!suppressClick || event.detail === 0) return;
			suppressClick = false;
			event.preventDefault();
			event.stopPropagation();
		};
		container.addEventListener("pointerdown", down);
		container.addEventListener("click", click, true);
		window.addEventListener("pointermove", move, { passive: false });
		window.addEventListener("pointerup", up);
		window.addEventListener("pointercancel", up);
		window.addEventListener("blur", finish);
		return () => {
			finish();
			container.removeEventListener("pointerdown", down);
			container.removeEventListener("click", click, true);
			window.removeEventListener("pointermove", move);
			window.removeEventListener("pointerup", up);
			window.removeEventListener("pointercancel", up);
			window.removeEventListener("blur", finish);
		};
	}, [multiSelectMode, batchTargetMode, visibleTreeData, treeData]);
	const [viewport, setViewport] = useState({ height: 1, width: 0, font: "14px sans-serif" });
	const treeViewportHeight = Math.max(1, viewport.height - 20); // Tree padding: 10px on each side.
	// Keep horizontal wheel support enabled when the empty tree first mounts.
	const treeViewportWidth = Math.max(1, viewport.width - 20);
	useEffect(() => {
		const container = scrollContainerRef.current;
		if (!container) return;
		const measure = () => {
			const style = getComputedStyle(container.querySelector(".dora-resource-tree") ?? container);
			const next = {
				height: Math.max(1, container.clientHeight),
				width: container.clientWidth,
				font: `${style.fontSize} ${style.fontFamily}`,
			};
			setViewport(previous => previous.height === next.height && previous.width === next.width && previous.font === next.font
				? previous : next);
		};
		measure();
		const observer = new ResizeObserver(measure);
		observer.observe(container);
		return () => observer.disconnect();
	}, []);
	// Virtual rows cannot measure offscreen titles. Supply their width explicitly
	// so long filenames remain horizontally scrollable without mounting every row.
	const treeScrollWidth = useMemo(() => {
		const context = document.createElement("canvas").getContext("2d");
		if (!context) return treeViewportWidth;
		context.font = viewport.font;
		let width = treeViewportWidth;
		const visit = (nodes: TreeDataType[], depth: number) => {
			for (const node of nodes) {
				width = Math.max(width, Math.ceil(context.measureText(node.title).width) + depth * 18 + (multiSelectMode ? 100 : 80));
				if (node.children) visit(node.children, depth + 1);
			}
		};
		visit(visibleTreeData, 0);
		return width;
	}, [visibleTreeData, treeViewportWidth, viewport.font, multiSelectMode]);
	const touchLongPressTimerRef = useRef<number | null>(null);
	const touchStartRef = useRef<{
		identifier: number;
		x: number;
		y: number;
	} | null>(null);
	const touchDragAllowedRef = useRef(false);
	const touchDragBlockedRef = useRef(false);
	const lastInputWasTouchRef = useRef(false);
	const [anchorItem, setAnchorItem] = useState<null | {
		target: Element;
		data: TreeDataType;
		position: { top: number; left: number };
	}>(null);
	const [menuOpen, setMenuOpen] = useState(false);
	const [suppressResizeScrollbar, setSuppressResizeScrollbar] = useState(false);
	const { t } = useTranslation();

	const cancelTouchLongPress = () => {
		if (touchLongPressTimerRef.current !== null) {
			window.clearTimeout(touchLongPressTimerRef.current);
			touchLongPressTimerRef.current = null;
		}
	};

	const startTouchLongPress = (
		event: React.PointerEvent<HTMLSpanElement>,
		node: TreeDataType
	) => {
		if (
			event.pointerType !== "touch"
			|| multiSelectMode
			|| (
				event.target instanceof Element
				&& event.target.closest("[data-touch-drag-handle]") !== null
			)
		) {
			return;
		}
		cancelTouchLongPress();
		const target = event.currentTarget;
		const position = {
			top: event.clientY,
			left: event.clientX + 8,
		};
		touchLongPressTimerRef.current = window.setTimeout(() => {
			touchLongPressTimerRef.current = null;
			setAnchorItem({ target, data: node, position });
			setMenuOpen(true);
		}, 500);
	};

	const trackTreeTouchStart = (event: React.TouchEvent<HTMLDivElement>) => {
		lastInputWasTouchRef.current = true;
		touchDragBlockedRef.current = false;
		touchDragAllowedRef.current = (
			event.target instanceof Element
			&& event.target.closest("[data-touch-drag-handle]") !== null
		);
		if (touchDragAllowedRef.current) {
			cancelTouchLongPress();
		}
		if (
			!(event.target instanceof Element)
			|| event.target.closest(".ant-tree-node-content-wrapper") === null
		) {
			touchStartRef.current = null;
			return;
		}
		const touch = event.changedTouches[0];
		if (touch === undefined) return;
		touchStartRef.current = {
			identifier: touch.identifier,
			x: touch.clientX,
			y: touch.clientY,
		};
	};

	const trackTreeTouchMove = (event: React.TouchEvent<HTMLDivElement>) => {
		const start = touchStartRef.current;
		if (start === null) return;
		const touch = Array.from(event.changedTouches).find(
			(item) => item.identifier === start.identifier
		);
		if (
			touch !== undefined
			&& Math.hypot(touch.clientX - start.x, touch.clientY - start.y) >= 8
		) {
			cancelTouchLongPress();
		}
	};

	const finishTreeTouch = () => {
		touchStartRef.current = null;
		touchDragAllowedRef.current = false;
		touchDragBlockedRef.current = false;
	};

	const cancelTreeTouch = () => {
		touchStartRef.current = null;
		touchDragAllowedRef.current = false;
		// Keep the blocked flag through the following pointercancel event so a
		// cancelled native drag does not also cancel the long-press menu.
		window.setTimeout(() => {
			touchDragBlockedRef.current = false;
		}, 0);
	};

	const gateTreeDragStart = (event: React.DragEvent<HTMLDivElement>) => {
		// File icons are images and can start a native drag even when Tree's
		// node dragging is disabled. Keep mouse gestures in selection mode.
		if (multiSelectMode) {
			event.preventDefault();
			event.stopPropagation();
			return;
		}
		if (lastInputWasTouchRef.current && !touchDragAllowedRef.current) {
			touchDragBlockedRef.current = true;
			event.preventDefault();
			event.stopPropagation();
		}
	};

	const finishTouchLongPressPointer = () => {
		if (!touchDragBlockedRef.current) {
			cancelTouchLongPress();
		}
	};

	useEffect(() => cancelTouchLongPress, []);

	useEffect(() => {
		if (resizing) {
			setSuppressResizeScrollbar(true);
			return;
		}
		if (!suppressResizeScrollbar) return;
		const timer = window.setTimeout(() => {
			setSuppressResizeScrollbar(false);
		}, 1000);
		return () => window.clearTimeout(timer);
	}, [resizing, suppressResizeScrollbar]);

	useEffect(() => {
		if (scrollRequest === 0) return;
		const frame = window.requestAnimationFrame(() => {
			const selectedKey = selectedKeys.at(0);
			if (selectedKey !== undefined) {
				treeRef.current?.scrollTo({
					key: selectedKey,
					align: "auto",
				});
			}
		});
		return () => window.cancelAnimationFrame(frame);
	}, [scrollRequest, selectedKeys]);

	useEffect(() => {
		const container = scrollContainerRef.current;
		if (container === null) return;
		const removeNodeTooltips = () => {
			for (const node of container.querySelectorAll<HTMLElement>(
				".ant-tree-node-content-wrapper[title]"
			)) {
				node.removeAttribute("title");
			}
		};
		removeNodeTooltips();
		const observer = new MutationObserver(removeNodeTooltips);
		observer.observe(container, {
			childList: true,
			subtree: true,
			attributes: true,
			attributeFilter: ["title"],
		});
		return () => observer.disconnect();
	}, []);

	const onRightClick: NonNullable<TreeProps<TreeDataType>["onRightClick"]> = (info) => {
		if (multiSelectMode) return;
		const target = info.event.target instanceof Element
			? info.event.target.closest(".ant-tree-node-content-wrapper") ?? info.event.currentTarget
			: info.event.currentTarget;
		setAnchorItem({
			target,
			data: info.node,
			position: {
				top: info.event.clientY,
				left: info.event.clientX + 8,
			},
		});
		setMenuOpen(true);
	};

	const handleClose = (event: TreeMenuEvent, data?: TreeDataType) => {
		props.onMenuClick(event, data);
		setMenuOpen(false);
	};

	const onSelect: NonNullable<TreeProps<TreeDataType>["onSelect"]> = (_keys, info) => {
		if (batchTargetMode !== null) {
			if (info.node.dir) props.onBatchTarget(info.node);
			return;
		}
		if (multiSelectMode) {
			if (!canCheckNode(info.node)) return;
			const key = info.node.key.toString();
			props.onCheck([...treeSelection(treeData, new Set(selectedPaths), new Set([key]), !checkedKeys.includes(key)).targets]);
			return;
		}
		props.onSelect(info.selectedNodes);
	};

	const onCheck: NonNullable<TreeProps<TreeDataType>["onCheck"]> = (_, info) => {
		if (batchTargetMode !== null) {
			if (info.node.dir) props.onBatchTarget(info.node);
			return;
		}
		if (!canCheckNode(info.node)) return;
		props.onCheck([...treeSelection(treeData, new Set(selectedPaths), new Set([info.node.key]), info.checked).targets]);
	};

	const onExpand: NonNullable<TreeProps<TreeDataType>["onExpand"]> = (keys, info) => {
		props.onExpand(
			keys.map(k => k.toString()),
			{ node: info.node, expanded: info.expanded }
		);
	};

	const [dropKey, setDropKey] = useState<string>();
	const hoverTimer = useRef<number | undefined>(undefined);
	const destinations = useMemo(() => {
		const map = new Map<string, TreeDataType>();
		function visit(node: TreeDataType, parent: TreeDataType) {
			if (node.builtin || node.disabled) return;
			map.set(node.key, node.dir ? node : parent);
			node.children?.forEach(child => visit(child, node));
		}
		visibleTreeData.forEach(root => visit(root, root));
		return map;
	}, [visibleTreeData]);
	useEffect(() => {
		const node = dropKey && destinations.get(dropKey);
		if (!node || node.root || expandedKeys.includes(node.key)) return;
		hoverTimer.current = window.setTimeout(() => {
			props.onExpand([...expandedKeys, node.key], { node, expanded: true });
		}, 650);
		return () => window.clearTimeout(hoverTimer.current);
	}, [dropKey, destinations, expandedKeys, props.onExpand]);

	const externalDrag = (event: React.DragEvent<HTMLDivElement>) => {
		if (!event.dataTransfer.types.includes("Files")) return;
		event.preventDefault();
		event.stopPropagation();
		const row = (event.target as Element).closest(".ant-tree-treenode");
		const key = row ? row.querySelector<HTMLElement>("[data-selection-key]")?.dataset.selectionKey : treeData[0]?.key;
		const dir = key ? destinations.get(key) : undefined;
		event.dataTransfer.dropEffect = dir ? "copy" : "none";
		if (event.type === "drop") {
			setDropKey(undefined);
			if (dir) props.onImport(dir.key, event.dataTransfer);
		} else setDropKey(dir?.key);
	};
	const onDrop: NonNullable<TreeProps<TreeDataType>["onDrop"]> = (info) => {
		props.onDrop(info.dragNode, info.node);
	};

	const loadData: NonNullable<TreeProps<TreeDataType>["loadData"]> = (node) => {
		return props.loadData(node);
	};

	const ext = anchorItem ? Info.path.extname(anchorItem.data.key).toLowerCase() : "";
	const isRoot = anchorItem?.data.root ?? false;
	const isBuiltin = anchorItem?.data.builtin ?? false;
	const enableNew = (isRoot || !isBuiltin) || Info.engineDev;
	const enableDelete = (!isRoot && !isBuiltin) || Info.engineDev;
	const enableRename = (!isRoot && !isBuiltin) || Info.engineDev;
	const enableUpload = isRoot || !isBuiltin;
	const enableExport = isRoot || !isBuiltin;
	const enableCopyPath = (!isRoot || isBuiltin) || Info.engineDev;
	const enableUnzip = !isRoot && !isBuiltin;
	const enablePackAtlas = anchorItem?.data.dir === true && ext === ".clips" && (((!isRoot && !isBuiltin) || Info.engineDev));
	const enableBuild = (isRoot || !isBuiltin) || Info.engineDev;
	const enableViewCompiled = (!isRoot && !isBuiltin) || Info.engineDev;
	const enableDeclaration =
		anchorItem?.data.dir !== true &&
		(ext === ".ts" || ext === ".tsx") &&
		((!isRoot && !isBuiltin) || Info.engineDev);
	const enableUpdateDora = ext === ".mod" && (((!isRoot && !isBuiltin) || Info.engineDev));
	const menuOpensAbove = anchorItem !== null
		&& anchorItem.position.top > window.innerHeight / 2;

	return (
		<div
			style={{ position: "relative", width: "100%", height: "100%" }}
			onMouseDownCapture={() => {
				lastInputWasTouchRef.current = false;
			}}
			onTouchStartCapture={trackTreeTouchStart}
			onTouchMoveCapture={trackTreeTouchMove}
			onTouchEndCapture={finishTreeTouch}
			onTouchCancelCapture={cancelTreeTouch}
			onDragStartCapture={gateTreeDragStart}
			onDragEnterCapture={externalDrag}
			onDragOverCapture={externalDrag}
			onDropCapture={externalDrag}
			onDragLeaveCapture={event => {
				if (!(event.relatedTarget instanceof Node && event.currentTarget.contains(event.relatedTarget))) setDropKey(undefined);
			}}
		>
			<MacScrollbar
				ref={scrollContainerRef}
				suppressScrollX
				suppressScrollY
				className={suppressResizeScrollbar ? "dora-resource-tree-scrollbar-resizing" : undefined}
				onScrollCapture={() => {
					if (!resizing) setSuppressResizeScrollbar(false);
				}}
				skin='dark'
				style={{
					color: Color.Primary,
					fontSize: '14px',
					width: '100%',
					height: '100%',
				}}
			>
				<StyledMenu
					id="dora-menu"
					anchorReference="anchorPosition"
					anchorPosition={anchorItem?.position}
					keepMounted
					autoFocus={false}
					open={menuOpen}
					onClose={() => handleClose("Cancel", anchorItem?.data)}
					transformOrigin={{
						vertical: menuOpensAbove ? "bottom" : "top",
						horizontal: "left",
					}}
					slotProps={{
						paper: {
							sx: {
								marginTop: menuOpensAbove ? "-8px" : undefined,
							},
						},
					transition: {
						onExited: () => setAnchorItem(null),
					},
				}}
			>
				{enableNew ?
					<StyledMenuItem onClick={() => handleClose("New", anchorItem?.data)}>
						<ListItemIcon>
							<AiOutlineFileAdd />
						</ListItemIcon>
						<ListItemText primary={t("menu.new")} />
						<div style={{ fontSize: 10, color: Color.TextSecondary }}>Mod+Shift+N</div>
					</StyledMenuItem> : null
				}
				{enableDelete ?
					<StyledMenuItem onClick={() => handleClose("Delete", anchorItem?.data)}>
						<ListItemIcon>
							<AiOutlineDelete />
						</ListItemIcon>
						<ListItemText primary={t("menu.delete")} />
						<div style={{ fontSize: 10, color: Color.TextSecondary }}>Mod+Shift+D</div>
					</StyledMenuItem> : null
				}
				{enableRename ?
					<StyledMenuItem onClick={() => handleClose("Rename", anchorItem?.data)}>
						<ListItemIcon>
							<AiOutlineEdit />
						</ListItemIcon>
						<ListItemText primary={t("menu.rename")} />
					</StyledMenuItem> : null
				}
				{enableUpload ?
					<StyledMenuItem onClick={() => handleClose("Upload", anchorItem?.data)}>
						<ListItemIcon>
							<AiOutlineUpload />
						</ListItemIcon>
						<ListItemText primary={t("menu.upload")} />
					</StyledMenuItem> : null
				}
				{enableExport ?
					<StyledMenuItem onClick={() => handleClose("Export", anchorItem?.data)}>
						<ListItemIcon>
							<BsBoxSeam />
						</ListItemIcon>
						<ListItemText primary={t("menu.export")} />
					</StyledMenuItem> : null
				}
				{enableCopyPath ?
					<StyledMenuItem onClick={() => handleClose("Copy Path", anchorItem?.data)}>
						<ListItemIcon>
							<RxClipboardCopy />
						</ListItemIcon>
						<ListItemText primary={t("menu.copyPath")} />
					</StyledMenuItem> : null
				}
				{enableUnzip && anchorItem && ext === ".zip" ?
					<StyledMenuItem onClick={() => handleClose("Unzip", anchorItem?.data)}>
						<ListItemIcon>
							<AiOutlineFolderOpen />
						</ListItemIcon>
						<ListItemText primary={t("menu.extract")} />
					</StyledMenuItem> : null
				}
				{enablePackAtlas && anchorItem ?
					<StyledMenuItem onClick={() => handleClose("Pack Atlas", anchorItem.data)}>
						<ListItemIcon>
							<BsGrid3X3Gap />
						</ListItemIcon>
						<ListItemText primary={t("menu.packAtlas")} />
					</StyledMenuItem> : null
				}
				{enableBuild && anchorItem &&
					((Info.path.extname(
						Info.path.basename(anchorItem.data.key, ext)
					) === "" &&
						(
							ext === ".yue" ||
							ext === ".tl" ||
							ext === ".ts" ||
							ext === ".tsx" ||
							ext === ".xml" ||
							ext === ".wa" ||
							ext === ".mod"
						)) || anchorItem.data.dir) ?
					<StyledMenuItem onClick={() => handleClose("Build", anchorItem?.data)}>
						<ListItemIcon>
							<GoChecklist />
						</ListItemIcon>
						<ListItemText primary={t("menu.build")} />
					</StyledMenuItem> : null
				}
				{enableDeclaration && anchorItem ?
					<StyledMenuItem onClick={() => handleClose("Declaration", anchorItem.data)}>
						<ListItemIcon>
							<RiListIndefinite />
						</ListItemIcon>
						<ListItemText primary={t("menu.declaration")} />
					</StyledMenuItem> : null
				}
				{enableUpdateDora && anchorItem ?
					<StyledMenuItem onClick={() => handleClose("Update Dora", anchorItem.data)}>
						<ListItemIcon>
							<Refresh />
						</ListItemIcon>
						<ListItemText primary={t("menu.updateDora")} />
					</StyledMenuItem> : null
				}
				{enableViewCompiled && anchorItem &&
					Info.path.extname(
						Info.path.basename(anchorItem.data.key, ext)
					) === "" &&
					(
						ext === ".yue" ||
						ext === ".tl" ||
						ext === ".ts" ||
						ext === ".tsx" ||
						ext === ".xml"
					) ?
					<StyledMenuItem onClick={() => handleClose("View Compiled", anchorItem?.data)}>
						<ListItemIcon>
							<GoFileCode />
						</ListItemIcon>
						<ListItemText primary={t("menu.viewCompiled", { lang: "Lua" })} />
					</StyledMenuItem> : null
				}
				{anchorItem ?
					<StyledMenuItem onClick={() => handleClose("Dora", anchorItem?.data)}>
						<ListItemIcon>
							<AiOutlineComment />
						</ListItemIcon>
						<ListItemText primary="Dora!" />
					</StyledMenuItem> : null
				}
			</StyledMenu>
				<GlobalStyles styles={{
					".dora-resource-tree-selecting, .dora-resource-tree-selecting *": {
						userSelect: "none",
						cursor: "default",
					},
					// The virtual list otherwise shrinks to its content and places
					// the horizontal scrollbar directly below the last visible row.
					".dora-resource-tree .ant-tree-list-holder": {
						height: "var(--dora-resource-tree-viewport-height)",
					},
					".dora-resource-tree.ant-tree-show-line .ant-tree-indent-unit::before": {
						insetInlineEnd: "6px !important",
					},
					".dora-resource-tree.ant-tree-show-line .ant-tree-switcher-leaf-line::before": {
						insetInlineStart: "11px !important",
					},
					".dora-resource-tree .ant-tree-node-content-wrapper": {
						borderRadius: "5px !important",
						transition: "background-color 120ms ease, box-shadow 120ms ease",
					},
					".dora-resource-tree .ant-tree-node-content-wrapper.ant-tree-node-selected": {
						boxShadow: `inset 2px 0 0 ${Color.Theme}`,
					},
					".dora-resource-tree-touch-drag-handle": {
						display: "none",
					},
					"@media (pointer: coarse)": {
						".dora-resource-tree-title": {
							display: "inline-flex",
							alignItems: "center",
							minWidth: 0,
							maxWidth: "100%",
						},
						".dora-resource-tree-title-text": {
							overflow: "hidden",
							textOverflow: "ellipsis",
							whiteSpace: "nowrap",
						},
						".dora-resource-tree-touch-drag-handle": {
							display: "inline-flex",
							alignItems: "center",
							justifyContent: "center",
							flex: "0 0 28px",
							width: 28,
							height: 26,
							marginInlineStart: 2,
							color: Color.TextSecondary,
							touchAction: "none",
							cursor: "grab",
						},
					},
				}} />
			<ConfigProvider
				theme={{
					algorithm: antdTheme.darkAlgorithm,
					token: {
						colorPrimary: Color.Theme,
						colorBgContainer: "transparent",
						colorText: Color.Primary,
						paddingXS: 4,
					},
					components: {
							Tree: {
								titleHeight: 26,
								indentSize: 18,
								nodeHoverBg: Color.SurfaceHover,
								nodeHoverColor: Color.TextPrimary,
								nodeSelectedBg: Color.ThemeMuted,
								nodeSelectedColor: Color.TextPrimary,
							},
					},
				}}
			>
				<Tree<TreeDataType>
					ref={treeRef}
					className="dora-resource-tree"
					onRightClick={onRightClick}
					showIcon
					showLine
					virtual
					height={treeViewportHeight}
					scrollWidth={treeScrollWidth}
					motion={false}
					checkable={multiSelectMode}
					checkStrictly
					checkedKeys={checkedKeys}
					icon={fileIcon}
					switcherIcon={switcherIcon}
					switcherLoadingIcon={<CaretDownFilled style={{ fontSize: 10 }} />}
					draggable={multiSelectMode ? false : { icon: false }}
					onDrop={onDrop}
					expandedKeys={expandedKeys}
					treeData={visibleTreeData}
					onSelect={onSelect}
					onCheck={onCheck}
					onExpand={onExpand}
					loadData={loadData}
					loadedKeys={loadedKeys}
					onLoad={() => { }}
					selectedKeys={menuOpen && anchorItem !== null
						? [anchorItem.data.key]
						: selectedKeys}
					titleRender={(node) => (
						<span
							className="dora-resource-tree-title"
							data-selection-key={node.key}
							style={dropKey === node.key ? { background: Color.ThemeMuted, outline: '1px solid ' + Color.Theme } : undefined}
							onPointerDown={(event) => startTouchLongPress(event, node)}
							onPointerUp={cancelTouchLongPress}
							onPointerCancel={finishTouchLongPressPointer}
						>
							<span className="dora-resource-tree-title-text">{node.title}</span>
							{!multiSelectMode ? (
								<span
									className="dora-resource-tree-touch-drag-handle"
									data-touch-drag-handle="true"
									aria-label={t("tree.dragHandle")}
								>
									<DragIndicatorIcon sx={{ fontSize: 18 }} />
								</span>
							) : null}
						</span>
					)}
					dropIndicatorRender={() => <div />}
					styles={{
						item: {
							whiteSpace: "nowrap",
						},
						itemIcon: {
							display: "inline-flex",
							alignItems: "center",
							justifyContent: "center",
							width: 14,
							flexShrink: 0,
							marginInlineEnd: 4,
							verticalAlign: "top",
						},
						itemTitle: {
							whiteSpace: "nowrap",
						},
					}}
					style={{
						background: "transparent",
						padding: 10,
						"--dora-resource-tree-viewport-height": `${treeViewportHeight}px`,
					} as React.CSSProperties}
				/>
			</ConfigProvider>
			</MacScrollbar>
			<Stack
				direction="row"
				alignItems="center"
				spacing={0.25}
				sx={{
					position: "absolute",
					right: 20,
					bottom: 18,
					zIndex: 2,
					padding: batchTargetMode !== null ? 0.5 : 0,
					borderRadius: 1.5,
					color: Color.Primary,
					backgroundColor: "rgba(35, 35, 35, 0.72)",
					border: `1px solid ${multiSelectMode ? Color.Theme + "88" : Color.Line}`,
					backdropFilter: "blur(4px)",
					opacity: multiSelectMode ? 1 : 0.58,
					transition: "opacity 0.2s",
					"&:hover": {
						opacity: 1,
					},
				}}
			>
				{batchTargetMode !== null ?
					<>
						<span style={{ padding: "0 6px", fontSize: 12, whiteSpace: "nowrap" }}>
							{t(batchTargetMode === "copy" ? "tree.selectCopyTarget" : "tree.selectMoveTarget")}
						</span>
						<Tooltip title={t("action.cancel")}>
							<IconButton
								size="small"
								color="inherit"
								aria-label={t("action.cancel")}
								onClick={props.onCancelBatchTarget}
							>
								<CloseIcon fontSize="small" />
							</IconButton>
						</Tooltip>
					</>
					:
					<>
						{multiSelectMode && checkedKeys.length > 0 ?
							<>
								<Tooltip title={t("tree.copySelected", { count: checkedKeys.length })}>
									<IconButton
										size="small"
											color="inherit"
											aria-label={t("tree.copySelected", { count: checkedKeys.length })}
											onClick={() => props.onBatchAction("copy")}
											sx={{ width: 30, height: 30 }}
										>
											<ContentCopyIcon sx={{ fontSize: 18 }} />
									</IconButton>
								</Tooltip>
								<Tooltip title={t("tree.moveSelected", { count: checkedKeys.length })}>
									<IconButton
										size="small"
											color="inherit"
											aria-label={t("tree.moveSelected", { count: checkedKeys.length })}
											onClick={() => props.onBatchAction("move")}
											sx={{ width: 30, height: 30 }}
										>
										<DriveFileMoveIcon fontSize="small" />
									</IconButton>
								</Tooltip>
								<Tooltip title={t("tree.deleteSelected", { count: checkedKeys.length })}>
									<IconButton
										size="small"
											color="inherit"
											aria-label={t("tree.deleteSelected", { count: checkedKeys.length })}
											onClick={() => props.onBatchAction("delete")}
											sx={{ width: 30, height: 30 }}
										>
										<DeleteOutlineIcon fontSize="small" />
									</IconButton>
								</Tooltip>
							</> : null
						}
						<Tooltip title={t(multiSelectMode ? "tree.exitMultiSelect" : "tree.enterMultiSelect")}>
								<IconButton
									size="small"
									color={multiSelectMode ? "primary" : "inherit"}
									aria-label={t(multiSelectMode ? "tree.exitMultiSelect" : "tree.enterMultiSelect")}
									onClick={props.onToggleMultiSelect}
									sx={{
										width: 30,
										height: 30,
									}}
								>
								<Badge
									color="primary"
									badgeContent={multiSelectMode ? checkedKeys.length : 0}
									max={99}
								>
									{multiSelectMode ?
										<CheckBoxIcon fontSize="small" /> :
										<CheckBoxOutlineBlankIcon fontSize="small" />
									}
								</Badge>
							</IconButton>
						</Tooltip>
					</>
				}
			</Stack>
		</div>
	);
}, (prev, next) => {
	if (prev.selectedKeys.length !== next.selectedKeys.length) {
		return false;
	}
	const prevSelectedKeys = [...prev.selectedKeys].sort();
	const nextSelectedKeys = [...next.selectedKeys].sort();
	for (let i = 0; i < prevSelectedKeys.length; i++) {
		if (prevSelectedKeys[i] !== nextSelectedKeys[i]) {
			return false;
		}
	}
	if (prev.checkedKeys.length !== next.checkedKeys.length) {
		return false;
	}
	const prevCheckedKeys = [...prev.checkedKeys].sort();
	const nextCheckedKeys = [...next.checkedKeys].sort();
	for (let i = 0; i < prevCheckedKeys.length; i++) {
		if (prevCheckedKeys[i] !== nextCheckedKeys[i]) {
			return false;
		}
	}
	if (prev.expandedKeys.length !== next.expandedKeys.length) {
		return false;
	}
	const prevExpandedKeys = [...prev.expandedKeys].sort();
	const nextExpandedKeys = [...next.expandedKeys].sort();
	for (let i = 0; i < prevExpandedKeys.length; i++) {
		if (prevExpandedKeys[i] !== nextExpandedKeys[i]) {
			return false;
		}
	}
	return prev.treeData === next.treeData &&
		prev.scrollRequest === next.scrollRequest &&
		prev.resizing === next.resizing &&
		prev.multiSelectMode === next.multiSelectMode &&
		prev.batchTargetMode === next.batchTargetMode &&
		prev.onSelect === next.onSelect &&
		prev.onCheck === next.onCheck &&
		prev.onToggleMultiSelect === next.onToggleMultiSelect &&
		prev.onBatchAction === next.onBatchAction &&
		prev.onBatchTarget === next.onBatchTarget &&
		prev.onCancelBatchTarget === next.onCancelBatchTarget &&
		prev.onMenuClick === next.onMenuClick &&
		prev.onExpand === next.onExpand &&
		prev.loadData === next.loadData &&
		prev.onImport === next.onImport && prev.onDrop === next.onDrop;
});
