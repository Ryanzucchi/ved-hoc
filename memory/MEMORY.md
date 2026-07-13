# VisualFX Memory Index

- [UI Architecture](UI_ARCHITECTURE.md): Guidelines for modularizing the plugin interface using tabs and sub-tabs.
- [Feature Registry](FEATURES.md): Full list of implemented sliders, toggles, and their system effects.

## Core Mandates
1. **No-Regression Rule**: NEVER remove a feature or slider during refactoring unless explicitly asked by the user. Always perform a feature audit against `FEATURES.md` after code changes.
2. **Modular Integrity**: Every feature must reside in its designated modular component under `ui/`.
3. **Lua Isolation Rule**: VisualFX must never edit the user's base Hyprland Lua files (`general.lua`, `decoration.lua`, etc.). All generated Hyprland state belongs in `~/.config/hypr/conf/visualfx.lua`.
4. **Locale Safety**: Any shader/math bridge must force `LC_NUMERIC=C` or otherwise normalize decimal separators to `.` before generating GLSL/Lua.

## Current Architecture Manifest
- Goal: deep instant visual customization for Noctalia and Hyprland with zero chance of corrupting the user's base system configuration.
- UI: modular QML organized by main tabs (`Interface`, `Janelas`, `Efeitos`, `Opacidade`) and contextual sub-tabs. Avoid infinite scrolling and do not remove registered sliders.
- Shader library: physical GLSL templates live under `shaders/Texture/`; UI texture IDs must resolve to a real shader template.
- Engine: `Panel.qml` calls `bridge.py`, which compiles user settings into `shaders/active_texture.frag`, applies the active shader through `hyprctl`, and writes isolated Lua to `~/.config/hypr/conf/visualfx.lua`.
- Legacy path: `bridge.sh` is deprecated and must not edit `~/.config/hypr/conf/*.lua` directly.

## Known Bugs & Fixes
- **Wayland QML MouseArea Grab Lockup**: Avoid using `preventStealing: true` inside draggable `MouseArea` elements (especially sliders) in QML surfaces rendered by Quickshell/Wayland. If the backend compositor (e.g. Hyprland) reloads or triggers a layout evaluation while the mouse is pressed or immediately after, the Wayland pointer grab can drop but Qt may fail to un-press the `MouseArea`. This permanently freezes the surface, trapping future mouse clicks. Always ensure `onCanceled` is defined to clean up state if necessary, and strictly avoid `preventStealing: true` unless you explicitly want to risk losing Wayland pointer grabs during rapid configuration syncs.
