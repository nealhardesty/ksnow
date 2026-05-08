# Snowfall — KDE Plasma 6 Wallpaper Plugin

A lightweight, battery-conscious animated wallpaper for KDE Plasma 6 that
renders falling snow over a configurable background.

## Features

- Pure QML + JavaScript — no compiled code, no native dependencies.
- Vsync-aligned animation via Qt 6 `FrameAnimation` (no over-rendering).
- Pauses immediately when the desktop is hidden, minimised, or behind a
  fullscreen window — zero CPU/GPU when you're not looking.
- GPU-backed `Canvas` rendering (`FramebufferObject` target) — one draw
  call per frame regardless of flake count.
- User-configurable max FPS — drop to 30 fps for laptops on battery.
- Per-flake parallax: bigger flakes fall faster, with sinusoidal drift
  plus a global wind term.
- Configurable solid-color *or* image background.

## Configuration

Right-click the desktop → **Configure Desktop and Wallpaper** → choose
**Snowfall** as the Wallpaper Type. The page exposes:

| Setting          | Range / type      | Default              |
|------------------|-------------------|----------------------|
| Flake count      | 10 – 500          | 150                  |
| Fall speed       | 0.1 – 5.0         | 1.0                  |
| Wind drift       | -3.0 – 3.0        | 0.3                  |
| Max FPS          | 15 – 120          | 60                   |
| Snow color       | color picker      | white                |
| Background mode  | Solid / Image     | Solid                |
| Background color | color picker      | dark blue (`#141C2C`)|
| Background image | file picker       | (none)               |

## Install

Requirements: KDE Plasma 6 / Qt 6.

```sh
make install      # copy into ~/.local/share/plasma/wallpapers/
make reload       # install + restart plasmashell so the plugin re-registers
```

After install, select Snowfall from the Wallpaper Type dropdown in the
desktop settings dialog.

## Development

```sh
make help         # list all targets
make test         # validate metadata.json, main.xml, run qmllint
make reinstall    # clean copy
make package      # bundle a distributable .plasmoid zip in dist/
make uninstall    # remove from ~/.local
make clean        # remove dist/
```

The Makefile is the single entry point for all common tasks (per project
convention in `AGENTS.md`).

## Package Layout

```
package/
├── metadata.json                 # Plugin definition (KPackageStructure: Plasma/Wallpaper)
└── contents/
    ├── ui/
    │   ├── main.qml              # Wallpaper entry point (Canvas + FrameAnimation)
    │   └── config.qml            # KCM page bound to KConfig entries
    └── config/
        └── main.xml              # KConfig schema (FlakeCount, FallSpeed, …)
```

`make install` copies `package/` to
`~/.local/share/plasma/wallpapers/com.github.nealhardesty.snow/`.

## Battery Notes

The plugin is built around the principle that the cheapest frame is the
one that doesn't run:

1. `FrameAnimation.running` is gated on `Window.visibility`, so a fully
   covered desktop generates no frames.
2. Vsync alignment means we never render faster than the display.
3. The FPS cap accumulates frame budget; when the cap is below the
   refresh rate, most ticks return early without touching the canvas.
4. The flake pool is allocated once and resized in place — config
   changes don't churn the JS heap.
5. Canvas uses an FBO so the painted result is composited as a texture
   instead of being re-uploaded each frame.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

MIT
