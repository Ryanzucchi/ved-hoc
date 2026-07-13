# VisualFX Feature Registry (Reorganized)

## Runtime Architecture
- `Panel.qml` saves plugin settings immediately, then debounces bridge execution so rapid slider moves do not spawn repeated syncs.
- `bridge.py` is Lua-first: it writes `~/.config/hypr/conf/visualfx.lua` and registers `require("conf.visualfx")` in `hyprland.lua` without replacing the user's main config.
- `bridge.py` still writes `~/.config/hypr/conf/visualfx.conf` as compatibility output for legacy `.conf` setups.
- Runtime `hyprctl keyword` calls are still used after reload so visual changes apply immediately.
- `AdvancedTab.qml` owns dynamic animations, layout tuning, custom windowrules, dependency installation, and session reload actions.

## 1. Interface (InterfaceTab.qml)
- **Arredondamento Global**: `noctaliaRadius`. Affects Noctalia shell.
- **Escala da UI**: `uiScale`. Global shell scaling.

## 2. Janelas (WindowsTab.qml)
### Sub-Tab: Layout
- **Gaps (Windows)**: `hyprGaps`.
- **Border Size**: `hyprBorder`.
### Sub-Tab: Forma
- **Window Rounding**: `hyprRounding`.
- **Rounding Power**: `hyprRoundingPower`.
### Sub-Tab: Sombra
- **Shadow Enabled**: `hyprShadowEnabled`.
- **Shadow Range**: `hyprShadowRange`.
- **Shadow Render Power**: `hyprShadowRenderPower`.
- **Shadow Color**: `hyprShadowColor`.
- **Shadow Alpha**: `hyprShadowAlpha`.
### Sub-Tab: Foco
- **Dim Inactive Windows**: `hyprDimInactive`.
- **Dim Strength**: `hyprDimStrength`.
- **Dim Special**: `hyprDimSpecial`.

## 2.5. Avancado (AdvancedTab.qml)
### Sub-Tab: Animacoes
- **Animations Enabled**: `hyprAnimationsEnabled`.
- **Animation Preset**: `hyprAnimationPreset` with Balanced, Snappy, Smooth, Minimal, and Expressive profiles.
- **Animation Speed**: `hyprAnimationSpeed`.
- **Window Pop-in**: `hyprAnimationPopin`.
- **Workspace Animation**: `hyprWorkspaceAnimation`.
### Sub-Tab: Layout
- **Layout Mode**: `hyprLayoutMode` selects Dwindle or Master.
- **Dwindle Preserve Split**: `hyprDwindlePreserveSplit`.
- **Dwindle Smart Split**: `hyprDwindleSmartSplit`.
- **Dwindle Smart Resizing**: `hyprDwindleSmartResizing`.
- **Dwindle Pseudotile**: `hyprDwindlePseudotile`.
- **Master New Status**: `hyprMasterNewStatus`.
- **Master New On Top**: `hyprMasterNewOnTop`.
- **Master Factor**: `hyprMasterMfact`.
### Sub-Tab: Rules
- **Custom Window Rules**: `customWindowRules`, semicolon-separated Hyprland windowrule entries.
### Sub-Tab: Deps
- **Dependency Packages**: `dependencyPackages`; installed with `yay -S --needed` in a user terminal after confirmation.

## 3. Efeitos (EffectsTab.qml)
### Sub-Tab: Blur
- **Enable Blur**: `hyprBlurEnabled`.
- **Blur Size**: `hyprBlurSize`.
- **Blur Passes**: `hyprBlurPasses`.
### Sub-Tab: Textura
- **Grain / Noise**: `hyprBlurNoise`.
- **Vibrancy**: `hyprBlurVibrancy`.
- **Contrast**: `hyprBlurContrast`.
- **Texture Selector**: `activeTexture`. Selects Grain, Frosted, Reeded, Mosaic, Grid, Dots, Honeycomb, Prism, Ice, Rain, Brushed, Etched, Bubbles, Cracked, Waves, Sand, Vintage, Marble, Scanlines, Carbon, or None.
- **Advanced Shader Backend**: `shaderBackend`. Uses Hypr-DarkWindow for per-window shader mode when the plugin is loaded; never falls back to global shader unless explicitly enabled.
- **Texture Strength**: `texIntensity`. Controls the visible strength of the selected physical pattern.
- **Texture Relief**: `texRelief`. Controls refractive displacement/bump strength.
- **Texture Frequency**: `texFrequency`. Contextual control for directional/repeating patterns.
- **Texture Size**: `texSize`. Contextual control for cell/dot/bubble/crack scale.
- **Texture Direction**: `texDirection`. Contextual control for directional patterns.
- **Texture Speed**: `texSpeed`. Controls the speed of animations for dynamic shaders (Rain, Waves, etc.).
- **Texture Sharpness**: `texContrast`. Controls the sharpness and edge definition of procedural patterns.
- **Fine Grain**: `texFineGrain`. Contextual surface noise control.
- **Stained Glass Color**: `shaderColor`.
- **Stained Glass Mix**: `shaderColorMix`.
- **Stained Glass Glow**: `shaderColorGlow`.

## 4. Opacidade (OpacityTab.qml)
### Sub-Tab: Filtros (Permissor)
- **Terminal Filter**: `filterTerminal`.
- **Browser Filter**: `filterBrowser`.
- **Global Filter**: `filterGlobal`.
### Sub-Tab: Ajustes
- **Active Window**: `hyprActiveOpacity`.
- **Inactive Window**: `hyprInactiveOpacity`.
- **Fullscreen Window**: `hyprFullscreenOpacity`.
### Sub-Tab: Rápido
- **Presets**: Glass, Ghost, Solid.

## 5. Terminal (TerminalTab.qml)
- **Terminal Background**: `termColorBackground`. Changes the internal background of the terminal (Kitty).
- **Terminal Foreground**: `termColorForeground`. Changes the internal text color of the terminal.
- **Presets**: Matrix Classic, Deep Blue.
