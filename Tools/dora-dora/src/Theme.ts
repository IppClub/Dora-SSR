import { createTheme } from '@mui/material/styles';

export const appBarHeight = 40;

// eslint-disable-next-line @typescript-eslint/no-namespace
export namespace Color {
	export const Background = '#1d1d1d';
	export const BackgroundDark = '#161616';
	export const SurfaceRaised = '#242424';
	export const SurfaceHover = '#ffffff0a';

	export const Primary = '#ccc';
	export const Secondary = '#ccca';

	export const TextPrimary = '#eee';
	export const TextSecondary = '#eee8';
	export const DisabledText = '#9a9a9a';
	export const DisabledBackground = '#292929';
	export const DisabledBorder = '#414141';

	export const Theme = '#fac03d';
	export const ThemeMuted = '#fac03d1f';

	export const Line = '#ffffff20';
	export const LineStrong = '#ffffff38';

	export const Error = '#f44336';
	export const Warning = '#ff9800';
	export const Info = '#abb85d';
}; // namespace Color

export const theme = createTheme({
	palette: {
		background: {
			default: Color.Background,
			paper: Color.BackgroundDark,
		},
		primary: {
			main: Color.Primary,
		},
		secondary: {
			main: Color.Secondary,
		},
		text: {
			primary: Color.TextPrimary,
			secondary: Color.TextSecondary,
		},
		action: {
			hover: Color.Theme + '66',
			focus: Color.Theme + '44',
			active: Color.Theme + '22',
			disabled: Color.DisabledText,
			disabledBackground: Color.DisabledBackground,
			disabledOpacity: 1,
		},
		error: {
			main: Color.Error,
		},
	},
	components: {
		MuiDialog: {
			styleOverrides: {
				paper: {
					backgroundColor: Color.BackgroundDark,
					backgroundImage: 'none',
					border: `1px solid ${Color.Line}`,
					borderRadius: 10,
					boxShadow: '0 20px 60px rgba(0, 0, 0, 0.46)',
				},
			},
		},
		MuiDialogTitle: {
			styleOverrides: {
				root: {
					backgroundColor: 'inherit',
				},
			},
		},
		MuiDialogContent: {
			styleOverrides: {
				root: {
					backgroundColor: 'inherit',
				},
			},
		},
		MuiDialogActions: {
			styleOverrides: {
				root: {
					backgroundColor: 'inherit',
				},
			},
		},
		MuiButtonBase: {
			defaultProps: {
				disableRipple: true,
			},
		},
		MuiButton: {
			styleOverrides: {
				root: {
					borderRadius: 6,
					textTransform: 'none',
					'&.Mui-disabled': {
						color: Color.DisabledText,
						borderColor: Color.DisabledBorder,
						backgroundColor: Color.DisabledBackground,
					},
				},
			},
		},
		MuiOutlinedInput: {
			styleOverrides: {
				root: {
					backgroundColor: Color.BackgroundDark,
					borderRadius: 8,
					color: Color.TextPrimary,
					transition: 'background-color 140ms ease',
					'& .MuiOutlinedInput-notchedOutline': {
						borderColor: Color.Line,
						borderWidth: 1,
						transition: 'border-color 140ms ease',
					},
					'&:hover .MuiOutlinedInput-notchedOutline': {
						borderColor: Color.LineStrong,
					},
					'&.Mui-focused .MuiOutlinedInput-notchedOutline': {
						borderColor: Color.TextPrimary,
						borderWidth: 1,
					},
					'&.Mui-error .MuiOutlinedInput-notchedOutline': {
						borderColor: Color.Error,
					},
					'&.Mui-disabled': {
						backgroundColor: Color.DisabledBackground,
						color: Color.DisabledText,
					},
					'&.Mui-disabled .MuiOutlinedInput-notchedOutline': {
						borderColor: Color.DisabledBorder,
					},
					'& .MuiInputBase-input.Mui-disabled': {
						WebkitTextFillColor: Color.DisabledText,
					},
					// Safari can mispaint a hidden legend inside flex layouts (MUI #46891).
					'@supports (-webkit-appearance: none)': {
						'& .MuiOutlinedInput-notchedOutline legend': {visibility: 'visible'},
					},
				},
				input: {
					'&::placeholder': {
						color: Color.TextSecondary,
						opacity: 0.72,
					},
				},
			},
		},
		MuiInputLabel: {
			styleOverrides: {
				root: {
					color: Color.TextSecondary,
					'&.Mui-focused': {
						color: Color.TextPrimary,
					},
					'&.Mui-error': {
						color: Color.Error,
					},
					'&.Mui-disabled': {
						color: Color.DisabledText,
					},
				},
			},
		},
		MuiTextField: {
			defaultProps: {variant: 'outlined'},
		},
		MuiIconButton: {
			styleOverrides: {
				root: {
					'&.Mui-disabled': {
						color: Color.DisabledText,
						borderColor: Color.DisabledBorder,
						backgroundColor: Color.DisabledBackground,
					},
				},
			},
		},
		MuiCheckbox: {
			styleOverrides: {
				root: {
					color: Color.TextSecondary,
					'&:hover': {
						backgroundColor: Color.ThemeMuted,
					},
					'&.Mui-checked, &.MuiCheckbox-indeterminate': {
						color: Color.Theme,
					},
					'&.Mui-disabled': {
						color: Color.DisabledText,
					},
				},
			},
		},
		MuiRadio: {
			styleOverrides: {
				root: {
					color: Color.TextSecondary,
					'&:hover': {
						backgroundColor: Color.ThemeMuted,
					},
					'&.Mui-checked': {
						color: Color.Theme,
					},
					'&.Mui-disabled': {
						color: Color.DisabledText,
					},
				},
			},
		},
		MuiSwitch: {
			styleOverrides: {
				root: {
					width: 36,
					height: 20,
					padding: 0,
				},
				switchBase: {
					padding: 2,
					color: Color.TextPrimary,
					'&.Mui-checked': {
						transform: 'translateX(16px)',
						color: Color.BackgroundDark,
						'& + .MuiSwitch-track': {
							backgroundColor: Color.Theme,
							opacity: 1,
						},
					},
					'&.Mui-disabled': {
						opacity: 0.45,
						'& + .MuiSwitch-track': {opacity: 0.45},
					},
					'&.Mui-focusVisible .MuiSwitch-thumb': {
						outline: `1px solid ${Color.TextPrimary}`,
						outlineOffset: -2,
					},
				},
				thumb: {
					width: 16,
					height: 16,
					boxShadow: 'none',
				},
				track: {
					borderRadius: 10,
					backgroundColor: '#3a3a3a',
					opacity: 1,
				},
			},
		},
		MuiSelect: {
			defaultProps: {variant: 'outlined'},
			styleOverrides: {
				icon: {
					color: Color.TextSecondary,
					'&.Mui-disabled': {color: Color.DisabledText},
				},
			},
		},
		MuiMenu: {
			styleOverrides: {
				paper: {
					backgroundColor: Color.Background,
					backgroundImage: 'none',
					border: `1px solid ${Color.Line}`,
					borderRadius: 6,
					boxShadow: '0 8px 24px rgba(0, 0, 0, 0.4)',
				},
			},
		},
		MuiMenuItem: {
			styleOverrides: {
				root: {
					'&:hover': {backgroundColor: Color.SurfaceHover},
					'&.Mui-selected': {
						backgroundColor: Color.ThemeMuted,
						color: Color.Theme,
						'&:hover': {backgroundColor: 'rgba(250, 192, 61, 0.2)'},
					},
				},
			},
		},
		MuiFormControlLabel: {
			styleOverrides: {
				label: {
					'&.Mui-disabled': {
						color: Color.DisabledText,
					},
				},
			},
		},
	}
});
