//
//  CallToAction.swift
//  LumenDesign
//
//  One rule governs every button: one filled gold shape per screen, and
//  it is the primary act (READ TODAY'S GOSPEL, AMEN, BEGIN). If two
//  appear together, one of them is wrong. Everything quieter is bare
//  gold type (`QuietGoldButton`) or a hairline capsule (`BackCapsule`,
//  `CircleGlyphButton`).
//
//  Ported from Lumen Viae's `CallToAction.swift`: a flat gold pill, a
//  hairline rim and a steady halo. No inner keyline, no top highlight,
//  no rules beside the label: those were tried there and set aside.
//

import SwiftUI

// MARK: - GoldCTAButton

public struct GoldCTAButton: View {

    public enum Fill: Sendable { case solid, outline }
    public enum Prominence: Sendable { case page, inline }
    /// The glyph names the act: play begins something (leads the word),
    /// chevron goes on to a page, check completes something
    public enum Glyph: Sendable { case none, play, chevron, check }

    let title: String
    var fill: Fill
    var prominence: Prominence
    var glyph: Glyph
    var fullWidth: Bool
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    public init(
        _ title: String,
        fill: Fill = .solid,
        prominence: Prominence = .page,
        glyph: Glyph = .none,
        fullWidth: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.fill = fill
        self.prominence = prominence
        self.glyph = glyph
        self.fullWidth = fullWidth
        self.action = action
    }

    public var body: some View {
        Button(action: action) { label }
            .buttonStyle(GoldCTAButtonStyle())
            .accessibilityLabel(title)
    }

    private var label: some View {
        HStack(spacing: prominence == .page ? 10 : 6) {
            if glyph == .play { AppIcon("ph-play-fill", size: 11) }

            Text(title.uppercased())
                .font(AppFonts.labelFont(prominence == .page ? 13 : 11))
                .tracking(prominence == .page ? 2.5 : 2)
                .contentTransition(.opacity)

            switch glyph {
            case .chevron where prominence == .page: AppIcon("ph-caret-right", size: 11)
            case .check: AppIcon("ph-check", size: 11)
            default: EmptyView()
            }
        }
        .foregroundStyle(fill == .solid ? AppColors.background : AppColors.goldLight)
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .padding(.vertical, prominence == .page ? 16 : 10)
        .padding(.horizontal, prominence == .page ? 24 : 18)
        .frame(minHeight: 44)
        .background(surface)
        .overlay(rim)
        .contentShape(Capsule())
        .haloGlow(AppColors.gold, radius: 9, intensity: isEnabled ? (fill == .solid ? 0.3 : 0.14) : 0)
        .opacity(isEnabled ? 1 : 0.35)
        .animation(Motion.settle, value: isEnabled)
    }

    @ViewBuilder
    private var surface: some View {
        switch fill {
        case .solid:
            Capsule().fill(AppColors.goldCTAGradient)
        case .outline:
            Capsule().fill(
                RadialGradient(
                    colors: [AppColors.gold.opacity(0.14), AppColors.gold.opacity(0.04), AppColors.background.opacity(0.5)],
                    center: .top, startRadius: 0, endRadius: 120
                )
            )
        }
    }

    @ViewBuilder
    private var rim: some View {
        switch fill {
        case .solid:   Capsule().strokeBorder(AppColors.goldLight.opacity(0.6), lineWidth: AppLine.hairline)
        case .outline: Capsule().strokeBorder(AppColors.gold.opacity(0.75), lineWidth: 1)
        }
    }
}

// MARK: - QuietGoldButton

/// A secondary act as bare gold capitals: SAVE, SHARE, SEE ALL
public struct QuietGoldButton: View {
    let title: String
    var trailingIcon: String?
    let action: () -> Void

    public init(_ title: String, trailingIcon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.trailingIcon = trailingIcon
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title.uppercased())
                    .font(AppFonts.labelFont(11))
                    .tracking(2)
                if let trailingIcon { AppIcon(trailingIcon, size: 9) }
            }
            .foregroundStyle(AppColors.gold.opacity(0.85))
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(GoldCTAButtonStyle())
        .accessibilityLabel(title)
    }
}

// MARK: - BackCapsule

/// A pushed page's way back: a hairline capsule naming where it goes
/// ("BIBLE", "PRAYERS"), never a bare "<"
public struct BackCapsule: View {
    let title: String
    let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                AppIcon("ph-caret-left", size: 12)
                Text(title.uppercased())
                    .font(AppFonts.labelFont(11))
                    .tracking(2)
            }
            .foregroundStyle(AppColors.gold)
            .padding(.leading, 12)
            .padding(.trailing, 16)
            .frame(height: 44)
            .background(Capsule().fill(AppColors.backgroundDeep.opacity(0.6)))
            .overlay(Capsule().strokeBorder(AppColors.hairline, lineWidth: AppLine.hairline))
            .contentShape(Capsule())
        }
        .buttonStyle(QuietGlyphButtonStyle())
        .accessibilityLabel(String(localized: "Back to \(title)", comment: "Back button; the argument is the page it returns to"))
    }
}

// MARK: - CircleGlyphButton

/// A 44pt hairline disc holding one glyph: search, save, text size
public struct CircleGlyphButton<Label: View>: View {
    let accessibilityLabel: String
    let action: () -> Void
    let glyph: Label

    public init(_ accessibilityLabel: String, action: @escaping () -> Void, @ViewBuilder glyph: () -> Label) {
        self.accessibilityLabel = accessibilityLabel
        self.action = action
        self.glyph = glyph()
    }

    public var body: some View {
        Button(action: action) {
            glyph
                .foregroundStyle(AppColors.gold)
                .frame(width: 44, height: 44)
                .background(Circle().fill(AppColors.backgroundDeep.opacity(0.6)))
                .overlay(Circle().strokeBorder(AppColors.hairline, lineWidth: AppLine.hairline))
                .contentShape(Circle())
        }
        .buttonStyle(QuietGlyphButtonStyle())
        .accessibilityLabel(accessibilityLabel)
    }
}
