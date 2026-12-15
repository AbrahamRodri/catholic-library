//
//  PageComponents.swift
//  LumenDesign
//
//  The pieces every page in the design canvas is built from: the page
//  ground, the page header, ruled ledger rows, the choice pill, the
//  ornament divider, a vestment dot and a verse block.
//

import SwiftUI

// MARK: - Page ground

extension View {
    /// Every page sits on the theme gradient, edge to edge
    public func pageGround() -> some View {
        background(AppColors.appGradient.ignoresSafeArea())
    }
}

// MARK: - PageHeader

/// A gold kicker (where or when) over a Cinzel title (what), and an
/// optional italic line. "TUESDAY · 15 DECEMBER" over "Third Week of Advent".
public struct PageHeader: View {
    let kicker: String?
    let title: String
    let line: String?
    var alignment: HorizontalAlignment

    public init(kicker: String? = nil, title: String, line: String? = nil, alignment: HorizontalAlignment = .leading) {
        self.kicker = kicker
        self.title = title
        self.line = line
        self.alignment = alignment
    }

    public var body: some View {
        VStack(alignment: alignment, spacing: 6) {
            if let kicker { Text(kicker).textStyle(.kicker) }
            Text(title)
                .font(AppFonts.titleFont(26))
                .tracking(0.5)
                .foregroundStyle(AppColors.cream)
                .multilineTextAlignment(alignment == .center ? .center : .leading)
                .accessibilityAddTraits(.isHeader)
            if let line { Text(line).textStyle(.italicLine) }
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
    }
}

// MARK: - LedgerRow

/// A row in a ruled ledger on the bare page: an optional lead (a Roman
/// numeral, a day), a small kicker, a Cinzel name, an italic line and a
/// caret. Rules between rows, never a filled card.
public struct LedgerRow: View {
    let lead: String?
    let kicker: String?
    let title: String
    let line: String?
    let showsRule: Bool

    public init(lead: String? = nil, kicker: String? = nil, title: String, line: String? = nil, showsRule: Bool = true) {
        self.lead = lead
        self.kicker = kicker
        self.title = title
        self.line = line
        self.showsRule = showsRule
    }

