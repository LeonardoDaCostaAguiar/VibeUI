import Foundation
#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

enum NativeEngineBadge: String, CaseIterable, Hashable {
    case metalShader = "Metal Shader"
    case swiftUICanvas = "SwiftUI Canvas"
    case spriteKit = "SpriteKit"
    case coreAnimation = "Core Animation"
    case realityKit = "RealityKit"
}

enum MapStyleOption: String, CaseIterable, Hashable, Codable {
    case standard
    case imagery
    case hybrid
}

enum MapDefaults {
    static let latitude: Double = -22.9099
    static let longitude: Double = -47.0626
    static let pitch: Double = 60
    static let heading: Double = 35
    static let distance: Double = 1200
}

func deltaEOKLab(_ firstHex: String, _ secondHex: String) -> Double {
    let first = OKLCHConverter.oklch(from: firstHex)
    let second = OKLCHConverter.oklch(from: secondHex)
    let firstA = first.c * cos(first.h * .pi / 180)
    let firstB = first.c * sin(first.h * .pi / 180)
    let secondA = second.c * cos(second.h * .pi / 180)
    let secondB = second.c * sin(second.h * .pi / 180)
    return 100 * (pow(first.l - second.l, 2) + pow(firstA - secondA, 2) + pow(firstB - secondB, 2)).squareRoot()
}

nonisolated(unsafe) var checks = 0
nonisolated(unsafe) var failures = 0

func check(_ condition: Bool, _ label: String) {
    checks += 1
    if !condition {
        failures += 1
        print("FAIL \(label)")
    }
}

func checkApprox(_ value: Double, _ expected: Double, _ tolerance: Double, _ label: String) {
    check(abs(value - expected) <= tolerance, "\(label) value=\(value) expected=\(expected)")
}

func section(_ name: String) {
    print("== \(name)")
}

func testPerformancePolicy() {
    section("PerformancePolicy")
    for isAppleSilicon in [true, false] {
        for lowPower in [true, false] {
            for thermal in [true, false] {
                let policy = PerformancePolicy.policy(
                    isAppleSilicon: isAppleSilicon,
                    lowPowerMode: lowPower,
                    thermalSerious: thermal
                )
                let expectEconomy = !isAppleSilicon || lowPower || thermal
                check(policy.isEconomy == expectEconomy, "policy matrix \(isAppleSilicon) \(lowPower) \(thermal)")
                check((policy.frameInterval == nil) == !expectEconomy, "policy frameInterval \(isAppleSilicon) \(lowPower) \(thermal)")
            }
        }
    }
    check(PerformancePolicy.full.scaledCount(160) == 160, "full scaledCount")
    check(PerformancePolicy.economy.scaledCount(160) == 80, "economy scaledCount 160")
    check(PerformancePolicy.economy.scaledCount(10) == 12, "economy scaledCount floor")
    check(PerformancePolicy.economy.scaledCount(25) == 13, "economy scaledCount rounding")
    checkApprox(PerformancePolicy.economy.frameInterval ?? 0, 1.0 / 30.0, 0.0001, "economy frameInterval")
}

func testSeededRandom() {
    section("SeededRandom")
    var first = SeededRandom(seed: 42)
    var second = SeededRandom(seed: 42)
    var sum = 0.0
    for _ in 0..<10000 {
        let a = first.nextUnit()
        let b = second.nextUnit()
        check(a == b, "seeded determinism")
        check(a >= 0 && a < 1, "seeded range")
        sum += a
    }
    checkApprox(sum / 10000, 0.5, 0.02, "seeded mean")
    var ranged = SeededRandom(seed: 7)
    for _ in 0..<1000 {
        let value = ranged.next(in: 2...5)
        check(value >= 2 && value <= 5, "seeded closed range")
    }
}

func testIconMath() {
    section("IconVariantMath")
    checkApprox(IconVariantMath.smoothstep(0, from: 0, to: 1), 0, 0.0001, "smoothstep low")
    checkApprox(IconVariantMath.smoothstep(1, from: 0, to: 1), 1, 0.0001, "smoothstep high")
    checkApprox(IconVariantMath.smoothstep(0.5, from: 0, to: 1), 0.5, 0.0001, "smoothstep mid")
    checkApprox(IconVariantMath.piecewise(-1, points: [(0, 0), (1, 10)]), 0, 0.0001, "piecewise clamp low")
    checkApprox(IconVariantMath.piecewise(2, points: [(0, 0), (1, 10)]), 10, 0.0001, "piecewise clamp high")
    checkApprox(IconVariantMath.piecewise(0.25, points: [(0, 0), (1, 10)]), 2.5, 0.0001, "piecewise interp")
    checkApprox(IconVariantMath.piecewise(0.25, points: []), 0.25, 0.0001, "piecewise empty")

    let red = IconPixel(red: 1, green: 0, blue: 0)
    let hsl = IconVariantMath.hslComponents(of: red)
    checkApprox(hsl.hue, 0, 0.0001, "hsl red hue")
    checkApprox(hsl.saturation, 1, 0.0001, "hsl red saturation")
    checkApprox(hsl.lightness, 0.5, 0.0001, "hsl red lightness")
    let roundTrip = IconVariantMath.pixel(hue: hsl.hue, saturation: hsl.saturation, lightness: hsl.lightness)
    checkApprox(roundTrip.red, 1, 0.0001, "hsl roundtrip red")
    checkApprox(roundTrip.green, 0, 0.0001, "hsl roundtrip green")
    checkApprox(red.distance(to: red), 0, 0.0001, "pixel distance self")
    checkApprox(red.distance(to: IconPixel(red: 0, green: 0, blue: 0)), 1.0 / 3.0.squareRoot(), 0.0001, "pixel distance")

    let size = 64
    var pixels: [IconPixel] = []
    for y in 0..<size {
        for x in 0..<size {
            let isSymbol = x >= 20 && x < 44 && y >= 20 && y < 44
            pixels.append(isSymbol ? IconPixel(red: 0.8, green: 0.1, blue: 0.1) : IconPixel(red: 1, green: 1, blue: 1))
        }
    }
    let analysis = IconVariantMath.analyze(pixels: pixels, width: size, height: size)
    checkApprox(analysis.background.red, 1, 0.001, "icon background red")
    check(analysis.symbolIsDarker, "icon symbol darker")
    check(analysis.symbolWeights[32 * size + 32] > 0.9, "icon center weight")
    check(analysis.symbolWeights[0] < 0.1, "icon border weight")
    check(analysis.symbolWeights.count == pixels.count, "icon weights count")

    let dark = IconVariantMath.darkPixels(pixels: pixels, analysis: analysis)
    let tinted = IconVariantMath.tintedPixels(pixels: pixels, analysis: analysis)
    check(dark.count == pixels.count, "dark pixels count")
    check(tinted.count == pixels.count, "tinted pixels count")
    for pixel in dark + tinted {
        check(pixel.red >= 0 && pixel.red <= 1, "icon output red range")
        check(pixel.green >= 0 && pixel.green <= 1, "icon output green range")
        check(pixel.blue >= 0 && pixel.blue <= 1, "icon output blue range")
        check(pixel.alpha == 1, "icon output alpha")
    }
    for pixel in tinted {
        check(pixel.red == pixel.green && pixel.green == pixel.blue, "tinted grayscale")
    }
    check(dark[0].luminance < 0.2, "dark background is dark")
}

