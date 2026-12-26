<div align="center">

# InfiCalc

### The Infinity Scientific Calculator

[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Liquid Glass](https://img.shields.io/badge/Liquid%20Glass-1.33.0-6C5CE7?style=for-the-badge)](https://pub.dev/packages/liquid_glass_widgets)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-00B894?style=for-the-badge)](#platform-support)
[![Version](https://img.shields.io/badge/Version-1.1.3%2B6-0984E3?style=for-the-badge)](pubspec.yaml)
[![License](https://img.shields.io/badge/License-Proprietary-FF6B6B?style=for-the-badge)](#license)

</div>

---

## Overview

**InfiCalc** is a cross-platform scientific calculator built with Flutter. It combines:

- standard and scientific calculation
- natural-language voice input
- a multi-category unit converter
- Mathematics, Physics and Chemistry formula references
- adaptive, accessible Liquid Glass UI inspired by iOS 26 / iOS 27
- a centralized design and performance configuration layer for phones,
  tablets, desktop and web

The application is architected around a small provider layer, reusable common
widgets and a single Liquid Glass design-system configuration. Calculator
state, math accuracy and existing features are preserved across visual and
rendering changes.

---

## Table of Contents

1. [Latest Implementation](#latest-implementation)
2. [Features](#features)
3. [Bottom Navigation & Scientific Calculator](#bottom-navigation--scientific-calculator)
4. [Liquid Glass Design System](#liquid-glass-design-system)
5. [Adaptive Rendering & Performance](#adaptive-rendering--performance)
6. [Unit Converter](#unit-converter)
7. [Settings & Persistence](#settings--persistence)
8. [Architecture](#architecture)
9. [Project Structure](#project-structure)
10. [Technology Stack](#technology-stack)
11. [Getting Started](#getting-started)
12. [Testing & Verification](#testing--verification)
13. [Platform Support & Fallbacks](#platform-support--fallbacks)
14. [Dependencies](#dependencies)
15. [Known Limitations & Notes](#known-limitations--notes)
16. [Roadmap](#roadmap)
17. [License](#license)

---

## Latest Implementation

### Liquid Glass migration completed

- Integrated **`liquid_glass_widgets: 1.33.0`** (pinned) using only the public
  library entry point. This includes the 1.33.0 package-wide animation, timer,
  listener, shader, clip-layer, baked-shadow and GPU-texture lifecycle leak
  fixes plus scroll-edge-blur-before-quality shedding in `GlassAdaptiveScope`.
- Added **`cupertino_ui: ^1.1.8`** to bridge `CupertinoTheme`/Cupertino
  brightness and primary colors for glass widgets on Flutter 3.50+.
- Added a performance-first control/render policy:
  - automatic mode keeps adaptive quality negotiation for hero surfaces
  - buttons, inputs, menus, dialogs, sheets and the tab bar run on the
    lightest `minimal` glass tier by default; keypad keys are opaque solid
    fills, and the display and tab bar keep glass
  - premium lens warp, high-quality masking and dynamic pointer lighting are
    opt-in through the explicit Premium preference on capable hardware
  - controls inside solid cards now inherit `GlassSurfaceStyle.solid`
    correctly instead of forcing overlapping glass layers
- Replaced legacy Material/Android-style visuals with centralized Liquid Glass
  components:
  - `GlassScaffold` / `GlassAppBar`
  - `GlassTabBar.bottom` + `GlassTabBarExtraButton.menu`
  - `GlassButton.custom` / `GlassIconButton`
  - `GlassTextField`
  - `GlassSegmentedControl` / `GlassSegmentedControl.scrollable`
  - `GlassToggle.button`
  - `GlassSwitch`
  - `GlassPullDownButton` + `GlassMenu`
  - `GlassPalettePicker`
  - `GlassDialog`
  - `GlassModalSheet` + `GlassMorphTrigger`
  - `GlassToast`
  - `GlassContainer.card`
- Kept the existing shared component API (`lib/widgets/common/`) so screens
  could be migrated without duplicating widget implementations.
- Preserved calculator history, math behavior, converter logic, science
  formulas, provider state, themes and accessibility support.

### New navigation structure

- Direct bottom tabs: **Calc** and **Units**
- Floating **Science** popover button on the right side of the tab bar
- Science popover destinations:
  - **Scientific Calc**
  - **Mathematics**
  - **Physics**
  - **Chemistry**
- Scientific calculator is a dedicated page opened from the Science popover;
  the regular Calc tab stays on the standard keypad.
- Removed the old app-bar scientific toggle button.
- Fixed duplicate selected/unselected tab rendering by restoring the masked
  dual-layer clipping path (`MaskingQuality.high`) while keeping lifted lens
  magnification disabled. At rest the clips use cheap anti-aliased clipping
  without `saveLayer`; during motion they prevent unselected icons from
  ghosting behind the selected icon. Indicator quality remains capped to the
  standard single-pass shader.
- Tuned the floating tab bar for smooth Android GLES interaction:
  - compact floating bar: `54` height, `21` horizontal padding, `4` vertical
    padding, `22` icon size, `10.5` label size, lifted `20` px above the
    bottom edge so labels stay clear of the gesture zone
  - minimal-tier glass for the moving indicator in automatic mode (capped by
    the adaptive tier at runtime)
  - `groupBackdrop: true` for the hoisted backdrop read
  - no lifted lens warp, no jelly bounce, no directional glow layer
  - spring-driven pill movement with subtle `scaleOnly` press feedback
  - transparent `Material` wrapper avoids missing-`Material` fallbacks
- Reserved the floating bar's footprint with `extendBody: false` on the root
  `GlassScaffold`, so calculator keypads, converter controls and every page's
  content stop above the bar instead of sliding underneath it.
- Painted one shared `AppBackground` at the root behind both the scaffold/body
  and the floating bar (`GlassScaffold` uses a transparent background), so the
  same gradient and ambient glows continue uninterrupted beside the nav pill
  and below the bar to the bottom edge.
- Fixed the debug yellow underline issue and tab selection highlights by
  giving the floating bar proper text styles and identical selected/unselected
  glyph metrics.
- Reduced adjacent rendering cost so tab/page transitions have GPU headroom:
  - calculator keypad buttons use the performance-capped control quality with
    reduced stretch/press scale
  - shared buttons, icon buttons, chips, inputs, segmented controls, dropdown
    menus, dialogs, toasts and modal sheets use the capped control shader tier
  - full premium multi-pass shader/optics remain an explicit opt-in

---

## Features

### Calculator

- Standard calculator keypad
- Scientific calculator keypad with:
  - trigonometric and inverse trigonometric functions
  - logarithms, roots, powers, factorial, absolute value
  - constants
  - category selector: **TRIG**, **ALGEBRA**, **CONST**, **STATS**
- Full expression entry and evaluation via `math_expressions`
- Configurable decimal precision
- Degree / Radian angle mode
- Calculation history
- Smart delete for function names
- Copy expression/result by long press
- Tactile glass press feedback and haptics
- Result transition driven by centralized spring physics
- Voice input with natural-language operator mapping (`plus`, `times`,
  `divided by`, etc.)

### Science formulas

- **Mathematics:** formulas with descriptions, real-world uses, history and
  variable metadata, grouped into Geometry, Algebra, Vectors & Matrices and
  Combinatorics
- **Physics:** grouped into Mechanics, Matter & Fluids and Electricity
- **Chemistry:** grouped into Gases, Solutions and Energy & Acidity
- Each screen has a **Topic** pull-down (subcategory) and a **Formula**
  pull-down. Formula rows show the equation in a small monospace line.
- New formulas are added by setting `category` and `subcategory` on a
  `Formula` in `lib/data/formulas.dart`; the pickers update automatically.
- Formula information card with reusable segmented tabs

### Unit Converter

- 10 conversion categories:
  - Length
  - Mass
  - Speed
  - Time
  - Volume
  - Temperature
  - Area
  - Data
  - Pressure
  - Energy
- Native full-width category pull-down menu
- Native FROM / TO unit pull-down menus with icons and selected checkmarks
- Scroll-safe display section on compact screens
- Medium-height glass keypad anchored at the bottom
- Swap units action
- Decimal precision shared with the calculator

### Appearance & UX

- Three palettes:
  - **Iconic** — blue / teal
  - **Slate** — steel / purple
  - **Nebula** — violet / pink
- Light, Dark and Auto interface modes
- Shared `CosmicTypography` styles using Google Fonts Lite
- Ambient static background with light/dark calibrated gradient and glows
- Glass surfaces reserved for chrome, controls and overlays; scrolling cards
  use shader-free solid surfaces
- Reduction of motion-aware animation handling
- Battery-saver solid fallback mode

### System integration

- Persistent settings via `SharedPreferencesWithCache`
- Android in-app update checks via `in_app_update`
- Version metadata via `package_info_plus`
- Markdown privacy policy via `markdown`
- System edge-to-edge configuration and portrait orientation lock

---

## Bottom Navigation & Scientific Calculator

The bottom shell uses a single `GlassScaffold` with a hoisted backdrop group
and one lightweight `GlassTabBar.bottom`:

```
┌──────────────────────────────────────────────────────────┐
│                                                          │
│   Calc             Units             [Science orb]       │
│   ────             ─────             opens popover       │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

The **Science** orb is a `GlassTabBarExtraButton.menu` that opens a native
glass menu containing:

| Destination | Page index | Description |
|---|---:|---|
| Calc | 0 | Standard calculator keypad |
| Scientific Calc | 1 | Dedicated scientific keypad |
| Mathematics | 2 | Mathematics formulas |
| Physics | 3 | Physics formulas |
| Chemistry | 4 | Chemistry formulas |
| Units | 5 | Unit converter |

Behavior:

- Selecting a science item highlights the Science orb, shows its filled icon
  and displays a checkmark in the popover menu.
- Direct tabs show selection through the glass indicator pill.
- Science provider category state is reset only when entering Mathematics,
  Physics or Chemistry.
- Page transitions use the shared `GlassDesignConfig.motion.tabSwitch`
  duration and are skipped under reduce motion.
- Navigation uses haptic selection feedback when enabled.
- Battery saver / reduce-transparency mode uses a zero-shader transparent
  fallback bar with an anchored Material menu.

---

## Liquid Glass Design System

All glass behavior is centralized under `lib/core/glass/` and
`lib/core/performance/`. No screen contains one-off glass theme definitions.

### Design configuration — `GlassDesignConfig`

`lib/core/glass/glass_design_config.dart` controls:

- visual style: `GlassStyle.ios27`, `ios26` or `classic`
- light and dark material properties
  - thickness
  - blur
  - frost / frost opacity
  - refractive index
  - chromatic aberration
  - saturation
  - light intensity
  - ambient / Fresnel strength
  - rim shade / rim light / body shade
- interaction physics
  - stretch
  - press scale
  - resistance
  - anchor stretch
- motion timings
  - fast / normal / slow
  - tab switching
- ambient background glow opacity
- floating tab bar geometry and typography

The default design is `GlassDesignConfig.ios27`, calibrated to the package's
iOS 27 light/dark material values with single-pass dark frost behavior from
`1.33.0`.

### Runtime scope — `GlassRuntimeScope`

`GlassRuntimeScope` sits above the app navigator inside `MaterialApp.builder`
and publishes:

- quality preference
- resolved quality
- solid-fallback state
- reduced-motion state
- active design configuration
- active performance configuration

Access from any widget:

```dart
final runtime = context.glassRuntime;
final design = runtime.design;
final performance = runtime.performance;
```

### Quality preference — `GlassQualityPreference`

Stored under the `glassQualityPreference` preference key and edited from
Settings → Liquid Glass Rendering → Rendering Quality.

| Preference | Behavior |
|---|---|
| `automatic` | Default; package benchmarks device and adapts quality at runtime |
| `premium` | Level 1: full refraction, frost and highlights where supported |
| `standard` | Level 2: single-pass lightweight shader |
| `minimal` | Level 3: shader-free frosted `BackdropFilter` |
| `batterySaver` | Level 4: opaque solid surfaces, zero glass shaders |

### Shared component mapping

| App component | Liquid Glass implementation |
|---|---|
| `AppScaffold` | `GlassScaffold` + `GlassAppBar` |
| `AppBackground` | Static cached ambient gradient/glow backdrop |
| `AppSurface` | `GlassContainer.card` solid; `GlassContainer` for focal glass |
| `AppCard` | Solid inset-grouped glass card |
| `AppButton` | `GlassButton.custom` |
| `AppIconButton` | `GlassIconButton` |
| `AppTextField` | `GlassTextField` |
| `AppChip` | `GlassToggle.button` |
| `AppBadge` | Solid token-tinted pill |
| `AppSwitch` | `GlassSwitch` + solid fallback |
| `AppSegmentedControl` | `GlassSegmentedControl` / scrollable variant |
| `AppTabBar` | `GlassSegmentedControl` synced to `TabController` |
| `AppBottomNavigationBar` | `GlassTabBar.bottom` + popover extra button |
| `AppDropdown` | `GlassPullDownButton` + `GlassMenu` |
| `AppDialog` / `UpdateDialog` | `GlassDialog` + solid fallback |
| `HistorySheet` / Settings sheet | `GlassModalSheet` + `GlassMorphTrigger` |
| `AppSnackBar` | `GlassToast` + Material `SnackBar` fallback |
| Settings palette | `GlassPalettePicker` |

### Motion & physics

- Screens use one glass layer hierarchy rather than refractive glass inside
  refractive glass.
- `GlassSprings` centralizes custom spring constants:
  - `press`
  - `release`
  - `display`
  - `settle`
- Calculator result text uses `SpringSimulation` with `GlassSprings.display`.
- Tab switches and segmented indicators use native package spring/jelly
  physics where enabled.
- `GlassLightingScope` feeds pointer-angle light motion into
  `GlassMotionScope` only while the user is interacting; there are no sensors
  or idle timers.
- Reduced motion disables stretch, scale, jelly, lighting and nonessential
  transitions.
- `AppBackground` is intentionally static to avoid full-screen repaint loops
  behind glass surfaces.

---

## Adaptive Rendering & Performance

### Performance configuration — `GlassPerformanceConfig`

`lib/core/glass/glass_performance_config.dart` derives the rendering policy
from the device profile and the user's quality preference. It controls:

- quality ceiling (`premium`, `standard` or `minimal`)
- minimum/maximum quality and initial tier
- adaptive warm-up thresholds
- refresh-rate-aware frame budget
- runtime step-up / step-down permission
- frost-step behavior
- minimum legibility opacity for minimal tier
- premium lens warp gate
- high-quality masking gate
- dynamic lighting gate
- shader availability gate
- `controlQuality` cap for buttons, chips, inputs, menus, overlays, dialogs and
  keypad keys
- `tabBarIndicatorQuality` and `tabBarBackgroundQuality` for the floating bar
- solid-surface inheritance for controls inside cards, dialogs and sheets

### Device capability detection

`lib/core/performance/device_capability.dart` combines:

- runtime shader support via `ImageFilter.isShaderFilterSupported`
- web / desktop platform limits
- CPU core count
- display refresh rate
- Android native signals via the `inficalc/device_profile` method channel:
  - `isLowRamDevice`
  - `memoryClassMb`
  - `totalMemMb`
  - `availableProcessors`
  - `isPowerSaveMode`
  - `glEsVersion`

No device-name or GPU-model allowlists are used. Native probing is optional
and falls back cleanly to the Flutter-only probe if unavailable.

### Adaptive tiers

| Tier | Selection signals | Typical policy |
|---|---|---|
| `high` | 8+ cores, sufficient memory, shader support | Automatic warm-up can reach premium |
| `balanced` | 4 cores or moderate memory | Capped to standard by default |
| `constrained` | Web, Skia/no shader filter, low RAM, low memory class, power saver | Standard/minimal ceiling |

Additional rules:

- System **power saver** caps rendering to minimal with no premium lens
  effects or dynamic lighting.
- **Battery saver** preference forces Level 4 solid surfaces and zero glass
  shaders.
- **Reduce transparency** forces solid surfaces and dialogs.
- **Reduce motion** disables jelly, press scale, dynamic lighting and
  background animation.
- **Automatic mode (default):** adaptive quality and frame-time hysteresis stay
  active for hero glass, while controls and chrome use the `minimal` tier.
  The standard shader is used only when the user selects **Standard**.
  Dynamic lighting, lifted lens warp and high-quality masking for controls are
  off unless the user explicitly selects **Premium** on capable hardware. The
  floating tab bar always uses masked clipping so selected/unselected icons
  never ghost over each other.
- **Explicit Premium:** on capable hardware (`high` tier, shader support and no
  power saver) opts into premium control/overlay quality, lifted lens optics,
  high-quality masking and pointer-driven dynamic lighting.
- Constrained devices never fail: fixed premium/standard requests are safely
  capped to the hardware ceiling.
- The adaptive runtime always caps configured control/tab-bar quality by the
  current effective tier, including automatic step-downs under thermal or
  raster pressure.

### Runtime adaptive quality

`LiquidGlassWidgets.wrap(adaptiveQuality: true, ...)` installs the package's
`GlassAdaptiveScope` with `GlassPerformanceConfig.toPackageConfig()`:

- Phase 1 static renderer/shader probe
- Phase 2 warm-up benchmark on capable devices
- Phase 3 runtime hysteresis with thermal/performance recovery
- optional refresh-rate-aware budgets
- diagnostics recorded by `GlassDiagnostics`

Settings displays the active tier and detected performance profile.

### Other performance choices

- Single `AppBackground` and `GlassScaffold` shell for the tab pages via
  `AppScaffoldBackgroundScope`.
- `GlassTabBar.bottom` uses `groupBackdrop: true` to share the scaffold's
  hoisted backdrop read.
- The moving tab indicator uses `tabBarIndicatorQuality` (minimal in automatic
  mode), capped by the active adaptive tier at runtime.
- Tab bar uses the masked dual-layer path (`MaskingQuality.high`) so the
  selected icon/label cannot ghost over the unselected copy; lens magnification,
  jelly physics and glow are disabled, and the moving indicator/static track
  stay on the minimal tier in automatic mode. At rest no `saveLayer` clip is
  used.
- Quality caps compare `GlassQuality.rank` (premium > standard > minimal),
  never the enum index. The package declares `standard` before `premium`, so
  index comparisons incorrectly raised controls to premium on capable devices.
- The Science extra-button menu is scoped to the control quality hint, keeping
  popover rendering lightweight where supported.
- Shared `AppButton`, `AppIconButton`, `CalculatorButton`, `AppChip`,
  `AppTextField`, `AppSwitch`, `AppSegmentedControl`, `AppTabBar`,
  `AppDropdown`, `AppDialog`, `AppSnackBar` and `GlassModalSheet` use the
  runtime's capped control quality and/or value from the adaptive tier.
- Solid cards, solid lists and solid fallback paths avoid all glass shaders.
  Shared controls pass `surfaceStyle: null` outside battery fallback so they
  correctly inherit solid surfaces inside cards instead of layering refractive
  glass on refractive/flat cards.
- Keypad buttons use a lower stretch factor (`0.22`) and explicit modest press
  scale (`1.04`) to reduce per-press deformation cost.
- `GlassLightingScope` mounts no pointer listener or stream updates in
  automatic/minimal/battery policies; dynamic lighting only runs when
  explicitly opted into Premium with motion allowed.
- No continuous background animation ticker; background is a static,
  repaint-bounded gradient.
- No idle sensor sampling and no unnecessary timers.
- Debug-only `RenderingMonitor` and package `GlassPerformanceMonitor` support
  are disabled in release builds.
- `GlassAdaptiveScope` 1.33.0 prefers shedding high-cost scroll-edge blur
  before dropping glass quality. The app shell keeps `edgeFade: false`, so no
  scroll-edge blur passes are active on the main tab shell.

---

## Unit Converter

The converter was redesigned from Android-style dropdowns and horizontal
chips to native iOS-style controls.

### Controls

- **Category selector:** full-width `AppDropdown` → `GlassPullDownButton` +
  `GlassMenu`
  - displays current category with icon
  - lists all 10 categories with icons and checkmarks
  - avoids horizontal chip scrolling and overflow issues
- **FROM / TO unit selectors:** same native pull-down control with per-unit
  icons and checkmarks
- **Display cards:** solid inset cards using `AppSurface(variant: card)`
- **Swap action:** `AppIconButton` tonal glass button
- **Keypad:** medium-height glass buttons
- **Compact-screen safety:** display section is `SingleChildScrollView` inside
  an `Expanded` area; keypad stays anchored at the bottom, preventing vertical
  overflow errors

### Categories and units

| Category | Units |
|---|---|
| Length | Meters, Kilometers, Miles, Feet, Inches |
| Mass | Kilograms, Grams, Pounds, Ounces |
| Speed | M/s, KM/h, MPH, Knots |
| Time | Seconds, Minutes, Hours, Days, Weeks |
| Volume | Liters, Milliliters, Gallons, Quarts, Cups |
| Temperature | Celsius, Fahrenheit, Kelvin |
| Area | Square Meters, Square Feet, Acres, Hectares |
| Data | Bits, Bytes, KB, MB, GB, TB |
| Pressure | Pascal, Bar, PSI, ATM |
| Energy | Joules, Calories, kWh |

---

## Settings & Persistence

Settings are stored with `SharedPreferencesWithCache` allow-listed keys.

| Setting | Type | Key |
|---|---|---|
| Palette | `PalettePreset` | `palette` |
| Interface Mode | `InterfaceMode` | `interfaceMode` |
| Display Scale | `double` | `displayScale` |
| Decimal Precision | `int` (2–10) | `decimalPrecision` |
| Angle Mode | `bool` | `isDegreeMode` |
| Number Notation | `NumberNotation` | `numberNotation` |
| Haptic Feedback | `bool` | `hapticFeedback` |
| Haptic Intensity | `HapticIntensity` | `hapticIntensity` |
| Click Sounds | `bool` | `clickSounds` |
| Auto-Save History | `bool` | `autoSaveHistory` |
| Glass Quality | `GlassQualityPreference` | `glassQualityPreference` |

Settings screen sections include:

- **Appearance:** Color Palette, Interface Mode
- **Calculator Engine:** Decimal Precision, Trigonometric Base
- **Tactile Engine:** Haptic Feedback
- **Liquid Glass Rendering:** Rendering Quality, Active Tier, Performance Profile
- **Application:** Privacy Policy, Version

Preferences load before the first frame in `main()` to avoid startup theme
flashes.

---

## Architecture

```mermaid
graph TB
    subgraph App["App Shell"]
        MAIN[main.dart]
        APP[InfiCalcApp]
        SCOPE[GlassRuntimeScope]
        LIGHT[GlassLightingScope]
    end

    subgraph Screens["Screens"]
        ENTRY[MainEntryScreen]
        CALC[CalculatorHome]
        SCICALC[CalculatorHome scientific]
        MATH[MathematicsScreen]
        PHYS[PhysicsScreen]
        CHEM[ChemistryScreen]
        UNITS[UnitConverterScreen]
        HIST[HistoryScreen]
        SETTINGS[SettingsScreen]
        SPLASH[SplashScreen]
        PRIVACY[PrivacyPolicyScreen]
        ABOUT[AboutScreen]
    end

    subgraph Providers["State"]
        CALCP[CalculatorProvider]
        CONVP[ConverterProvider]
        SCIP[ScienceProvider]
        THEMEP[ThemeProvider]
        GQM[GlassQualityManager]
        DIAG[GlassDiagnostics]
    end

    subgraph Core["Core"]
        GLASS[core/glass]
        PERF[core/performance]
        ANIM[core/animations]
        THEME[core/theme.dart]
        TOKENS[core/design]
        DATA[data/formulas.dart]
    end

    subgraph Widgets["Shared Widgets"]
        COMMON[widgets/common]
        DISPLAY[DisplaySection]
        KEYPAD[KeypadSection]
        BUTTON[CalculatorButton]
        FORMULA[FormulaInfoCard]
    end

    subgraph Services["Services"]
        HAPTICS[AppHaptics]
        UPDATES[UpdateService]
        SPEECH[speech_to_text]
    end

    MAIN --> APP
    APP --> SCOPE --> LIGHT --> ENTRY
    ENTRY --> CALC
    ENTRY --> SCICALC
    ENTRY --> MATH
    ENTRY --> PHYS
    ENTRY --> CHEM
    ENTRY --> UNITS
    SCREENS --> Providers
    Providers --> Core
    Screens --> Widgets
    Widgets --> Core
    Widgets --> GLASS
    CALC --> SPEECH
    CALC --> HAPTICS
    ENTRY --> UPDATES
    THEME --> TOKENS
```

### Data flow

```mermaid
sequenceDiagram
    actor User
    participant UI as Calculator UI
    participant Calc as CalculatorProvider
    participant Theme as ThemeProvider
    participant History as History State

    User->>UI: Tap keypad / voice input
    UI->>Haptics: Feedback (optional)
    UI->>Calc: append / setExpression / calculate
    Calc->>Calc: math_expressions evaluation
    Calc->>Theme: Read decimal precision
    Theme-->>Calc: precision
    Calc->>History: Save formatted result
    Calc-->>UI: notifyListeners
    UI-->>User: Spring-animated result
```

```mermaid
sequenceDiagram
    actor User
    participant Nav as AppBottomNavigationBar
    participant Entry as MainEntryScreen
    participant Glass as GlassRuntime/Performance
    participant Page as Target Page

    User->>Nav: Tap Calc / Units / Science menu item
    Nav->>Entry: onSelected(pageIndex)
    Entry->>Glass: Read reduce-motion and motion timing
    Glass-->>Entry: animation policy
    Entry->>Page: jumpToPage or animateToPage
    Page-->>User: Render glass/solid screen
```

---

## Project Structure

```text
lib/
├── main.dart                         # Bootstrap, providers, design/perf scopes
├── core/
│   ├── theme.dart                    # CosmicTheme, typography and palette presets
│   ├── animations/
│   │   ├── motion_controller.dart    # Spring-driven controller helper
│   │   ├── spring_config.dart        # Shared motion configuration
│   │   └── transition_config.dart    # Re-exports motion helpers
│   ├── design/
│   │   └── app_design_tokens.dart    # Spacing, radii and motion tokens
│   ├── glass/
│   │   ├── glass_config.dart             # Quality preferences and config mapping
│   │   ├── glass_design_config.dart      # Visual/material/lighting/motion config
│   │   ├── glass_diagnostics.dart        # Adaptive quality transition log
│   │   ├── glass_motion.dart             # Pointer-driven lighting scope
│   │   ├── glass_performance_config.dart # Device-performance policy
│   │   ├── glass_physics.dart            # Spring constants
│   │   ├── glass_quality_manager.dart    # Persisted quality preference
│   │   ├── glass_runtime.dart            # Runtime scope and resolved styles
│   │   ├── glass_theme.dart              # Legacy theme helper
│   │   └── glass_tokens.dart             # Shape and duration tokens
│   └── performance/
│       ├── adaptive_quality.dart     # Compatibility exports
│       ├── device_capability.dart    # Runtime + native Android capability probe
│       ├── device_stats_io.dart      # dart:io CPU count helper
│       ├── device_stats_stub.dart    # Web/stub CPU count helper
│       └── rendering_monitor.dart    # Debug/profile frame timing monitor
├── data/
│   └── formulas.dart                 # Formula models and curated science data
├── providers/
│   ├── calculator_provider.dart      # Expression, result and history state
│   ├── converter_provider.dart       # Unit conversion state
│   ├── science_provider.dart         # Formula category and selection state
│   └── theme_provider.dart           # Theme, precision, haptics preferences
├── screens/
│   ├── about_screen.dart
│   ├── calculator_home.dart          # Standard / scientific calculator page
│   ├── chemistry_screen.dart
│   ├── history_screen.dart           # Full history route + HistorySheet
│   ├── main_entry_screen.dart        # Tab shell, Science popover and PageView
│   ├── mathematics_screen.dart
│   ├── physics_screen.dart
│   ├── privacy_policy_screen.dart
│   ├── science_screen.dart           # Shared formula reference implementation
│   ├── settings_screen.dart          # Settings route + SettingsPanel sheet
│   ├── splash_screen.dart
│   └── unit_converter_screen.dart
├── services/
│   ├── app_haptics.dart              # Platform-safe, preference-aware haptics
│   └── update_service.dart           # Android in-app update wrapper
└── widgets/
    ├── calculator_button.dart        # Glass keypad button primitive
    ├── display_section.dart          # Glass expression/result display
    ├── formula_info_card.dart        # Tabbed formula metadata card
    ├── keypad_section.dart           # Scientific/standard keypad layouts
    ├── mode_screen_wrapper.dart
    ├── update_dialog.dart
    └── common/
        ├── app_background.dart       # Static ambient backdrop
        ├── app_bottom_navigation_bar.dart
        ├── app_button.dart
        ├── app_choice.dart           # Chip, badge, switch, color swatch
        ├── app_dialog.dart
        ├── app_dropdown.dart
        ├── app_list_tile.dart
        ├── app_scaffold.dart
        ├── app_section_header.dart
        ├── app_segmented_control.dart
        ├── app_snack_bar.dart
        ├── app_surface.dart
        ├── app_tab_bar.dart
        └── app_text_field.dart

android/app/src/main/kotlin/.../MainActivity.kt   # Device profile method channel
test/
├── glass_test.dart
├── providers_test.dart
├── screens_test.dart
└── widget_test.dart
```

---

## Technology Stack

| Layer | Technology |
|---|---|
| SDK | Flutter ≥ 3.50.0, Dart ^3.14.0 |
| State management | `provider` (`ChangeNotifier`) |
| Math parsing | `math_expressions` |
| Glass design system | `liquid_glass_widgets: 1.33.0` |
| iOS primitives | `cupertino_ui` |
| Material components | `material_ui` |
| Typography | `google_fonts` (Google Fonts Lite) |
| Persistence | `shared_preferences` (`SharedPreferencesWithCache`) |
| Voice input | `speech_to_text` + `permission_handler` |
| App updates | `in_app_update` |
| Package metadata | `package_info_plus` |
| Markdown | `markdown` |
| Testing | `flutter_test`, `shared_preferences_platform_interface` |
| Linting | `flutter_lints` |
| Icons/launcher | `flutter_launcher_icons` |

---

## Getting Started

### Requirements

- Flutter **3.50.0** or newer
- Dart **3.14.0** or newer
- Android SDK/NDK as configured by Flutter
- Xcode for iOS/macOS builds
- Chrome/Edge for web builds

### Install dependencies

```bash
flutter pub get
```

### Run

```bash
flutter run
```

### Production builds

```bash
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows
flutter build macos
flutter build linux
```

### Quality checks

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

---

## Testing & Verification

### Automated test suite

Current coverage: **43 tests passing** across:

| File | Focus |
|---|---|
| `test/providers_test.dart` | Calculator arithmetic, functions, precision, history, invalid input, converter, theme state |
| `test/screens_test.dart` | Unit converter native dropdown flow, Mathematics inputs/chips, History dialog, Settings controls, Privacy Policy, Update dialog, MainEntry tabs + Science popover, FormulaInfoCard tabs |
| `test/widget_test.dart` | Splash, calculator keypad workflow, full-app workflow preserving state across quality/theme changes and history sheet |
| `test/glass_test.dart` | Quality config/tiers, design config, performance config, device capability classification, preference persistence, diagnostics, solid fallback, reduced motion, floating tab bar, solid dialog/toast/switch fallback |

### Verified results

- `flutter analyze` → **No issues found**
- `flutter test` → **All 43 tests passed**
- `flutter build apk --release` → succeeded (`59.0 MB`)
- `flutter build web --release` → succeeded
- Physical device smoke testing on **EB2101 / Android 13 (API 33)**:
  - app launched with Impeller OpenGL ES backend
  - floating glass navigation and Science popover opened correctly
  - Scientific Calculator, Mathematics, Physics, Chemistry and Units destinations navigate correctly
  - yellow debug underlines and overflow artifacts are gone
  - no fatal Flutter/Android errors in logs

> Hardware frame-time profiling, thermal profiling and low/mid-range Android
> benchmarking were not performed for this app. Published performance figures
> from `liquid_glass_widgets` belong to the package's own hardware benchmarks,
> not a direct measurement of InfiCalc. No performance improvement is claimed
> without actual profiling.

---

## Platform Support & Fallbacks

| Platform | Rendering support | Fallback behavior |
|---|---|---|
| Android (Impeller) | Premium / standard / minimal via adaptive engine | Solid Level 4 fallback available |
| Android (Skia) | Capped to standard / minimal | Solid surfaces where unavailable |
| iOS | Impeller Metal; premium supported | Reduce transparency → solid |
| Web (CanvasKit / Wasm) | Standard shader cap; minimal fallback | Battery saver → solid |
| Windows / Linux | Standard/minimal | Power saver / constrained → solid |
| macOS | Impeller Metal | Reduce transparency → solid |

Accessibility and system behaviors:

- System reduce motion is honored
- Reduce transparency / high contrast triggers solid fallback
- Safe areas handle Android/iOS system bars and gesture insets
- No sensors, no continuous background timers
- Dynamic lighting only while interacting
- Haptic feedback respects user preference and platform support

### Level 4 solid fallback

When the preference is `batterySaver` or reduce transparency is active:

- surfaces, cards, buttons, inputs, chips, switches, segmented controls,
  dialogs and sheets render opaque/solid
- navigation uses a transparent elevated bar instead of a glass platter
- dialogs use `AppDialog` solid surface
- feedback uses Material `SnackBar` instead of `GlassToast`
- glass shader quality, premium lens effects and dynamic lighting are disabled

---

## Dependencies

### Runtime dependencies (`pubspec.yaml`)

```yaml
environment:
  sdk: ^3.14.0
  flutter: ">=3.50.0"

dependencies:
  flutter:
    sdk: flutter
  cupertino_ui: ^1.1.8
  material_ui: ^1.14.0
  google_fonts: ^9.0.0
  provider: ^6.1.6
  math_expressions: ^3.2.1
  shared_preferences: ^2.5.6
  package_info_plus: ^10.2.2
  speech_to_text: ^7.5.0
  permission_handler: ^13.1.1
  in_app_update: ^5.0.0
  markdown: ^7.4.0
  liquid_glass_widgets: 1.33.0
```

### Development dependencies

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  shared_preferences_platform_interface: ^2.4.2  # in-memory async prefs tests
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4
```

Notes:

- `liquid_glass_widgets` is pinned to **1.33.0**.
- Only public package APIs are imported (`liquid_glass_widgets.dart`);
  internal `src/` imports and direct internal `LiquidGlass` usage are avoided.
- `material_ui` is the standalone Material design library required by Flutter
  3.50+ projects in this repo.
- `google_fonts_lite` is used through `google_fonts` 9 for tree-shakable
  typography.

---

## Known Limitations & Notes

- Non-fatal build warning: some dependency code references the
  `cupertino_icons` font package, while InfiCalc uses Material icons. The app
  bundles Material icons correctly; the warning does not fail builds.
- The package tab-bar lifted lens magnification is intentionally disabled for
  consistent labels/icons across Android GLES devices; standard indicator
  jelly and refraction remain active.
- In battery saver fallback, overlay menus use an anchored Material menu
  rather than a glass popover to keep shader usage at zero.
- Web performance depends on the browser's CanvasKit/Wasm compositor; no
  browser-specific FPS benchmarks are included.
- Overlay/PlatformView-specific glass passthrough scenarios are not used by
  InfiCalc's current screens.
- No custom frame-timing benchmark suite is currently checked into this repo;
  debug/profile `RenderingMonitor` and package diagnostics are available for
  future profiling.

---

## Roadmap

- [x] Standard and scientific calculator
- [x] Voice input
- [x] Unit converter
- [x] Mathematics / Physics / Chemistry formula reference
- [x] Adaptive themes and palettes
- [x] Liquid Glass design system migration
- [x] Adaptive rendering and performance configuration
- [x] Native pull-down controls and floating tab bar
- [x] Science popover with Scientific Calculator, Mathematics, Physics, Chemistry
- [x] Battery saver / solid fallback path
- [ ] Graphing calculator
- [ ] Custom user formulas
- [ ] Cloud sync
- [ ] Home-screen widgets/complications
- [ ] AI assistant
- [ ] On-device frame profiling benchmark suite
- [ ] Integration test suite on Android/iOS devices

---

## License

**Proprietary — All rights reserved.** Unauthorized reproduction or distribution
is prohibited.

---

<div align="center">

Built with Flutter · Powered by Liquid Glass Widgets 1.33.0

</div>
