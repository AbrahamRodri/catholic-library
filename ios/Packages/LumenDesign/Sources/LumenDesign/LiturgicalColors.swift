//
//  LiturgicalColors.swift
//  LumenDesign
//
//  Colours that belong to a thing rather than to the page are the same
//  in every theme, and are written here once, by name. Values match
//  Lumen Viae's `FixedColors.swift` and `Rubric`.
//

import SwiftUI

/// The colour of the day's vestments. Shown only as a small dot beside a
/// day, never as a field of colour, so it never competes with the gold.
public enum Vestment: String, CaseIterable, Sendable {
    case white, red, green, violet, rose, black

    public var swatch: Color {
        switch self {
        case .white:  return Color(hex: "EDE7D6")
        case .red:    return Color(hex: "A0473F")
        case .green:  return Color(hex: "4E6B4A")
        case .violet: return Color(hex: "6B5480")
        case .rose:   return Color(hex: "C98A97")
        case .black:  return Color(hex: "54545F")
        }
    }

    public var displayName: String {
        switch self {
        case .white:  return String(localized: "white", comment: "Calendar: vestment colour")
        case .red:    return String(localized: "red", comment: "Calendar: vestment colour")
        case .green:  return String(localized: "green", comment: "Calendar: vestment colour")
        case .violet: return String(localized: "violet", comment: "Calendar: vestment colour")
        case .rose:   return String(localized: "rose", comment: "Calendar: vestment colour")
        case .black:  return String(localized: "black", comment: "Calendar: vestment colour")
        }
    }
}

/// The red a printed missal sets its rubrics and marks in.
public enum Rubric {
    /// The marks V/R and the cross, a score's initial. Glyphs only:
    /// about 3:1 on the page, too faint for words.
    public static let red = Color(hex: "A0473F")

    /// A rubric as words: a direction, "[Let us pray.]". 4.6:1 or more
    /// on every theme's page and card.
    public static let text = Color(hex: "D07A6E")
}

/// Our Lady's blue, fixed in every theme (a book's cloth, her tiles)
public enum MarianBlue {
    public static let color = Color(hex: "2E3D66")
}
