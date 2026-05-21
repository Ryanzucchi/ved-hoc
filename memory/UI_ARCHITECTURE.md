# UI Architecture Standards

## Component-Based Modularization
To ensure maintainability and scalability, the UI is split into specialized components.

### Directory Structure
- `Panel.qml`: Main orchestrator and entry point.
- `ui/`: Root folder for UI components.
    - `ui/GeneralTab.qml`: Noctalia global settings.
    - `ui/LayoutTab.qml`: Hyprland Gaps and Borders.
    - `ui/EffectsTab.qml`: Blur, Rounding, and Shadows.
    - `ui/TransparencyTab.qml`: Parent for transparency features.
    - `ui/transparency/`: Sub-components for transparency.
        - `ui/transparency/Applications.qml`: Filtering logic.
        - `ui/transparency/Levels.qml`: Opacity sliders.
        - `ui/transparency/Presets.qml`: Quick settings.
        - `ui/transparency/Textures.qml`: Noise/Vibrancy effects.

### Communication Pattern
- The main `Panel.qml` exposes a `saveAndApply()` function.
- Sub-components call `root.saveAndApply()` via property alias or parent reference.
- Settings are shared via the global `pluginApi.pluginSettings`.
