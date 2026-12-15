//
//  SheetChrome.swift
//  LumenDesign
//
//  Every sheet is set in one grammar (Lumen Viae's `SheetChrome.swift`):
//
//  - `.sheetGround()`: the page gradient, the system drag indicator
//    (never a hand-drawn grabber), the deep ground behind it, and the
//    app's text-size cap
//  - `SheetHeader`: a small gold kicker (where or when) over the Cinzel
//    title (what)
//  - ruled `SheetRow`s: glyph, name, italic line, and a caret, a check or
//    a small tracked state at the trailing edge. The chosen row is lit
//    on a faint wash of gold. No filled card around the rows.
//  - header acts are words (DONE, CLOSE), never an x in a disc
//
//  Tappable rows are wrapped by the caller:
//  `Button { ... } label: { SheetRow(...) }.buttonStyle(SacredCardButtonStyle())`
//

import SwiftUI

public enum SheetMetrics {
    public static let gutter: CGFloat = 24
    public static let headerTop: CGFloat = 34
    public static let headerBottom: CGFloat = 16
    public static let rowMinHeight: CGFloat = 52
}

extension View {
    /// Put on the content of every `.sheet`, beside its detents
    public func sheetGround() -> some View {
        background(AppColors.appGradient.ignoresSafeArea())
            .presentationDragIndicator(.visible)
            .presentationBackground(AppColors.backgroundDeep)
            .dynamicTypeSize(...DynamicTypeSize.appMaximum)
    }
}

public struct SheetHeader<Trailing: View>: View {
    let kicker: String?
    let title: String
    let lead: String?
    let trailing: Trailing

    public init(kicker: String? = nil, title: String, lead: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.kicker = kicker
        self.title = title
        self.lead = lead
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                VStack(alignment: .leading, spacing: 6) {
                    if let kicker {
                        Text(kicker.uppercased())
                            .font(AppFonts.labelFont(9))
                            .tracking(2.5)
                            .foregroundStyle(AppColors.gold)
                    }
                    Text(title)
                        .font(AppFonts.headlineFont(22))
                        .foregroundStyle(AppColors.cream)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                if let lead {
                    Text(lead)
                        .font(AppFonts.italicFont(14))
                        .foregroundStyle(AppColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            trailing
        }
        .padding(.horizontal, SheetMetrics.gutter)
        .padding(.top, SheetMetrics.headerTop)
        .padding(.bottom, SheetMetrics.headerBottom)
    }
}

extension SheetHeader where Trailing == EmptyView {
    public init(kicker: String? = nil, title: String, lead: String? = nil) {
        self.init(kicker: kicker, title: title, lead: lead) { EmptyView() }
    }
}

/// DONE, CLOSE, CANCEL in a sheet's header
public struct SheetHeaderAction: View {
    let title: String
    let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(AppFonts.labelFont(10))
                .tracking(2)
                .foregroundStyle(AppColors.gold)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(QuietGlyphButtonStyle())
        .offset(y: -15)
        .accessibilityLabel(title)
    }
}

public enum SheetRowAccessory: Equatable, Sendable {
    case none
    case caret
    case check
    case label(String)
}

public struct SheetRow: View {
    let title: String
    let detail: String?
    let icon: String?
    let accessory: SheetRowAccessory
    let isLit: Bool
    let showsDivider: Bool

    public init(
        _ title: String,
        detail: String? = nil,
        icon: String? = nil,
        accessory: SheetRowAccessory = .caret,
        isLit: Bool = false,
        showsDivider: Bool = true
    ) {
        self.title = title
        self.detail = detail
        self.icon = icon
        self.accessory = accessory
        self.isLit = isLit
        self.showsDivider = showsDivider
    }

    public var body: some View {
        HStack(spacing: 14) {
            if let icon {
                AppIcon(icon, size: 16)
                    .foregroundStyle(isLit ? AppColors.goldLight : AppColors.gold.opacity(0.6))
                    .frame(width: 22)
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppFonts.bodyFont(16))
                    .foregroundStyle(isLit ? AppColors.goldLight : AppColors.cream)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail, !detail.isEmpty {
                    Text(detail)
                        .font(AppFonts.italicFont(13))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            accessoryView
        }
        .padding(.horizontal, SheetMetrics.gutter)
        .padding(.vertical, 11)
        .frame(minHeight: SheetMetrics.rowMinHeight)
        .background(isLit ? AppColors.gold.opacity(0.07) : Color.clear)
        .overlay(alignment: .bottom) {
            if showsDivider { SheetRule() }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var accessoryView: some View {
        switch accessory {
        case .none:
            EmptyView()
        case .caret:
            AppIcon("ph-caret-right", size: 10)
                .foregroundStyle(AppColors.gold.opacity(0.4))
                .accessibilityHidden(true)
        case .check:
            AppIcon("ph-check", size: 13)
                .foregroundStyle(AppColors.goldLight)
        case .label(let text):
            Text(text.uppercased())
                .font(AppFonts.labelFont(8))
                .tracking(1.5)
                .foregroundStyle(AppColors.goldLight)
                .lineLimit(1)
                .fixedSize()
        }
    }
}

public struct SheetRule: View {
    public init() {}
    public var body: some View {
        Rectangle()
            .fill(AppColors.gold.opacity(0.1))
            .frame(height: AppLine.hairline)
            .padding(.horizontal, SheetMetrics.gutter)
    }
}

/// A group's name inside a sheet: TEXT SIZE, LANGUAGE
public struct SheetSectionLabel: View {
    let text: String
    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text.uppercased())
            .font(AppFonts.labelFont(9))
            .tracking(2.5)
            .foregroundStyle(AppColors.gold.opacity(0.75))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, SheetMetrics.gutter)
            .padding(.top, 20)
            .padding(.bottom, 8)
            .accessibilityAddTraits(.isHeader)
    }
}

/// An italic line saying what the choices above it do
public struct SheetNote: View {
    let text: String
    public init(_ text: String) { self.text = text }

    public var body: some View {
        Text(text)
            .font(AppFonts.italicFont(13))
            .foregroundStyle(AppColors.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, SheetMetrics.gutter)
            .padding(.vertical, 14)
    }
}
