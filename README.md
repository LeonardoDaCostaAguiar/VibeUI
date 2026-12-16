# VibeUI 2.0.0

[![CI](https://github.com/LeonardoDaCostaAguiar/VibeUI/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/LeonardoDaCostaAguiar/VibeUI/actions/workflows/ci.yml) ![Version](https://img.shields.io/github/v/release/LeonardoDaCostaAguiar/VibeUI?label=version&color=blue)
 ![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

**VibeUI** is an open-source native macOS design and development tool built with Swift and SwiftUI for the iOS developer, designer, and UI/UX community. It helps you create color systems, preview typography, explore animations and transitions, generate app icons, inspect map styling, and export reusable code.

## Features

- **Color systems:** Dual light and dark color tokens, palette presets, hue-based palette generation, image color extraction, CIELAB and OKLCH conversion, and a color meter for HEX, RGB, CMYK, HSL, and HSV with generated palettes.
- **Typography:** Drag-and-drop font previews using CoreText, with adjustable sample text and size.
- **Animations and transitions:** Interactive catalogs for full-screen animation, micro-interaction, and transition presets, with adjustable playback and generated SwiftUI examples.
- **Adaptive iPhone previews:** Live previews of palette colors, typography, animations, micro-interactions, and transitions that scale to the available workspace.
- **Neumorphic workspace:** Light and dark palettes with raised and inset surfaces, plus consistent top-aligned iPhone previews across animation, interaction, and transition stages.
- **Map styling:** MapKit previews with camera, elevation, style, and location controls, including an optional current-location request.
- **App icons:** Validate a 1024 × 1024 sRGB PNG, generate dark and tinted variants, and choose iOS or macOS when exporting an icon set.
- **Code export:** Generate SwiftUI, Metal and motion, JSON/OKLCH, and CSS `light-dark()` snippets.
- **Projects and localization:** Save palette projects locally and use the interface in English, Brazilian Portuguese, or Spanish.
- **App updates:** Manually check GitHub Releases for newer macOS DMG builds and open the download directly from the app. No update check runs at startup.
## Requirements

- macOS 14 or later
- Xcode or Swift 5.9 or later

## Download the app

GitHub Actions builds a macOS app archive and attaches it to each published GitHub Release. Download the latest release from [GitHub Releases](https://github.com/LeonardoDaCostaAguiar/VibeUI/releases/latest).

## Contributing

Bug reports, feature requests, code contributions, localization improvements, and accessibility fixes are welcome. Open an issue with reproduction steps or a clear proposal, then submit a pull request from a focused branch. Run `swift test` and `xcodebuild test -project VibeUI.xcodeproj -scheme VibeUI -destination 'platform=macOS'` before submitting changes. The first command runs package tests; the second runs both the Xcode unit tests and macOS UI automation.

The shared Xcode scheme contains `VibeUITests` for unit and view tests and `VibeUIUITests` for app automation, in the matching folders at the project root. `swift test` and the Xcode unit-test target use the same files in `VibeUITests`; they are not copies. CI runs both Xcode test targets with coverage enabled and uploads the result bundle.

## Support this project
VibeUI is free and open source under the MIT License. Contributing even a small amount—like buying a coffee—helps cover ongoing development time, testing across macOS and SwiftUI updates, maintaining CI workflows, and adding new design tools and presets for the community.

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/T8K82BKSOF)
## License

VibeUI is distributed under the MIT License. See [LICENSE](LICENSE).