func testColorMath() {
    section("ColorMath")
    check(ColorHexConverter.normalize("#ff0000") == "#FF0000", "normalize lower")
    check(ColorHexConverter.normalize("FF0000") == "#FF0000", "normalize no hash")
    check(ColorHexConverter.normalize("#F00") == "#FF0000", "normalize short")
    check(ColorHexConverter.normalize("#FF000080") == "#FF0000", "normalize alpha")
    check(ColorHexConverter.normalize("") == ColorHexConverter.fallbackHex, "normalize empty fallback")
    check(ColorHexConverter.normalize("zzzzzz") == ColorHexConverter.fallbackHex, "normalize invalid fallback")
    check(ColorHexConverter.normalize("#12345") == ColorHexConverter.fallbackHex, "normalize bad length fallback")
    let rgb = ColorHexConverter.rgb(from: "#FF8000")
    checkApprox(rgb.r, 1, 0.001, "rgb r")
    checkApprox(rgb.g, 128.0 / 255.0, 0.001, "rgb g")
    checkApprox(rgb.b, 0, 0.001, "rgb b")
    check(ColorHexConverter.hex(r: 2, g: -1, b: 0.5) == "#FF0080", "hex clamp")

    for hex in ["#FF0000", "#00FF00", "#0000FF", "#123456", "#ABCDEF", "#808080", "#000000", "#FFFFFF"] {
        let oklch = OKLCHConverter.oklch(from: hex)
        check(oklch.l >= 0 && oklch.l <= 1, "oklch l range \(hex)")
        check(oklch.c >= 0, "oklch c range \(hex)")
        check(oklch.h >= 0 && oklch.h < 360, "oklch h range \(hex)")
        let back = OKLCHConverter.hex(from: oklch)
        let original = ColorHexConverter.rgb(from: hex)
        let restored = ColorHexConverter.rgb(from: back)
        checkApprox(restored.r, original.r, 0.02, "oklch roundtrip r \(hex)")
        checkApprox(restored.g, original.g, 0.02, "oklch roundtrip g \(hex)")
        checkApprox(restored.b, original.b, 0.02, "oklch roundtrip b \(hex)")
    }

    let whiteLab = CIELABConverter.rgbToLab(r: 1, g: 1, b: 1)
    checkApprox(whiteLab.l, 100, 0.5, "lab white l")
    let blackLab = CIELABConverter.rgbToLab(r: 0, g: 0, b: 0)
    checkApprox(blackLab.l, 0, 0.5, "lab black l")
    checkApprox(CIELABConverter.deltaE(whiteLab, whiteLab), 0, 0.0001, "deltaE self")
    check(CIELABConverter.deltaE(whiteLab, blackLab) > 90, "deltaE white black")

    checkApprox(WCAGAuditor.contrastRatio(hex1: "#000000", hex2: "#FFFFFF"), 21, 0.1, "wcag black white")
    checkApprox(WCAGAuditor.contrastRatio(hex1: "#FFFFFF", hex2: "#FFFFFF"), 1, 0.001, "wcag same")

    let enforced = OKLCHThemeSynthesizer.enforceWCAGContrast(
        foregroundHex: "#AAAAAA",
        againstBackgroundHex: "#FFFFFF",
        minimumRatio: 4.5,
        preferLighter: false
    )
    check(WCAGAuditor.contrastRatio(hex1: enforced, hex2: "#FFFFFF") >= 4.5, "enforce wcag reaches ratio")
    let already = OKLCHThemeSynthesizer.enforceWCAGContrast(
        foregroundHex: "#000000",
        againstBackgroundHex: "#FFFFFF",
        minimumRatio: 4.5,
        preferLighter: false
    )
    check(already == "#000000", "enforce wcag keeps passing color")

    for role in ColorToken.TokenRole.allCases {
        let dark = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: "#F8FAFC", role: role)
        let light = OKLCHThemeSynthesizer.synthesizeLightHex(fromDarkHex: "#0B0E14", role: role)
        check(dark.hasPrefix("#") && dark.count == 7, "synthesize dark format \(role.rawValue)")
        check(light.hasPrefix("#") && light.count == 7, "synthesize light format \(role.rawValue)")
    }
    let synthesizedBackground = OKLCHThemeSynthesizer.synthesizeDarkHex(fromLightHex: "#FFFFFF", role: .background)
    check(WCAGAuditor.relativeLuminance(hex: synthesizedBackground) < 0.05, "synthesized dark background luminance")
}

