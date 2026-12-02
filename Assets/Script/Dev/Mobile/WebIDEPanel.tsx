import { App, Director, HttpServer, Label, Node, TextAlign } from "Dora";
import { React, reference, toNode } from "DoraX";
import { MobileButton } from "Dev/Mobile/Controls";
import { attachGamepad } from "Dev/Mobile/Gamepad";
import { goTheme } from "Dev/Mobile/Theme";
import { GoIcon, SceneSurface } from "Dev/Mobile/Visual";

interface WebIDEState {
	url?: string;
	pin: string;
	expiresIn: number;
	pending?: { sessionId: string; confirmCode: string; approved: boolean; expiresAt: number; ttl?: number };
}

export function startMobileWebIDE(options: {
	getState(this: void): WebIDEState;
	approve(this: void, sessionId: string): boolean;
}) {
	const host = Node();
	host.tag = "mobile-web-ide-panel";
	host.order = 22000;
	host.renderGroup = true;
	host.addTo(Director.systemUI);
	let countdown = reference<Label.Type>();
	let progress = reference<Node.Type>();
	let revision = "";
	let copied = false;
	const close = () => host.removeFromParent(true);
	const refresh = (force = false) => {
		const state = options.getState();
		const pending = state.pending;
		const zh = string.match(App.locale, "^zh")[0] !== undefined;
		const next = `${state.url ?? ""}|${pending?.sessionId ?? state.pin}|${pending?.approved ?? false}`;
		if (force || revision !== next) {
			revision = next;
			countdown = reference<Label.Type>();
			progress = reference<Node.Type>();
			host.removeAllChildren();
			host.scaleX = App.devicePixelRatio;
			host.scaleY = App.devicePixelRatio;
			const safe = App.safeArea;
			const width = math.min(420, safe.width - 16);
			const height = math.min(state.url ? (pending?.approved ? 170 : 294) : 112, safe.height - 12);
			const compact = height < 260;
			const inset = compact ? 14 : 20;
			const innerWidth = width - 2 * inset;
			const { width: viewWidth, height: viewHeight } = App.visualSize;
			const addressHeight = compact ? 32 : 40;
			const addressY = height - (compact ? 77 : 109);
			const codeHeight = compact ? 55 : 82;
			const codeY = addressY - (compact ? 8 : 12) - codeHeight;
			const copyWidth = compact ? 64 : 76;
			const codeLabel = pending ? (zh ? "会话码" : "Session code") : (zh ? "一次性 PIN" : "One-time PIN");
			const description = pending
				? (zh ? "核对浏览器中的会话码，一致后再批准。" : "Approve only if the code matches the browser.")
				: (zh ? "在另一台设备打开上方地址，输入此 PIN。" : "Open this address on another device and enter this PIN.");
			const scene = toNode(<node>
				<node x={-viewWidth / 2} y={-viewHeight / 2} width={viewWidth} height={viewHeight}
					anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true} onTapped={close}>
					<SceneSurface width={viewWidth} height={viewHeight} radius={0} fillColor={goTheme.scrim} />
				</node>
				<node x={safe.left + (safe.width - width) / 2 - viewWidth / 2}
					y={safe.bottom + (safe.height - height) / 2 - viewHeight / 2} width={width} height={height}
					anchorX={0} anchorY={0} touchEnabled={true} swallowTouches={true}>
					<SceneSurface width={width} height={height} radius={16} fillColor={goTheme.background}
						borderWidth={goTheme.borderWidth} borderColor={goTheme.border} shadow={true} />
					<SceneSurface x={inset} y={height - 42} width={30} height={30} radius={8} fillColor={goTheme.selected} />
					<GoIcon name="code" x={inset + 7} y={height - 35} size={16} color={goTheme.brand} />
					<label x={inset + 41} y={height - 27} anchorX={0} fontName={goTheme.headingFont} fontSize={18} text="Web IDE" color3={goTheme.text} />
					<MobileButton tag="mobile-web-ide-close" x={width - inset - 34} y={height - 44}
						width={34} height={34} text="" icon="close" onTapped={close} />
					{state.url ? <node>
						{compact ? undefined : <label x={inset} y={addressY + addressHeight + 12} anchorX={0}
							fontName={goTheme.font} fontSize={11} text={zh ? "局域网地址" : "LAN address"} color3={goTheme.muted} />}
						<SceneSurface x={inset} y={addressY} width={innerWidth} height={addressHeight} radius={goTheme.radius}
							fillColor={goTheme.panel} borderWidth={goTheme.borderWidth} borderColor={goTheme.border} />
						<label tag="mobile-web-ide-url" x={inset + 11} y={addressY + addressHeight / 2} anchorX={0}
							textWidth={innerWidth - (pending ? 22 : copyWidth + 20)} alignment={TextAlign.Left}
							fontName={goTheme.monoFont} fontSize={13} text={state.url} color3={goTheme.text} />
						{!pending ? <MobileButton tag="mobile-web-ide-copy" x={width - inset - copyWidth - 4} y={addressY + 4}
							width={copyWidth} height={addressHeight - 8} fontSize={11}
							text={copied ? (zh ? "已复制" : "Copied") : (zh ? "复制地址" : "Copy address")}
							onTapped={() => { if (state.url) { App.setClipboardText(state.url); copied = true; refresh(true); } }} /> : undefined}
						<SceneSurface x={inset} y={codeY} width={innerWidth} height={codeHeight} radius={goTheme.radius}
							fillColor={pending?.approved ? goTheme.panelRaised : goTheme.selected}
							borderWidth={goTheme.borderWidth} borderColor={goTheme.border} />
						{pending?.approved ? <node>
							<GoIcon name="check" x={inset + 13} y={codeY + codeHeight / 2 - 8} size={16} color={goTheme.info} />
							<label x={inset + 39} y={codeY + codeHeight / 2} anchorX={0} textWidth={innerWidth - 52}
								alignment={TextAlign.Left} fontName={goTheme.font} fontSize={13}
								text={zh ? "已批准，请返回浏览器继续。" : "Approved. Continue in the browser."} color3={goTheme.text} />
						</node> : <node>
							<label x={inset + 12} y={codeY + codeHeight - (compact ? 12 : 17)} anchorX={0}
								fontName={goTheme.font} fontSize={11} text={codeLabel} color3={goTheme.text} />
							<label tag={pending ? "mobile-web-ide-session-code" : "mobile-web-ide-pin"}
								x={inset + 12} y={codeY + (compact ? 20 : 31)} anchorX={0}
								fontName={goTheme.monoFont} fontSize={compact ? 24 : 32}
								text={pending?.confirmCode ?? state.pin} color3={goTheme.brand} />
							<label ref={countdown} x={width - inset - 12} y={codeY + (compact ? 20 : 31)} anchorX={1}
								fontName={goTheme.monoFont} fontSize={12} color3={goTheme.muted} />
							<SceneSurface x={inset + 12} y={codeY + 7} width={innerWidth - 24} height={2} radius={1} fillColor={goTheme.border} />
							<node ref={progress} x={inset + 12} y={codeY + 7} anchorX={0} anchorY={0}>
								<SceneSurface width={innerWidth - 24} height={2} radius={1} fillColor={goTheme.brand} />
							</node>
							<label x={inset} y={codeY - (compact ? 7 : 12)} anchorX={0} anchorY={1} textWidth={innerWidth}
								alignment={TextAlign.Left} fontName={goTheme.font} fontSize={12} text={description} color3={goTheme.muted} />
							<MobileButton tag={pending ? "mobile-web-ide-approve" : "mobile-web-ide-open"} x={inset} y={compact ? 10 : 15}
								width={innerWidth} height={compact ? 32 : 40} primary={pending !== undefined}
								text={pending ? (zh ? "批准连接" : "Approve connection") : (zh ? "在本机打开" : "Open on this device")}
								onTapped={() => {
									if (pending) { options.approve(pending.sessionId); refresh(true); }
									else App.openURL("http://localhost:8866");
								}} />
						</node>}
					</node> : <label tag="mobile-web-ide-url" x={inset} y={height - 62} anchorX={0} anchorY={1}
						textWidth={innerWidth} alignment={TextAlign.Left} fontName={goTheme.font} fontSize={13}
						text={zh ? "Web IDE 暂不可用" : "Web IDE is unavailable"} color3={goTheme.muted} />}
				</node>
			</node>);
			if (scene) host.addChild(scene);
		}
		if (countdown.current) {
			const remaining = pending ? math.max(0, pending.expiresAt - os.time()) : state.expiresIn;
			const seconds = string.format("%d", math.floor(remaining));
			const text = zh ? `剩余 ${seconds} 秒` : `${seconds}s left`;
			if (countdown.current.text !== text) countdown.current.text = text;
			if (progress.current) progress.current.scaleX = math.min(1, remaining / (pending ? (pending.ttl ?? 60) : 30));
		}
	};
	attachGamepad(host, { initialTag: "mobile-web-ide-close", onBack: close });
	host.onAppEvent(event => { if (event === "BackButton") close(); });
	host.onAppChange(setting => { if (setting === "Size" || setting === "Locale") refresh(true); });
	host.schedule(() => {
		if (HttpServer.wsConnectionCount > 0) { close(); return true; }
		refresh();
		return false;
	});
	refresh(true);
	return host;
}
