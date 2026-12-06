# Caelum

Terminal layout and rendering engine for **Astrelis**, written in Zig.

Caelum handles ANSI-aware visible width calculation, logo padding, and side-by-side rendering of a logo alongside structured system info lines.

## Features

- `visibleWidth` / `maxLogoWidth`: Calculates terminal column width while ignoring ANSI SGR escape sequences and UTF-8 continuation bytes.
- `Info`: Fixed-buffer info line builder (`add`, `addFmt`, `addLabeled`, `addLabeledFmt`).
- `writeLogoWithInfo`: Buffered output of logo + padded info lines via `stardust.astout`.

## Usage

```zig
const caelum = @import("caelum");

var info = caelum.Info{};
info.addLabeled("Kernel", " ->", "6.6.30");
caelum.writeLogoWithInfo(logo, info.slice());
```