    public var body: some View {
        HStack(spacing: 14) {
            if let lead {
                Text(lead)
                    .font(AppFonts.titleFont(13))
                    .foregroundStyle(AppColors.gold)
                    .frame(width: 34)
            }
            VStack(alignment: .leading, spacing: 2) {
                if let kicker {
                    Text(kicker.uppercased())
                        .font(AppFonts.labelFont(9))
                        .tracking(2.5)
                        .foregroundStyle(AppColors.gold)
                }
                Text(title)
                    .font(AppFonts.headlineFont(16))
                    .foregroundStyle(AppColors.cream)
                if let line {
                    Text(line)
                        .font(AppFonts.italicFont(14))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            AppIcon("ph-caret-right", size: 12)
                .foregroundStyle(AppColors.textSecondary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) {
            if showsRule {
                Rectangle().fill(AppColors.rule).frame(height: AppLine.hairline)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

// MARK: - ChoicePill

/// A hairline capsule of two or three segments (ALL | SAVED | RECENT,
/// TRADITIONAL | MODERN). The chosen one sits on `cardElevated` in gold light.
public struct ChoicePill<Option: Hashable>: View {
    let options: [Option]
    let label: (Option) -> String
    @Binding var selection: Option

    public init(_ options: [Option], selection: Binding<Option>, label: @escaping (Option) -> String) {
        self.options = options
        self._selection = selection
        self.label = label
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let chosen = option == selection
                Button {
                    withAnimation(Motion.choice) { selection = option }
                } label: {
                    Text(label(option).uppercased())
                        .font(AppFonts.labelFont(11))
                        .tracking(2)
                        .foregroundStyle(chosen ? AppColors.goldLight : AppColors.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(Capsule().fill(chosen ? AppColors.cardElevated : .clear))
                }
                .buttonStyle(SacredCardButtonStyle())
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
        .padding(3)
        .overlay(Capsule().strokeBorder(AppColors.hairline, lineWidth: AppLine.hairline))
    }
}

// MARK: - OrnamentDivider

/// Fading gold rules with a diamond stud and, by default, a small cross.
/// An ornament, never a control.
public struct OrnamentDivider: View {
    var showsCross: Bool
    var lineOpacity: Double

    public init(showsCross: Bool = true, lineOpacity: Double = 0.55) {
        self.showsCross = showsCross
        self.lineOpacity = lineOpacity
    }

    public var body: some View {
        HStack(spacing: 10) {
            fadingLine(leading: true)
            diamond
            if showsCross {
                LatinCross().fill(AppColors.gold.opacity(0.85)).frame(width: 9, height: 13)
                diamond
            }
            fadingLine(leading: false)
        }
        .accessibilityHidden(true)
    }

    private var diamond: some View {
        Rectangle()
            .fill(AppColors.gold.opacity(0.8))
            .frame(width: 5, height: 5)
            .rotationEffect(.degrees(45))
    }

    private func fadingLine(leading: Bool) -> some View {
        LinearGradient(
            colors: leading
                ? [AppColors.gold.opacity(0), AppColors.gold.opacity(lineOpacity)]
                : [AppColors.gold.opacity(lineOpacity), AppColors.gold.opacity(0)],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(height: 1)
    }
}

/// A plain Latin cross, its crossbar a third of the way down
public struct LatinCross: Shape {
    public init() {}
    public func path(in rect: CGRect) -> Path {
        let bar = rect.width * 0.28
        var path = Path()
        path.addRect(CGRect(x: rect.midX - bar / 2, y: rect.minY, width: bar, height: rect.height))
        path.addRect(CGRect(x: rect.minX, y: rect.minY + rect.height * 0.3 - bar / 2, width: rect.width, height: bar))
        return path
    }
}

// MARK: - VestmentDot

/// "Feria · violet": the day's colour as a small dot before an italic line
public struct VestmentLine: View {
    let vestment: Vestment
    let text: String

    public init(_ vestment: Vestment, text: String) {
        self.vestment = vestment
        self.text = text
    }

    public var body: some View {
        HStack(spacing: 8) {
            Circle().fill(vestment.swatch).frame(width: 8, height: 8).accessibilityHidden(true)
            Text(text).textStyle(.italicLine)
        }
    }
}

// MARK: - VerseBlock

/// A verse of Scripture with the Latin beneath it: the verse number in
/// small gold Cinzel, the English in the reading face, the Vulgate in
/// italic `accentSoft`. Either language may be hidden by the reader.
public struct VerseBlock: View {
    let number: Int
    let english: String?
    let latin: String?
    var size: CGFloat

    public init(number: Int, english: String?, latin: String?, size: CGFloat = 17) {
        self.number = number
        self.english = english
        self.latin = latin
        self.size = size
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)")
                .font(AppFonts.labelFont(11))
                .foregroundStyle(AppColors.gold)
                .frame(width: 14, alignment: .leading)
                .accessibilityLabel(String(localized: "Verse \(number)", comment: "VoiceOver: a verse number"))
            VStack(alignment: .leading, spacing: 3) {
                if let english {
                    Text(english)
                        .font(AppFonts.readingFont(size))
                        .lineSpacing(ReadingTypography.verseSpacing(for: size))
                        .foregroundStyle(AppColors.cream)
                }
                if let latin {
                    Text(latin)
                        .font(AppFonts.readingItalicFont(size - 2))
                        .foregroundStyle(AppColors.accentSoft)
                        .environment(\.locale, Locale(identifier: "la"))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - QuoteCard

/// "Verse for today": the one place a hairline card is used on Today.
/// Centred italic over a faint gold glow, the reference beneath.
public struct QuoteCard: View {
    let kicker: String
    let text: String
    let reference: String

    public init(kicker: String, text: String, reference: String) {
        self.kicker = kicker
        self.text = text
        self.reference = reference
    }

    public var body: some View {
        VStack(spacing: 10) {
            Text(kicker).textStyle(.kicker)
            Text(text)
                .font(AppFonts.italicFont(18))
                .lineSpacing(6)
                .multilineTextAlignment(.center)
                .foregroundStyle(AppColors.cream)
            Text(reference)
                .font(AppFonts.bodyFont(14))
                .foregroundStyle(AppColors.accentSoft)
        }
        .padding(.vertical, 22)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(RadialGradient(
                    colors: [AppColors.gold.opacity(0.10), AppColors.quoteBackground.opacity(0.6), .clear],
                    center: .top, startRadius: 0, endRadius: 260
                ))
        )
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(AppColors.hairline, lineWidth: AppLine.hairline))
        .accessibilityElement(children: .combine)
    }
}