func testPalettes() {
    section("PresetPalettes")
    check(PresetPalettes.all.count == 28, "palette count 28")
    check(PresetPalettes.renewed.count == 14, "palette renewed count")
    check(PresetPalettes.classic.count == 14, "palette classic count")
    check(Set(PresetPalettes.all.map(\.id)).count == 28, "palette ids unique")
    check(Set(PresetPalettes.renewed.map(\.title)).count == 14, "palette renewed titles unique")
    check(Set(PresetPalettes.classic.map(\.title)).count == 14, "palette classic titles unique")
    check(PresetPalettes.classic.map(\.title) == ["Aurora", "Oceano", "Pôr do Sol", "Floresta", "Terracota", "Menta", "Cereja", "Grafite", "Dourado", "Noite Violeta", "Mono Violeta", "Aqua Splash", "Night Vice City", "Lavanda"], "palette classic names")
    check(Set(PresetPalettes.all.map(\.title)).count == 28, "palette titles unique across collections")
    check(PresetPalettes.renewed.map(\.title).contains("Vice City Night"), "palette vice city night renewed")
    check(PresetPalettes.palette(id: "vice-city") != nil, "palette lookup")
    check(PresetPalettes.palette(id: "vice-city-night") != nil, "palette vice city night lookup")
    check(PresetPalettes.palette(id: "classica-vice-city") == nil, "palette classic vice city retired")
    check(PresetPalettes.palette(id: "classica-aqua-splash") != nil, "palette classic aqua lookup")
    check(!StudioPalettePreset.adjustments.isEmpty, "palette classic adjustments declared")
    for adjustment in StudioPalettePreset.adjustments {
        let preset = PresetPalettes.palette(id: adjustment.paletteID)
        let token = preset?.project.tokens.first { $0.role == adjustment.role }
        check(token?.hex(forDarkMode: adjustment.isDark) == adjustment.mappedHex, "palette classic adjustment applied \(adjustment.paletteID) \(adjustment.role.rawValue)")
        print("classic adjustment \(adjustment.paletteName) \(adjustment.isDark ? "dark" : "light") \(adjustment.role.rawValue) \(adjustment.originalHex ?? "derived") -> \(adjustment.mappedHex) \(adjustment.reason.rawValue)")
    }
    for preset in PresetPalettes.all {
        for token in preset.project.tokens {
            for (mode, hex) in [("light", token.lightHex), ("dark", token.darkHex)] {
                let lightness = OKLCHConverter.oklch(from: hex).l
                check(hex != "#FFFFFF" && hex != "#000000", "palette sem branco/preto puro \(preset.id) \(token.name) \(mode)")
                check(lightness <= 0.992 && lightness >= 0.10, "palette sem quase-branco/preto \(preset.id) \(token.name) \(mode) L=\(lightness)")
            }
        }
        let paletteTokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
        for isDark in [false, true] {
            let mode = isDark ? "dark" : "light"
            for role in ColorToken.TokenRole.allCases {
                check(paletteTokens[role] != nil, "palette papel presente \(preset.id) \(mode) \(role.rawValue)")
            }
            func paletteHex(_ role: ColorToken.TokenRole) -> String {
                paletteTokens[role]?.hex(forDarkMode: isDark) ?? "#000000"
            }
            let textPrimaryMin = [ColorToken.TokenRole.background, .surface].map { WCAGAuditor.contrastRatio(hex1: paletteHex(.textPrimary), hex2: paletteHex($0)) }.min() ?? 0
            let brandMin = [ColorToken.TokenRole.primary, .secondary, .accent].flatMap { role in [ColorToken.TokenRole.background, .surface].map { WCAGAuditor.contrastRatio(hex1: paletteHex(role), hex2: paletteHex($0)) } }.min() ?? 0
            let separation = WCAGAuditor.contrastRatio(hex1: paletteHex(.surface), hex2: paletteHex(.background))
            let surfaceLightness = OKLCHConverter.oklch(from: paletteHex(.surface)).l
            check(textPrimaryMin >= 7, "palette contraste textPrimary>=7 \(preset.id) \(mode) \(textPrimaryMin)")
            check(brandMin >= 4.5, "palette contraste brand>=4.5 \(preset.id) \(mode) \(brandMin)")
            check(separation >= 1.25, "palette separacao surface/background>=1.25 \(preset.id) \(mode) \(separation)")
            check(surfaceLightness <= 0.992, "palette surface sem quase-branco L<=0.992 \(preset.id) \(mode) L=\(surfaceLightness)")
            print("palette contrast \(preset.title) \(mode) textPrimary=\(String(format: "%.2f", textPrimaryMin)) brandMin=\(String(format: "%.2f", brandMin)) surfaceBackground=\(String(format: "%.2f", separation)) surfaceL=\(String(format: "%.3f", surfaceLightness))")
        }
    }
    check(PresetPalettes.palette(id: "nao-existe") == nil, "palette lookup missing")

    check(ColorToken.TokenRole.allCases.count == 6, "token roles six")
    for preset in PresetPalettes.all {
        check(preset.project.tokens.count == 6, "token count six \(preset.id)")
    }
    for id in ["vice-city", "vice-city-night"] {
        guard let preset = PresetPalettes.palette(id: id) else {
            check(false, "vice palette exists \(id)")
            continue
        }
        let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
        for isDark in [false, true] {
            func viceHex(_ role: ColorToken.TokenRole) -> String {
                tokens[role]?.hex(forDarkMode: isDark) ?? "#000000"
            }
            var worst = Double.greatestFiniteMagnitude
            for foreground in [ColorToken.TokenRole.textPrimary] {
                for surface in [ColorToken.TokenRole.background, .surface] {
                    worst = min(worst, WCAGAuditor.contrastRatio(hex1: viceHex(foreground), hex2: viceHex(surface)))
                }
            }
            for foreground in [ColorToken.TokenRole.primary, .secondary, .accent] {
                for surface in [ColorToken.TokenRole.background, .surface] {
                    worst = min(worst, WCAGAuditor.contrastRatio(hex1: viceHex(foreground), hex2: viceHex(surface)))
                }
            }
            print("vice contrast \(preset.title) \(isDark ? "dark" : "light") worst=\(String(format: "%.2f", worst))")
            check(worst >= 4.78, "vice contrast floor \(id) dark=\(isDark)")
        }
    }
    func paletteDistance(_ first: PresetPalette, _ second: PresetPalette, isDark: Bool) -> Double {
        let weights: [(ColorToken.TokenRole, Double)] = [(.primary, 3), (.secondary, 2), (.accent, 2), (.background, 1), (.surface, 0.7), (.textPrimary, 0.5)]
        var total = 0.0
        var weightSum = 0.0
        for (role, weight) in weights {
            guard let firstToken = first.project.tokens.first(where: { $0.role == role }),
                  let secondToken = second.project.tokens.first(where: { $0.role == role }) else {
                check(false, "palette identity papel ausente \(first.id) \(second.id) \(role.rawValue)")
                return 0
            }
            let delta = deltaEOKLab(firstToken.hex(forDarkMode: isDark), secondToken.hex(forDarkMode: isDark))
            total += weight * delta * delta
            weightSum += weight
        }
        return (total / weightSum).squareRoot()
    }
    for isDark in [false, true] {
        var closestDistance = Double.greatestFiniteMagnitude
        var closestPair = ""
        for firstIndex in PresetPalettes.all.indices {
            for secondIndex in PresetPalettes.all.indices where secondIndex > firstIndex {
                let distance = paletteDistance(PresetPalettes.all[firstIndex], PresetPalettes.all[secondIndex], isDark: isDark)
                if distance < closestDistance {
                    closestDistance = distance
                    closestPair = "\(PresetPalettes.all[firstIndex].title) x \(PresetPalettes.all[secondIndex].title)"
                }
                check(distance >= 6.0, "palette identity distance por tema >=6.0 DeltaE OKLab ponderado, cerca de 2.5x o JND de 2.3, \(isDark ? "dark" : "light") \(PresetPalettes.all[firstIndex].id) \(PresetPalettes.all[secondIndex].id) \(distance)")
            }
        }
        print("palette closest pair \(isDark ? "dark" : "light") \(closestPair) deltaE=\(String(format: "%.2f", closestDistance))")
    }

    let derivedColors = DerivedExportColors.all(project: PaletteProject.defaultStudioPalette)
    check(derivedColors.map(\.name) == ["onPrimary", "primaryHover", "primaryActive", "onSecondary", "secondaryHover", "secondaryActive", "onAccent", "accentHover", "accentActive"], "derived export names")
    for derived in derivedColors where derived.name.hasPrefix("on") {
        check(derived.lightHex == "#000000" || derived.lightHex == "#FFFFFF", "derived on light \(derived.name)")
        check(derived.darkHex == "#000000" || derived.darkHex == "#FFFFFF", "derived on dark \(derived.name)")
    }
    for preset in PresetPalettes.all {
        let derived = DerivedExportColors.all(project: preset.project)
        check(derived.count == 9, "derived count \(preset.id)")
        for (onName, role) in [("onPrimary", ColorToken.TokenRole.primary), ("onSecondary", .secondary), ("onAccent", .accent)] {
            guard let onColor = derived.first(where: { $0.name == onName }),
                  let brand = preset.project.tokens.first(where: { $0.role == role }) else {
                check(false, "derived \(onName) presente \(preset.id)")
                continue
            }
            check(WCAGAuditor.contrastRatio(hex1: onColor.lightHex, hex2: brand.lightHex) >= 4.5, "derived \(onName) contraste>=4.5 light \(preset.id)")
            check(WCAGAuditor.contrastRatio(hex1: onColor.darkHex, hex2: brand.darkHex) >= 4.5, "derived \(onName) contraste>=4.5 dark \(preset.id)")
        }
    }
    let primaryToken = PaletteProject.defaultStudioPalette.tokens.first { $0.role == .primary }
    if let primaryToken {
        let hoverLight = DerivedExportColors.lightnessShiftedHex(primaryToken.lightHex, delta: -0.045)
        let hoverDark = DerivedExportColors.lightnessShiftedHex(primaryToken.darkHex, delta: 0.045)
        check(OKLCHConverter.oklch(from: hoverLight).l < OKLCHConverter.oklch(from: primaryToken.lightHex).l, "derived hover light darker")
        check(OKLCHConverter.oklch(from: hoverDark).l > OKLCHConverter.oklch(from: primaryToken.darkHex).l, "derived hover dark lighter")
    }

    for preset in PresetPalettes.all {
        check(preset.project.tokens.count == 6, "palette tokens \(preset.id)")
        check(Set(preset.project.tokens.map(\.role)) == Set(ColorToken.TokenRole.allCases), "palette roles \(preset.id)")
        check(Set(preset.project.tokens.map(\.name)).count == 6, "palette token names \(preset.id)")
        for token in preset.project.tokens {
            check(token.lightHex.hasPrefix("#") && token.lightHex.count == 7, "token light hex \(preset.id) \(token.name)")
            check(token.darkHex.hasPrefix("#") && token.darkHex.count == 7, "token dark hex \(preset.id) \(token.name)")
            check(token.hex(forDarkMode: false) == token.lightHex, "token hex light \(preset.id) \(token.name)")
            check(token.hex(forDarkMode: true) == token.darkHex, "token hex dark \(preset.id) \(token.name)")
            for (mode, hex) in [("light", token.lightHex), ("dark", token.darkHex)] {
                let lightness = OKLCHConverter.oklch(from: hex).l
                check(hex != "#FFFFFF" && hex != "#000000", "palette sem branco/preto puro \(preset.id) \(token.name) \(mode)")
                check(lightness <= 0.992 && lightness >= 0.10, "palette sem quase-branco/preto L fora de 0.10...0.992 \(preset.id) \(token.name) \(mode) L=\(lightness)")
            }
        }
        let tokens = Dictionary(uniqueKeysWithValues: preset.project.tokens.map { ($0.role, $0) })
        for isDark in [false, true] {
            func hex(_ role: ColorToken.TokenRole) -> String {
                tokens[role]?.hex(forDarkMode: isDark) ?? "#000000"
            }
            let theme = isDark ? "dark" : "light"
            for surface in [ColorToken.TokenRole.background, .surface] {
                check(WCAGAuditor.contrastRatio(hex1: hex(.textPrimary), hex2: hex(surface)) >= 7, "contrast textPrimary \(preset.id) \(theme) \(surface.rawValue)")
            }
            for role in [ColorToken.TokenRole.primary, .secondary, .accent] {
                for surface in [ColorToken.TokenRole.background, .surface] {
                    check(WCAGAuditor.contrastRatio(hex1: hex(role), hex2: hex(surface)) >= 4.5, "contrast \(role.rawValue) \(preset.id) \(theme) \(surface.rawValue)")
                }
            }
        }
        for language in AppLanguage.allCases {
            let description = preset.localizedDescription(language: language)
            check(description != preset.descriptionKey && !description.isEmpty, "palette description \(preset.id) \(language.rawValue)")
        }
    }

    let project = PaletteProject.defaultStudioPalette
    check(project.tokens.count == 6, "default palette tokens")
    var revised = project
    revised.revision += 1
    check(project.stateSignature != revised.stateSignature, "state signature revision")
    let synthesized = ColorToken(name: "x", lightHex: "#FFFFFF", role: .background)
    check(synthesized.darkHex.count == 7, "token synthesized dark")
    check(WCAGAuditor.relativeLuminance(hex: synthesized.darkHex) < WCAGAuditor.relativeLuminance(hex: synthesized.lightHex), "token synthesized dark luminance")
}

