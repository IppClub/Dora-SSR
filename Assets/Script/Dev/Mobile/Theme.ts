import { mobileFontScale } from "Dev/Mobile/Accessibility";

const font = "sarasa-mono-sc-regular";

/** Mirrors the Web IDE palette in Tools/dora-dora/src/Theme.ts. ARGB surfaces and RGB text use the same palette. */
export const goTheme = {
	borderWidth: 1, // Full stroke width in logical pixels.
	background: 0xff1d1d1d,
	backgroundTop: 0xff1d1d1d,
	panel: 0xff161616,
	panelRaised: 0xff242424,
	text: 0xffeeeeee,
	muted: 0xffa0a0a0,
	brand: 0xfffac03d,
	border: 0xff414141,
	danger: 0xfff44336,
	button: 0xff292929,
	buttonBorder: 0xff414141,
	buttonText: 0xffcccccc,
	onAccent: 0xff161616,
	info: 0xffabb85d,
	selected: 0xff383023,
	scrim: 0x99000000,
	radius: 10,
	font,
	headingFont: font,
	fontScale: mobileFontScale,
	monoFont: font,
};
