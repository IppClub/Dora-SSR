import {createTheme} from '@mui/material/styles';

const dark={
  Background:'#1d1d1d',
  BackgroundDark:'#161616',
  Primary:'#ccc',
  Secondary:'#ccca',
  TextPrimary:'#eee',
  TextSecondary:'#eee8',
  DisabledText:'#9a9a9a',
  DisabledBackground:'#292929',
  Theme:'#fac03d',
} as const;

/** CSS tokens let Studio theme the shared composer while the Web IDE keeps its defaults. */
export const AgentColor = {
  Background: 'var(--studio-surface, #1d1d1d)',
  BackgroundDark: 'var(--studio-panel, #161616)',
  TextPrimary: 'var(--studio-text, #eee)',
  TextSecondary: 'var(--studio-text-muted, #eee8)',
  DisabledText: 'var(--studio-text-muted, #9a9a9a)',
  DisabledBackground: 'var(--studio-disabled-bg, #292929)',
  DisabledBorder: 'var(--studio-disabled-border, #414141)',
  Theme: 'var(--studio-accent, #fac03d)',
  Fill: 'var(--studio-accent-fill, #fac03d)',
  FillHover: 'var(--studio-accent-hover, #ffd15f)',
  OnFill: 'var(--studio-on-accent, #161616)',
  Warning: 'var(--studio-warning, #ff9800)',
  Line: agentInk(12.55),
  SurfaceHover: agentInk(3.92),
  ThemeMuted: agentAccent(12.16),
} as const;

export function agentInk(percent: number) {
  return `rgb(var(--studio-ink-rgb, 255 255 255) / ${percent}%)`;
}

export function agentAccent(percent: number) {
  return `rgb(var(--studio-accent-rgb, 250 192 61) / ${percent}%)`;
}

/** The same MUI theme context that surrounded the original Web IDE composer. */
export const agentTheme=createTheme({
  palette:{
    background:{default:dark.Background,paper:dark.BackgroundDark},
    primary:{main:dark.Primary},
    secondary:{main:dark.Secondary},
    text:{primary:dark.TextPrimary,secondary:dark.TextSecondary},
    action:{
      hover:dark.Theme+'66',
      focus:dark.Theme+'44',
      active:dark.Theme+'22',
      disabled:dark.DisabledText,
      disabledBackground:dark.DisabledBackground,
      disabledOpacity:1,
    },
  },
  components:{
    MuiButtonBase:{defaultProps:{disableRipple:true}},
    MuiButton:{styleOverrides:{root:{
      borderRadius:6,
      textTransform:'none',
      '&.Mui-disabled':{
        color:AgentColor.DisabledText,
        borderColor:AgentColor.DisabledBorder,
        backgroundColor:AgentColor.DisabledBackground,
      },
    }}},
    MuiIconButton:{styleOverrides:{root:{
      '&.Mui-disabled':{
        color:AgentColor.DisabledText,
        borderColor:AgentColor.DisabledBorder,
        backgroundColor:AgentColor.DisabledBackground,
      },
    }}},
  },
});
