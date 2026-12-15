//
//  Typography.swift
//  LumenDesign
//
//  Cinzel: Trajan-style Roman capitals for titles, headlines and small
//  tracked labels. EB Garamond: a warm old-style serif for everything
//  read. Both are bundled (SIL Open Font License, `Resources/Fonts/OFL.txt`)
//  and registered at launch, so the app needs no Info.plist entries.
//
//  Always go through `AppFonts`. Never `Font.custom` at a call site.
//

import SwiftUI
import CoreText
#if canImport(UIKit)
import UIKit
#endif

// MARK: - FontRegistrar

public enum FontRegistrar {

    private static let fontFiles = [
        "Cinzel-Regular",
        "Cinzel-SemiBold",
        "EBGaramond-Regular",
        "EBGaramond-Medium",
        "EBGaramond-SemiBold",
        "EBGaramond-Italic",
        "EBGaramond-MediumItalic"
    ]

    /// The bundled font files this package can find, by name
    public static func fontURL(_ name: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts")
            ?? Bundle.module.url(forResource: name, withExtension: "ttf")
    }

    /// Every face the app uses
    public static var faces: [String] { fontFiles }

    /// Call once at launch, in the App's init. Re-registration is harmless.
    public static func registerBundledFonts() {
        for name in fontFiles {
            guard let url = fontURL(name) else {
                #if DEBUG
                print("FontRegistrar: missing font resource \(name).ttf")
                #endif
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

// MARK: - Largest text

extension DynamicTypeSize {
    /// The largest the app's text grows with the phone's Larger Text.
    /// Apply at the root: `.dynamicTypeSize(...DynamicTypeSize.appMaximum)`,
    /// and again on the content of every `.sheet` and `.fullScreenCover`,
    /// which take their size from the phone rather than the presenter.
    /// Lumen Viae learned that past `.xLarge` the Cinzel titles break
    /// mid-word.
    public static let appMaximum: DynamicTypeSize = .xLarge

    /// The readers (Scripture, a book, a prayer) may follow the phone one
    /// step further, into the first accessibility size.
    public static let readerMaximum: DynamicTypeSize = .accessibility1
}

// MARK: - AppFonts

/// The type scale. Sizes come from `design/tokens.json`; use the named
/// styles in `TextStyle` where one fits.
public enum AppFonts {

    /// Cinzel Regular: hero and page titles
    public static func titleFont(_ size: CGFloat) -> Font { .custom("Cinzel-Regular", size: size) }

    /// Cinzel SemiBold: headlines, a row's name
    public static func headlineFont(_ size: CGFloat) -> Font { .custom("Cinzel-SemiBold", size: size) }

    /// Cinzel: small tracked capitals ("TODAY'S READINGS"). Pair with
    /// `.tracking(2.5)` and uppercase the string.
    public static func labelFont(_ size: CGFloat) -> Font { .custom("Cinzel-Regular", size: size) }

    /// EB Garamond Medium: body text (Medium holds its weight on a dark ground)
    public static func bodyFont(_ size: CGFloat) -> Font { .custom("EBGaramond-Medium", size: size) }

    /// EB Garamond Regular: long reading (Scripture, a book, a prayer)
    public static func readingFont(_ size: CGFloat) -> Font { .custom("EBGaramond-Regular", size: size) }

    /// EB Garamond SemiBold: emphasis inside body text
    public static func semiboldBodyFont(_ size: CGFloat) -> Font { .custom("EBGaramond-SemiBold", size: size) }

    /// EB Garamond Medium Italic: the one italic line under a title, a reference
    public static func italicFont(_ size: CGFloat) -> Font { .custom("EBGaramond-MediumItalic", size: size) }

    /// EB Garamond Italic: long italic passages, the Latin beside the English
    public static func readingItalicFont(_ size: CGFloat) -> Font { .custom("EBGaramond-Italic", size: size) }

    #if canImport(UIKit)
    /// `bodyFont` for a SwiftUIX piece that takes a UIKit font
    /// (`CocoaTextField`). Pass a `@ScaledMetric` size: a UIFont does not
    /// grow with the phone's text by itself.
    public static func bodyUIFont(_ size: CGFloat) -> UIFont? { UIFont(name: "EBGaramond-Medium", size: size) }
    #endif
}

// MARK: - Named styles

/// The tokens' type styles, as view modifiers: `.textStyle(.title)`.
/// At most four sizes on a screen; nothing under 13pt but the kicker.
public enum TextStyle {
    case titleLarge   // Cinzel 34
    case title        // Cinzel 24 (26 on a page header)
    case headline     // Cinzel SemiBold 19
    case kicker       // Cinzel 10, tracked 2.5, uppercase, gold
    case reading      // EB Garamond 18, leading 28
    case body         // EB Garamond Medium 16, leading 25
    case italicLine   // EB Garamond Medium Italic 15
    case caption      // EB Garamond Medium 13
}

private struct TextStyleModifier: ViewModifier {
    let style: TextStyle

    func body(content: Content) -> some View {
        switch style {
        case .titleLarge:
            content.font(AppFonts.titleFont(34)).tracking(0.5).foregroundStyle(AppColors.cream)
        case .title:
            content.font(AppFonts.titleFont(24)).tracking(0.5).foregroundStyle(AppColors.cream)
        case .headline:
            content.font(AppFonts.headlineFont(19)).foregroundStyle(AppColors.cream)
        case .kicker:
            content.font(AppFonts.labelFont(10)).tracking(2.5).textCase(.uppercase).foregroundStyle(AppColors.gold)
        case .reading:
            content.font(AppFonts.readingFont(18)).lineSpacing(ReadingTypography.lineSpacing(for: 18)).foregroundStyle(AppColors.cream)
        case .body:
            content.font(AppFonts.bodyFont(16)).lineSpacing(5).foregroundStyle(AppColors.cream)
        case .italicLine:
            content.font(AppFonts.italicFont(15)).foregroundStyle(AppColors.textSecondary)
        case .caption:
            content.font(AppFonts.bodyFont(13)).foregroundStyle(AppColors.textSecondary)
        }
    }
}

extension View {
    public func textStyle(_ style: TextStyle) -> some View {
        modifier(TextStyleModifier(style: style))
    }
}

// MARK: - Reading leading

/// Long-form reading takes its spacing from the font size, so it scales
/// with the reader's own Aa setting. Values from Lumen Viae's `ReadingText`.
public enum ReadingTypography {
    public static func lineSpacing(for size: CGFloat) -> CGFloat { (size * 0.55).rounded() }
    public static func quoteLineSpacing(for size: CGFloat) -> CGFloat { (size * 0.28).rounded() }
    public static func paragraphSpacing(for size: CGFloat) -> CGFloat { (size * 0.95).rounded() }
    public static func verseSpacing(for size: CGFloat) -> CGFloat { (size * 0.55).rounded() }
    public static func stanzaSpacing(for size: CGFloat) -> CGFloat { (size * 1.2).rounded() }
}