func testWindowChromeTheme() {
    section("WindowChromeTheme")
    let projects = PresetPalettes.all.map { ($0.id, $0.project) } + [("default", PaletteProject.defaultStudioPalette)]
    for (id, project) in projects {
        for isDark in [false, true] {
            let theme = WindowChromeTheme(tokens: project.tokens, isDark: isDark)
            let mode = isDark ? "dark" : "light"
            let steps: [(String, String)] = [
                ("well", theme.wellHex),
                ("background", theme.backgroundHex),
                ("sidebar", theme.sidebarHex),
                ("surface", theme.surfaceHex),
                ("card", theme.cardHex),
                ("elevated", theme.elevatedHex)
            ]
            for (name, hex) in steps {
                let color = OKLCHConverter.oklch(from: hex)
                check(hex != "#FFFFFF" && hex != "#000000", "chrome sem branco/preto puro \(id) \(mode) \(name) \(hex)")
                if name != "background" {
                    check(color.c >= 0.008, "chrome tingido \(id) \(mode) \(name) c=\(color.c)")
                }
                if name == "background" {
                    let paletteHex = project.tokens.first { $0.role == .background }?.hex(forDarkMode: isDark)
                    check(hex == paletteHex, "chrome fundo segue paleta \(id) \(mode) \(hex) vs \(paletteHex ?? "nil")")
                }
                check(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, hex) >= 4.5, "chrome contraste primario \(id) \(mode) \(name)")
                check(WindowChromeTheme.contrastRatio(theme.textSecondaryHex, hex) >= 4.5, "chrome contraste secundario \(id) \(mode) \(name)")
            }
            let lightnesses = steps.map { OKLCHConverter.oklch(from: $0.1).l }
            for index in 1..<lightnesses.count {
                let delta = abs(lightnesses[index] - lightnesses[index - 1])
                check(delta >= 0.0015 && delta <= 0.065, "chrome escada plana neumorfica \(id) \(mode) \(steps[index].0) delta=\(delta)")
            }
            let direction = lightnesses[2] > lightnesses[1] ? 1.0 : -1.0
            check(lightnesses[0] < lightnesses[1], "chrome escada well abaixo do fundo \(id) \(mode)")
            for index in 2..<lightnesses.count {
                check((lightnesses[index] - lightnesses[index - 1]) * direction > 0, "chrome escada direcao assinada \(id) \(mode) \(steps[index].0) delta=\(lightnesses[index] - lightnesses[index - 1])")
                check(deltaEOKLab(steps[index].1, steps[index - 1].1) >= 0.25, "chrome escada degrau mensuravel DeltaE>=0.25 \(id) \(mode) \(steps[index].0)")
            }
            check((lightnesses[5] - lightnesses[1]) * direction > 0, "chrome escada elevated na direcao da escada \(id) \(mode)")
            check(theme.neumorphicHighlightHex != "#FFFFFF", "neumorphic highlight sem branco puro \(id) \(mode)")
            check(theme.neumorphicShadowHex != "#000000", "neumorphic shadow sem preto puro \(id) \(mode)")
            check(OKLCHConverter.oklch(from: theme.neumorphicHighlightHex).l - OKLCHConverter.oklch(from: theme.cardHex).l >= (isDark ? 0.02 : 0.025), "neumorphic highlight separacao \(id) \(mode)")
            check(OKLCHConverter.oklch(from: theme.backgroundHex).l - OKLCHConverter.oklch(from: theme.neumorphicShadowHex).l >= (isDark ? 0.09 : 0.16), "neumorphic shadow separacao \(id) \(mode)")
            check(OKLCHConverter.oklch(from: theme.neumorphicHighlightHex).c >= 0.005, "neumorphic highlight tingido \(id) \(mode)")
            check(OKLCHConverter.oklch(from: theme.neumorphicShadowHex).c >= 0.015, "neumorphic shadow tingido \(id) \(mode)")
            let border = OKLCHConverter.oklch(from: theme.borderHex)
            check(border.c <= 0.021, "chrome borda neutra \(id) \(mode) c=\(border.c)")
            check(WindowChromeTheme.contrastRatio(theme.borderHex, theme.backgroundHex) >= 1.5, "chrome borda visivel \(id) \(mode)")
            check(WindowChromeTheme.contrastRatio(theme.borderHex, theme.cardHex) >= 1.4, "chrome borda no card \(id) \(mode)")
        }
    }
    for isDark in [false, true] {
        let mode = isDark ? "dark" : "light"
        let themes = PresetPalettes.all.map { WindowChromeTheme(tokens: $0.project.tokens, isDark: isDark) }
        var closestSwitch = Double.greatestFiniteMagnitude
        var closestPair = ""
        for firstIndex in themes.indices {
            for secondIndex in themes.indices where secondIndex > firstIndex {
                let first = themes[firstIndex]
                let second = themes[secondIndex]
                let parts = [
                    deltaEOKLab(first.backgroundHex, second.backgroundHex),
                    deltaEOKLab(first.sidebarHex, second.sidebarHex),
                    deltaEOKLab(first.surfaceHex, second.surfaceHex),
                    deltaEOKLab(first.cardHex, second.cardHex),
                    deltaEOKLab(first.elevatedHex, second.elevatedHex),
                    deltaEOKLab(first.accentHex, second.accentHex),
                    deltaEOKLab(first.secondaryAccentHex, second.secondaryAccentHex),
                    deltaEOKLab(first.textPrimaryHex, second.textPrimaryHex)
                ]
                let meanDelta = (parts.map { $0 * $0 }.reduce(0, +) / Double(parts.count)).squareRoot()
                if meanDelta < closestSwitch {
                    closestSwitch = meanDelta
                    closestPair = "\(PresetPalettes.all[firstIndex].title) x \(PresetPalettes.all[secondIndex].title)"
                }
                check(meanDelta >= 2.3, "chrome troca de paleta perceptivel DeltaE RMS fundo/escada/accent/secundario/texto>=2.3, o JND, \(mode) \(PresetPalettes.all[firstIndex].id) \(PresetPalettes.all[secondIndex].id) \(meanDelta)")
            }
        }
        print("chrome closest palette switch \(mode) \(closestPair) rmsDeltaE=\(String(format: "%.2f", closestSwitch))")
    }
    let solidTokens = PaletteProject.defaultStudioPalette.tokens
    for hex in ["#FF0000", "#123456", "#F5C518", "#F8F8F8", "#101010", "#FFFFFF", "#FEFEFE", "#FDFDFD", "#FFFEFE", "#FEFDFE", "#000000", "#010101", "#020202", "#030303", "#010000", "#000101"] {
        for isDark in [false, true] {
            let mode = isDark ? "dark" : "light"
            let theme = WindowChromeTheme(tokens: solidTokens, isDark: isDark, solidBackgroundHex: hex)
            let pure = ["#FFFFFF", "#FEFEFE", "#FDFDFD", "#FFFEFE", "#FEFDFE"].contains(hex) ? "#FFFFFF" : "#000000"
            let isNearPure = !["#FF0000", "#123456", "#F5C518", "#F8F8F8", "#101010"].contains(hex)
            if isNearPure {
                check(theme.backgroundHex != hex, "chrome fundo solido quase-puro clampado \(hex) \(mode)")
                check(theme.backgroundHex != pure, "chrome fundo solido quase-puro nao vira puro \(hex) \(mode)")
                check(deltaEOKLab(theme.backgroundHex, pure) >= 1.5, "chrome fundo solido clamp longe do puro DeltaE>=1.5 \(hex) \(mode) \(theme.backgroundHex)")
                let lightness = OKLCHConverter.oklch(from: theme.backgroundHex).l
                check(lightness <= 0.99 && lightness >= 0.10, "chrome fundo solido clamp L em 0.10...0.99 \(hex) \(mode) L=\(lightness)")
            } else {
                check(theme.backgroundHex == hex, "chrome fundo solido exato \(hex) \(mode)")
            }
            check(deltaEOKLab(theme.sidebarHex, theme.backgroundHex) >= 0.4, "chrome fundo solido sidebar derivada DeltaE>=0.4 \(hex) \(mode)")
            check(deltaEOKLab(theme.cardHex, theme.backgroundHex) >= 1.5, "chrome fundo solido card derivado DeltaE>=1.5 \(hex) \(mode)")
            check(deltaEOKLab(theme.borderHex, theme.backgroundHex) >= 3.0, "chrome fundo solido borda perceptivel DeltaE>=3 \(hex) \(mode)")
            check(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.sidebarHex) >= 4.5, "chrome fundo solido texto na sidebar \(hex) \(mode)")
            check(WindowChromeTheme.contrastRatio(theme.textPrimaryHex, theme.cardHex) >= 4.5, "chrome fundo solido texto no card \(hex) \(mode)")
            let paletteTheme = WindowChromeTheme(tokens: solidTokens, isDark: isDark)
            if hex != paletteTheme.backgroundHex {
                check(theme.sidebarHex != paletteTheme.sidebarHex, "chrome fundo solido sidebar nao e a da paleta \(hex) \(mode)")
                check(theme.cardHex != paletteTheme.cardHex, "chrome fundo solido card nao e o da paleta \(hex) \(mode)")
            }
        }
    }
    for preset in PresetPalettes.all {
        for isDark in [false, true] {
            let paletteBackground = preset.project.tokens.first { $0.role == .background }?.hex(forDarkMode: isDark)
            let offTheme = WindowChromeTheme(tokens: preset.project.tokens, isDark: isDark, solidBackgroundHex: nil)
            check(offTheme.backgroundHex == paletteBackground, "chrome fundo solido desligado volta exatamente ao Background \(preset.id) \(isDark ? "dark" : "light")")
        }
    }
}

