//
//  Theme.swift
//  LumenDesign
//
//  The three palettes, copied value for value from Lumen Viae
//  (lumenviae-app `DesignSystem/Theme.swift`), and the live theme switch.
//
//  Every colour in the app flows through `AppColors`, which reads the
//  active `AppTheme` from `ThemeManager`. `ThemeManager` is @Observable
//  and the accessors are read inside view bodies, so changing the theme
//  redraws the whole app at once.
//
//  All three themes are dark. There is no light theme: set
//  `UIUserInterfaceStyle` to Dark in the app's Info.plist so the system's
//  own chrome (status bar, keyboards, alerts) is dark too.
//

import SwiftUI
import Observation
#if canImport(UIKit)
import UIKit
#endif

// MARK: - ThemePalette

/// The full colour vocabulary of one theme.
public struct ThemePalette: Sendable {
    /// Every page's ground
    public let background: Color
    /// The deep end of the page gradient; a sheet's ground
    public let backgroundDeep: Color
    /// A filled card, where a section is allowed one
    public let card: Color
    /// A surface raised above a card: the chosen segment of a choice pill
    public let cardElevated: Color
    /// A quotation block's ground
    public let quote: Color
    /// The one accent
    public let gold: Color
    /// Emphasis gold: a lit row, the bright end of the gold act
    public let goldLight: Color
    /// All reading text
    public let cream: Color
    /// The line under a title, captions (never under 13pt)
    public let textSecondary: Color
    /// The quiet accent: Latin beside English, links, small marks
    public let accentSoft: Color
}

// MARK: - AppTheme

public enum AppTheme: String, CaseIterable, Identifiable, Sendable {
    case candlelit
    case marianBlue
    case midnight

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .candlelit:  return String(localized: "Candlelit", comment: "Settings, Appearance: the name of a colour theme")
        case .marianBlue: return String(localized: "Marian Blue", comment: "Settings, Appearance: the name of a colour theme")
        case .midnight:   return String(localized: "Midnight", comment: "Settings, Appearance: the name of a colour theme")
        }
    }

    /// The one line under the theme's name in the picker
    public var detail: String {
        switch self {
        case .candlelit:  return String(localized: "A dark chapel lit by warm gold", comment: "Settings, Appearance: the line under a colour theme")
        case .marianBlue: return String(localized: "Deep blue, the color of Mary", comment: "Settings, Appearance: the line under a colour theme")
        case .midnight:   return String(localized: "Dark navy, quiet and plain", comment: "Settings, Appearance: the line under a colour theme")
        }
    }

    /// Stored, not rebuilt: every colour read reaches through here
    public var palette: ThemePalette {
        switch self {
        case .candlelit:  return Self.candlelitPalette
        case .marianBlue: return Self.marianBluePalette
        case .midnight:   return Self.midnightPalette
        }
    }

    private static let candlelitPalette = ThemePalette(
        background:     Color(hex: "0A0A15"),
        backgroundDeep: Color(hex: "050509"),
        card:           Color(hex: "151521"),
        cardElevated:   Color(hex: "1E1E2E"),
        quote:          Color(hex: "17172A"),
        gold:           Color(hex: "E3BC5B"),
        goldLight:      Color(hex: "F3D89A"),
        cream:          Color(hex: "F6F1E4"),
        textSecondary:  Color(hex: "8B8BA5"),
        accentSoft:     Color(hex: "C9B98F")
    )

    private static let marianBluePalette = ThemePalette(
        background:     Color(hex: "0D1730"),
        backgroundDeep: Color(hex: "070E1F"),
        card:           Color(hex: "17284E"),
        cardElevated:   Color(hex: "1E3260"),
        quote:          Color(hex: "14213F"),
        gold:           Color(hex: "D9B84A"),
        goldLight:      Color(hex: "E9CC6E"),
        cream:          Color(hex: "F4EFE2"),
        textSecondary:  Color(hex: "93A5C8"),
        accentSoft:     Color(hex: "8FA9D8")
    )

    private static let midnightPalette = ThemePalette(
        background:     Color(hex: "131324"),
        backgroundDeep: Color(hex: "0B0B16"),
        card:           Color(hex: "1F1F38"),
        cardElevated:   Color(hex: "29294A"),
        quote:          Color(hex: "232340"),
        gold:           Color(hex: "D4AF37"),
        goldLight:      Color(hex: "E8C547"),
        cream:          Color(hex: "F5F0E1"),
        textSecondary:  Color(hex: "9C9CB5"),
        accentSoft:     Color(hex: "ABABD6")
    )
}

// MARK: - ThemeManager

/// Holds the active theme and keeps it across launches. New installs
/// open on Candlelit.
@Observable
public final class ThemeManager {

    public static let shared = ThemeManager()

    private static let storageKey = "userSettings.appTheme"

    public var current: AppTheme {
        didSet { UserDefaults.standard.set(current.rawValue, forKey: Self.storageKey) }
    }

    private init() {
        let stored = UserDefaults.standard.string(forKey: Self.storageKey) ?? ""
        current = AppTheme(rawValue: stored) ?? .candlelit
    }
}

// MARK: - AppLine

public enum AppLine {
    /// A hairline: two device pixels, whatever the screen's scale. Never
    /// write `lineWidth: 0.5`: half a point on a 3x screen straddles two
    /// pixel rows and swells at a rounded corner.
    public static var hairline: CGFloat {
        #if canImport(UIKit)
        return 2 / max(UITraitCollection.current.displayScale, 1)
        #else
        return 1
        #endif
    }
}

// MARK: - AppColors

/// Theme-aware colours. The only way the app names a colour.
public enum AppColors {

    private static var palette: ThemePalette { ThemeManager.shared.current.palette }

    public static var background: Color { palette.background }
    public static var backgroundDeep: Color { palette.backgroundDeep }
    public static var cardBackground: Color { palette.card }
    public static var cardElevated: Color { palette.cardElevated }
    public static var quoteBackground: Color { palette.quote }
    public static var gold: Color { palette.gold }
    public static var goldLight: Color { palette.goldLight }
    public static var cream: Color { palette.cream }
    public static var textSecondary: Color { palette.textSecondary }
    public static var accentSoft: Color { palette.accentSoft }

    /// Pure white, the same in every theme
    public static let textPrimary = Color.white

    /// A card's gold edge (gold at 0.3). Decorative, never a control's border
    public static var hairline: Color { palette.gold.opacity(0.3) }

    /// The rule between ledger rows (gold at 0.16)
    public static var rule: Color { palette.gold.opacity(0.16) }

    /// Every page's ground: deep, then the background, then deep again
    public static var appGradient: LinearGradient {
        LinearGradient(
            colors: [palette.backgroundDeep, palette.background, palette.backgroundDeep],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// The gold sheen for filled beads and flames
    public static var goldGradient: LinearGradient {
        LinearGradient(colors: [palette.goldLight, palette.gold], startPoint: .top, endPoint: .bottom)
    }

    /// The plate the one gold act is struck from: horizontal, so a wide
    /// pill reads as one flat plate of gold
    public static var goldCTAGradient: LinearGradient {
        LinearGradient(colors: [palette.gold, palette.goldLight], startPoint: .leading, endPoint: .trailing)
    }
}
