# Changelog

## 1.0.0 — 2026-05-07

Initial release.

- KDE Plasma 6 wallpaper plugin scaffolding (`metadata.json`, KPackage
  layout under `package/`).
- KConfig schema (`contents/config/main.xml`) with entries for
  `FlakeCount`, `FallSpeed`, `WindSpeed`, `MaxFps`, `SnowColor`,
  `BackgroundMode`, `BackgroundColor`, `BackgroundImage`.
- `contents/ui/main.qml`: Canvas-based snowfall renderer driven by
  Qt 6 `FrameAnimation`. GPU-backed `FramebufferObject` render target,
  per-flake parallax (size → fall speed), sinusoidal drift, global
  wind, vertical respawn at viewport top, horizontal wrap.
- Battery optimisations: animation gated on `Window.visibility`,
  configurable FPS cap with frame-budget accumulation, in-place flake
  pool resizing on count change.
- `contents/ui/config.qml`: Kirigami form with sliders, spin boxes
  (with double-precision proxy bridges), color buttons, and a file
  picker for the background image.
- `Makefile` covering `help`, `build`, `test`, `install`, `uninstall`,
  `reinstall`, `reload`, `run`, `package`, `clean`, `push`.
- Documentation: `README.md`.