func testCatalogAndLocalization() {
    section("Catalogo e L10n")
    check(AppLanguage.allCases.count == 3, "languages count")
    check(AppLanguage.allCases.contains(AppLanguage.detectFromSystem()), "detect language")
    check(L10n.string("chave.que.nao.existe", language: .en) == "chave.que.nao.existe", "missing key returns key")
    check(L10n.format("tokens.title", language: .en, 6) == "TOKENS (6)", "l10n format")
    check(L10n.format("export.subtitle", language: .ptBR, "Mata Atlântica", "Anim", "Micro") == "Paleta: Mata Atlântica \u{2022} Animação: Anim \u{2022} Interação: Micro", "l10n export subtitle three args")
    check(!L10n.format("export.subtitle", language: .ptBR, "Anim", "Micro").contains("%@"), "l10n format missing arg does not crash or leak")
    check(!L10n.format("tokens.title", language: .en, 6, "extra").contains("%"), "l10n format extra arg ignored")
    for key in L10n.allKeys {
        for language in AppLanguage.allCases {
            let template = L10n.string(key, language: language)
            let specifiers = L10n.formatSpecifiers(in: template)
            var args: [CVarArg] = []
            for specifier in specifiers {
                if specifier.hasSuffix("f") {
                    args.append(12.5)
                } else if specifier.hasSuffix("d") || specifier.hasSuffix("i") {
                    args.append(7)
                } else {
                    args.append("X")
                }
            }
            let rendered: String
            switch args.count {
            case 0:
                rendered = L10n.format(key, language: language)
            case 1:
                rendered = L10n.format(key, language: language, args[0])
            case 2:
                rendered = L10n.format(key, language: language, args[0], args[1])
            case 3:
                rendered = L10n.format(key, language: language, args[0], args[1], args[2])
            default:
                rendered = L10n.format(key, language: language, args[0], args[1], args[2], args[3])
            }
            check(template != key, "l10n chave existente sem vazar \(key) \(language.rawValue)")
            check(!template.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "l10n chave existente nao vazia \(key) \(language.rawValue)")
            check(L10n.formatSpecifiers(in: rendered).isEmpty, "l10n format rendered \(key) \(language.rawValue)")
            check(!rendered.isEmpty, "l10n format nonempty \(key) \(language.rawValue)")
        }
    }
    check(L10n.stageString("mode.palette", language: .ptBR) != "mode.palette", "stageString")

    print("transitions count 105 fora do harness: TransitionPreset vive em Views/TransitionsLibraryView.swift, fora do subconjunto puro; contagem cobrada no XCTest existente CenturyCatalogTests/FeatureTests/PlaybackContractTests")
    for id in 1...105 {
        for language in AppLanguage.allCases {
            let titleKey = String(format: "transition.%02d.title", id)
            let subtitleKey = String(format: "transition.%02d.subtitle", id)
            check(L10n.stageString(titleKey, language: language) != titleKey, "transition title l10n \(id) \(language.rawValue)")
            check(L10n.stageString(subtitleKey, language: language) != subtitleKey, "transition subtitle l10n \(id) \(language.rawValue)")
        }
    }
    check(FullScreenAnimationPreset.allPresets.count == 100, "animations count")
    check(FullScreenAnimationPreset.allPresets.map(\.id) == Array(1...100), "animations ids")
    check(Set(FullScreenAnimationPreset.allPresets.map(\.kind)).count == 100, "animations kinds unique")
    check(Set(FullScreenAnimationPreset.allPresets.map(\.title)).count == 100, "animations titles unique")
    check(FullScreenAnimationPreset.AnimationKind.allCases.count == 100, "animation kind cases")
    check(Set(FullScreenAnimationPreset.AnimationKind.allCases.map(\.rawValue)) == Set(1...100), "animation kind raw values")

    check(MicroInteractionPreset.allPresets.count == 85, "micros count")
    check(MicroInteractionPreset.allPresets.map(\.id) == Array(1...85), "micros ids")
    check(Set(MicroInteractionPreset.allPresets.map(\.kind)).count == 85, "micros kinds unique")
    check(Set(MicroInteractionPreset.allPresets.map(\.title)).count == 85, "micros titles unique")
    check(MicroInteractionPreset.InteractionKind.allCases.count == 85, "micro kind cases")
    check(FullScreenAnimationPreset.allPresets.allSatisfy { $0.playback == .continuous }, "playback animations continuous 100")
    check(MicroInteractionPreset.allPresets.filter { $0.playback == .autoDemo }.count == 62, "playback micros autoDemo 62")
    check(MicroInteractionPreset.allPresets.filter { $0.playback == .triggeredToggle }.count == 23, "playback micros triggeredToggle 23")
    check(MicroInteractionPreset.symbolPresets.allSatisfy { $0.playback == .autoDemo }, "playback symbols autoDemo")
    check(MicroInteractionPreset.symbolPresets.map(\.id) == [64, 66, 67, 69], "symbols filter presets")
    check(MicroInteractionPreset.allPresets.filter(\.isSymbolEffect).count == 4, "symbols filter count")
    check(L10n.stageFormat("micro.filter.symbols", language: .ptBR, 4) == "Símbolos (4)", "symbols filter label pt")
    check(L10n.stageFormat("micro.filter.symbols", language: .en, 4) == "Symbols (4)", "symbols filter label en")
    check(L10n.stageFormat("micro.filter.symbols", language: .es, 4) == "Símbolos (4)", "symbols filter label es")

    check(L10n.format("icon.error.dimensions", language: .en, 100, 200) == "Invalid dimensions (100\u{00D7}200 px). Icon must be exactly 1024\u{00D7}1024 px.", "icon dimensions en exato 100 antes de 200")
    check(L10n.format("icon.error.dimensions", language: .ptBR, 100, 200) == "Dimens\u{00F5}es inv\u{00E1}lidas (100\u{00D7}200 px). O \u{00ED}cone deve ter exatamente 1024\u{00D7}1024 px.", "icon dimensions pt exato 100 antes de 200")
    check(L10n.format("icon.error.dimensions", language: .es, 100, 200) == "Dimensiones no v\u{00E1}lidas (100\u{00D7}200 px). El \u{00ED}cono debe medir exactamente 1024\u{00D7}1024 px.", "icon dimensions es exato 100 antes de 200")
    for preset in FullScreenAnimationPreset.allPresets {
        let englishTitle = preset.localizedTitle(language: .en)
        let englishSubtitle = preset.localizedSubtitle(language: .en)
        for language in AppLanguage.allCases {
            let title = preset.localizedTitle(language: language)
            let subtitle = preset.localizedSubtitle(language: language)
            check(title != "animations.preset.\(preset.id).title", "animation title l10n \(preset.id) \(language.rawValue)")
            check(subtitle != "animations.preset.\(preset.id).subtitle", "animation subtitle l10n \(preset.id) \(language.rawValue)")
            check(!title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation title nao vazio \(preset.id) \(language.rawValue)")
            check(!subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation subtitle nao vazio \(preset.id) \(language.rawValue)")
            if language != .en {
                check(title != englishTitle, "animation title pt/es != en \(preset.id) \(language.rawValue)")
                check(subtitle != englishSubtitle, "animation subtitle pt/es != en \(preset.id) \(language.rawValue)")
            }
        }
    }
    for preset in MicroInteractionPreset.allPresets {
        let englishTitle = preset.localizedTitle(language: .en)
        let englishSubtitle = preset.localizedSubtitle(language: .en)
        for language in AppLanguage.allCases {
            let title = preset.localizedTitle(language: language)
            let subtitle = preset.localizedSubtitle(language: language)
            check(title != "micro.preset.\(preset.id).title", "micro title l10n \(preset.id) \(language.rawValue)")
            check(subtitle != "micro.preset.\(preset.id).subtitle", "micro subtitle l10n \(preset.id) \(language.rawValue)")
            check(!title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro title nao vazio \(preset.id) \(language.rawValue)")
            check(!subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro subtitle nao vazio \(preset.id) \(language.rawValue)")
            if language != .en {
                check(title != englishTitle, "micro title pt/es != en \(preset.id) \(language.rawValue)")
                check(subtitle != englishSubtitle, "micro subtitle pt/es != en \(preset.id) \(language.rawValue)")
            }
        }
    }
    for category in FullScreenAnimationPreset.Category.allCases {
        let englishTitle = category.localizedTitle(language: .en)
        for language in AppLanguage.allCases {
            let title = category.localizedTitle(language: language)
            check(!title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "animation category l10n \(category.rawValue)")
            check(!title.hasPrefix("animations.cat."), "animation category key leak \(category.rawValue)")
            if language != .en {
                check(title != englishTitle, "animation category pt/es != en \(category.rawValue) \(language.rawValue)")
            }
        }
    }
    for category in MicroInteractionPreset.Category.allCases {
        let englishTitle = category.localizedTitle(language: .en)
        for language in AppLanguage.allCases {
            let title = category.localizedTitle(language: language)
            check(!title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "micro category l10n \(category.rawValue)")
            check(!title.hasPrefix("micro.cat."), "micro category key leak \(category.rawValue)")
            if language != .en {
                check(title != englishTitle, "micro category pt/es != en \(category.rawValue) \(language.rawValue)")
            }
        }
    }
    for mode in StudioMode.allCases {
        let englishTitle = mode.localizedTitle(language: .en)
        let englishSubtitle = mode.localizedSubtitle(language: .en)
        for language in AppLanguage.allCases {
            let title = mode.localizedTitle(language: language)
            let subtitle = mode.localizedSubtitle(language: language)
            check(!title.hasPrefix("mode."), "mode title key leak \(mode.rawValue)")
            check(!subtitle.hasPrefix("mode."), "mode subtitle key leak \(mode.rawValue)")
            check(!title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "mode title empty \(mode.rawValue)")
            check(!subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "mode subtitle empty \(mode.rawValue)")
            if language != .en {
                if mode == .mapKit {
                    check(title == "MapKit 3D", "mode mapKit nome proprio \(language.rawValue)")
                } else {
                    check(title != englishTitle, "mode title pt/es != en \(mode.rawValue) \(language.rawValue)")
                }
                check(subtitle != englishSubtitle, "mode subtitle pt/es != en \(mode.rawValue) \(language.rawValue)")
            }
        }
        check(!mode.systemImage.isEmpty, "mode system image \(mode.rawValue)")
    }
    for group in StudioMode.SectionGroup.allCases {
        let englishTitle = group.localizedTitle(language: .en)
        for language in AppLanguage.allCases {
            let title = group.localizedTitle(language: language)
            check(!title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "mode group l10n \(group.rawValue)")
            check(!title.hasPrefix("mode.group"), "mode group key leak \(group.rawValue)")
            if language != .en {
                check(title != englishTitle, "mode group pt/es != en \(group.rawValue) \(language.rawValue)")
            }
        }
    }
    for role in ColorToken.TokenRole.allCases {
        for language in AppLanguage.allCases {
            check(!role.localizedName(language).hasPrefix("role."), "role key leak \(role.rawValue)")
        }
    }
}

func testExports() {
    section("Exports")
    let colors = "Color.red, Color.blue"
    for id in 73...100 {
        let snippet = CenturyAnimationExports.snippet(for: id, colorsLiteral: colors)
        check(snippet != nil, "century animation export \(id)")
        check(snippet?.contains("import SwiftUI") == true, "century animation import \(id)")
        check(snippet?.contains("__COLORS__") == false, "century animation placeholder \(id)")
    }
    check(CenturyAnimationExports.snippet(for: 72, colorsLiteral: colors) == nil, "century animation below range")
    check(CenturyAnimationExports.snippet(for: 101, colorsLiteral: colors) == nil, "century animation above range")

    let renewedAnimations: Set<Int> = [2, 3, 5, 7, 8, 10, 11, 13, 15, 16, 17, 18, 19, 21, 22, 23, 26, 28, 29, 30, 31, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 65, 66, 67, 70]
    for id in renewedAnimations {
        let snippet = RenewedAnimationExports.snippet(for: id, colorsLiteral: colors)
        check(snippet?.contains("import SwiftUI") == true, "renewed animation export \(id)")
    }
    check(RenewedAnimationExports.snippet(for: 1, colorsLiteral: colors) == nil, "renewed animation missing id")

    let renewedMicros: Set<Int> = [2, 4, 8, 9, 10, 11, 12, 14, 16, 17, 18, 19, 20, 21, 24, 28, 29, 30, 32, 34, 40, 42, 44, 46, 47, 48, 49, 50, 51, 52, 53, 54, 57, 59, 60, 65, 68, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85]
    for id in renewedMicros {
        let snippet = RenewedMicroExports.snippet(for: id, colorsLiteral: colors)
        check(snippet?.contains("import SwiftUI") == true, "renewed micro export \(id)")
        check(snippet?.contains("__COLORS__") == false, "renewed micro placeholder \(id)")
    }
    check(RenewedMicroExports.snippet(for: 1, colorsLiteral: colors) == nil, "renewed micro missing id")

    for id in 31...100 {
        let snippet = CenturyTransitionExports.snippet(for: id)
        check(snippet != nil && !(snippet?.isEmpty ?? true), "century transition export \(id)")
        check(snippet?.contains(".transition(") == true, "century transition modifier \(id)")
    }
    check(CenturyTransitionExports.snippet(for: 30) == nil, "century transition below range")
    check(CenturyTransitionExports.snippet(for: 101) == nil, "century transition above range")

    let renewedTransitions: Set<Int> = [2, 3, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 24, 25, 26, 27, 29]
    for id in renewedTransitions {
        let snippet = RenewedTransitionExports.snippet(for: id)
        check(snippet?.contains(".transition(") == true, "renewed transition export \(id)")
    }
    check(RenewedTransitionExports.snippet(for: 1) == nil, "renewed transition missing id")

    for id in 102...105 {
        let snippet = RecipeTransitionExports.snippet(for: id)
        check(snippet?.contains("import SwiftUI") == true, "recipe transition export \(id)")
        check(snippet?.contains("accessibilityReduceMotion") == true, "recipe transition reduce motion \(id)")
    }
    check(RecipeTransitionExports.snippet(for: 101) == nil, "recipe transition below range")
    check(RecipeTransitionExports.snippet(for: 106) == nil, "recipe transition above range")

    let project = PaletteProject.defaultStudioPalette
    for preset in PresetPalettes.all {
        let snippet = CodeExportGenerator.generateSwiftUIPaletteSnippet(project: preset.project)
        check(snippet.contains(preset.title), "palette snippet title \(preset.id)")
        check(snippet.components(separatedBy: "static let").count - 1 == 16, "palette snippet colors \(preset.id)")
    }
    for animation in FullScreenAnimationPreset.allPresets {
        let snippet = CodeExportGenerator.generateSwiftUIAnimationSnippet(project: project, animation: animation, speed: 1)
        check(snippet.contains("import SwiftUI"), "animation snippet import \(animation.id)")
        check(!snippet.contains("__COLORS__"), "animation snippet placeholder \(animation.id)")
    }
    for micro in MicroInteractionPreset.allPresets {
        let snippet = CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(project: project, interaction: micro)
        check(snippet.contains("import SwiftUI"), "micro snippet import \(micro.id)")
        check(!snippet.contains("__COLORS__"), "micro snippet placeholder \(micro.id)")
    }
    for style in MapStyleOption.allCases {
        var config = StudioMapConfiguration()
        config.style = style
        let snippet = CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config)
        check(snippet.contains("import MapKit"), "map snippet import \(style.rawValue)")
        check(snippet.contains(".\(style.rawValue)("), "map snippet style \(style.rawValue)")
    }

    let animation = FullScreenAnimationPreset.allPresets[0]
    let micro = MicroInteractionPreset.allPresets[0]
    for format in ExportFormat.allCases {
        let output = CodeExportGenerator.generate(
            project: project,
            format: format,
            selectedAnimation: animation,
            selectedInteraction: micro
        )
        check(!output.isEmpty, "export format \(format.rawValue)")
        check(!format.fileExtension.isEmpty, "export extension \(format.rawValue)")
    }
    let json = CodeExportGenerator.generate(project: project, format: .jsonTokens, selectedAnimation: animation, selectedInteraction: micro)
    let parsed = try? JSONSerialization.jsonObject(with: Data(json.utf8))
    check(parsed is [String: Any], "json export parses")
    if let object = parsed as? [String: Any], let tokens = object["tokens"] as? [String: Any] {
        check(tokens.count == 6, "json export token count")
    } else {
        check(false, "json export tokens shape")
    }
    let css = CodeExportGenerator.generate(project: project, format: .cssVariables, selectedAnimation: animation, selectedInteraction: micro)
    check(css.components(separatedBy: "light-dark(").count - 1 >= 6, "css export light-dark count")
    check(css.contains("--cc-canvas-bg"), "css export background var")
    check(css.contains("--cc-on-primary:"), "css derived on-primary")
    check(css.contains("--cc-primary-hover:"), "css derived primary-hover")
    check(css.contains("--cc-accent-active:"), "css derived accent-active")
    if let object = parsed as? [String: Any], let derived = object["derived"] as? [String: Any] {
        check(derived.count == 9, "json export derived count")
    } else {
        check(false, "json export derived shape")
    }
}

func testTopThreeMath() {
    var state = SmoothValueState(value: 0, velocity: 0, target: 1)
    for _ in 0..<30 {
        state = SmoothValueMath.stepped(state, dt: 1.0 / 60.0)
    }
    check(state.value > 0.5 && state.value < 1.2, "smoothvalue approaches target")
    check(state.velocity != 0, "smoothvalue carries velocity")
    let beforeRetarget = state
    let retargeted = SmoothValueMath.retargeted(state, to: -1)
    check(retargeted.value == beforeRetarget.value, "smoothvalue retarget keeps value")
    check(retargeted.velocity == beforeRetarget.velocity, "smoothvalue retarget keeps velocity")
    check(retargeted.target == -1, "smoothvalue retarget target")
    var settled = retargeted
    for _ in 0..<600 {
        settled = SmoothValueMath.stepped(settled, dt: 1.0 / 60.0)
    }
    check(SmoothValueMath.isSettled(settled), "smoothvalue settles")
    check(settled.value == -1, "smoothvalue settles on target")
    let snapped = SmoothValueMath.snapped(state, to: 0.25)
    check(snapped.value == 0.25 && snapped.velocity == 0, "smoothvalue snapped")
    var deterministicA = SmoothValueState(value: 0, target: 1)
    var deterministicB = SmoothValueState(value: 0, target: 1)
    for _ in 0..<120 {
        deterministicA = SmoothValueMath.stepped(deterministicA, dt: 1.0 / 60.0)
        deterministicB = SmoothValueMath.stepped(deterministicB, dt: 1.0 / 60.0)
    }
    check(deterministicA == deterministicB, "smoothvalue deterministic")
}

func dumpExports(to directory: String) {
    let manager = FileManager.default
    try? manager.createDirectory(atPath: directory, withIntermediateDirectories: true)
    let project = PaletteProject.defaultStudioPalette
    var written = 0
    func write(_ name: String, _ content: String) {
        let path = (directory as NSString).appendingPathComponent(name)
        do {
            try content.write(toFile: path, atomically: true, encoding: .utf8)
            written += 1
        } catch {
            check(false, "dump write \(name)")
        }
    }
    for animation in FullScreenAnimationPreset.allPresets {
        write("animation-\(animation.id).swift", CodeExportGenerator.generateSwiftUIAnimationSnippet(project: project, animation: animation, speed: 1))
    }
    for micro in MicroInteractionPreset.allPresets {
        write("micro-\(micro.id).swift", CodeExportGenerator.generateSwiftUIMicroInteractionSnippet(project: project, interaction: micro))
    }
    for id in 31...100 {
        if let snippet = CenturyTransitionExports.snippet(for: id) {
            write("transition-century-\(id).swift", snippet)
        } else {
            check(false, "dump snippet ausente transition-century-\(id)")
        }
    }
    for id in [2, 3, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 24, 25, 26, 27, 29] {
        if let snippet = RenewedTransitionExports.snippet(for: id) {
            write("transition-renewed-\(id).swift", snippet)
        } else {
            check(false, "dump snippet ausente transition-renewed-\(id)")
        }
    }
    for preset in PresetPalettes.all {
        write("palette-\(preset.id).swift", CodeExportGenerator.generateSwiftUIPaletteSnippet(project: preset.project))
    }
    for style in MapStyleOption.allCases {
        var config = StudioMapConfiguration()
        config.style = style
        write("map-\(style.rawValue).swift", CodeExportGenerator.generateSwiftUIMapKitSnippet(project: project, config: config))
    }
    write("transition-token-match-101.swift", TokenMatchMorphExport.snippet)
    for id in 102...105 {
        if let snippet = RecipeTransitionExports.snippet(for: id) {
            write("transition-recipe-\(id).swift", snippet)
        } else {
            check(false, "dump snippet ausente transition-recipe-\(id)")
        }
    }
    write("format-swiftui.swift", CodeExportGenerator.generate(project: project, format: .swiftUI, selectedAnimation: FullScreenAnimationPreset.allPresets[0], selectedInteraction: MicroInteractionPreset.allPresets[0]))
    write("format-metal.swift", CodeExportGenerator.generate(project: project, format: .metalAndPhysics, selectedAnimation: FullScreenAnimationPreset.allPresets[0], selectedInteraction: MicroInteractionPreset.allPresets[0]))
    let expected = FullScreenAnimationPreset.allPresets.count
        + MicroInteractionPreset.allPresets.count
        + 70 + 18
        + PresetPalettes.all.count
        + MapStyleOption.allCases.count
        + 1 + 4 + 2
    check(written == expected, "dump contagem esperada de snippets written=\(written) expected=\(expected)")
    print("dumped \(written) snippets expected \(expected) to \(directory)")
}

@main
struct Harness {
    static func main() {
        testPerformancePolicy()
        testSeededRandom()
        testIconMath()
        testColorMath()
        testPalettes()
        testWindowChromeTheme()
        testCatalogAndLocalization()
        testExports()
        testTopThreeMath()
        let arguments = CommandLine.arguments
        if let index = arguments.firstIndex(of: "--dump-exports"), index + 1 < arguments.count {
            dumpExports(to: arguments[index + 1])
        }
        print("HARNESS checks=\(checks) failures=\(failures)")
        exit(failures == 0 ? 0 : 1)
    }
}
