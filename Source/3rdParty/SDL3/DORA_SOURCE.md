SDL3 Source
===========

This vendored SDL3 source was imported from a local SDL3 checkout.

- Source path: `~/Project/SDL3`
- Upstream repository: `https://github.com/libsdl-org/SDL.git`
- Commit: `cac867d3352bfccf55b714d82ef501fc39309ab1`
- Commit subject: `tray: Add missing include required for SDL_Rect and SDL_FPoint`
- Commit date: `2026-12-10T01:51:37+01:00`
- SDL version: `3.5.0`

The Dora tree keeps the SDL3 source subset required by the engine build. Some
upstream files and directories are intentionally omitted, and text files may
use normalized line endings. The Dora-specific build description is
`xmake.lua`; engine build configuration lives under `Projects/xmake/sdl3/`.

Dora modifications
------------------

- `src/video/uikit/SDL_uikitviewcontroller.m` forwards UIKit marked text and
  selection ranges to SDL in Unicode code points. It keeps password and
  one-time-code preedit private and preserves scalar boundaries when editing
  non-BMP text. The hidden text field follows the input caret to anchor
  hardware-keyboard candidates. The Android Java and native SDL sources
  remain upstream.
