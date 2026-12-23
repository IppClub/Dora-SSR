# YueScript in Dora

Dora vendors `src/yuescript/*` and `LICENSE` from
[YueScript](https://github.com/ippclub/YueScript).

## Upstream snapshot

- Synced on: 2026-12-23
- Upstream main: `3c6933b9905e8b03e62482a65e9fb73745036a4e`
- Latest compiler commit: `3c6933b9905e8b03e62482a65e9fb73745036a4e`
- Compiler version: `0.34.5`

The vendored source files and license match this upstream snapshot byte for
byte. Dora builds the compiler with its bundled Lua and UTF-8 implementation.

## Changes from the previous Dora snapshot

- Updated the compiler version from 0.34.4 to 0.34.5.
- Compile quoted and interpolated keys after a table spread as indexed
  assignments.

Upstream CLI formatter/minifier changes are outside this embedded compiler
directory; Dora does not vendor the YueScript CLI.
