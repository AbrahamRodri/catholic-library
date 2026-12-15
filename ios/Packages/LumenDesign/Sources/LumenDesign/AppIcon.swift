//
//  AppIcon.swift
//  LumenDesign
//
//  Draws a template icon from `Resources/Icons.xcassets`. Tint it with
//  `.foregroundStyle` like an SF Symbol.
//
//  Families (same rules as Lumen Viae):
//  - `ph-*`  Phosphor Light (MIT): chrome only. Carets, close, search,
//            check, play, bookmark, books (the Library tab). Vendored:
//            the nine in the catalog.
//  - `ch-*`  Christicons, `lv-*` drawn for Lumen Viae: devotional glyphs
//            at a 1.5 stroke on a 24 grid. None vendored yet; copy a
//            glyph from lumenviae-app's `Assets.xcassets/Icons` when a
//            door needs it. One glyph per door, everywhere it appears.
//
//  Never an SF Symbol for a devotion or a door, and never a sparkle,
//  sun, moon, rating star, prize medal, avatar or chat bubble.
//

import SwiftUI

public struct AppIcon: View {

    public let name: String
    public var size: CGFloat

    public init(_ name: String, size: CGFloat = 20) {
        self.name = name
        self.size = size
    }

    public var body: some View {
        // Decorative: every glyph sits inside a control with its own
        // label, or beside the words it decorates
        Image(decorative: name, bundle: .module)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }
}
