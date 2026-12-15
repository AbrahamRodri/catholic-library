//
//  Motion.swift
//  LumenDesign
//
//  The named motions, from Lumen Viae's `Motion.swift`. Anything that
//  recurs (a press, a crossfade, a sheet's content arriving) takes one of
//  these. Springs settle: damping 0.74 or more, so they barely
//  overshoot. Nothing a person uses to read or pray bounces.
//

import SwiftUI

public enum Motion {
    /// Content arriving: a panel, a tray
    public static let panel = Animation.spring(response: 0.42, dampingFraction: 0.86)
    /// A press or a toggle landing
    public static let settle = Animation.spring(response: 0.32, dampingFraction: 0.8)
    /// Content changing in place
    public static let crossfade = Animation.easeInOut(duration: 0.28)
    /// Chrome showing or hiding
    public static let chrome = Animation.easeInOut(duration: 0.35)
    /// A choice pill's lit segment moving
    public static let choice = ease(0.25)
    /// Words changing (a verse, a line)
    public static let words = Animation.easeOut(duration: 0.3)
    /// A page put down and taken up in place (a chapter turning)
    public static let pageFadeOut = Animation.easeIn(duration: 0.14)
    public static let pageFadeIn = Animation.easeOut(duration: 0.24)
    public static let pageFadeGap: Duration = .milliseconds(150)

    public static func ease(_ duration: Double) -> Animation {
        .timingCurve(0, 0, 0.58, 1, duration: duration)
    }

    public static func travel(_ duration: Double) -> Animation {
        .timingCurve(0.42, 0, 0.58, 1, duration: duration)
    }
}

// MARK: - Press styles (one beat everywhere)

/// A tappable card or row: a quiet settle, no bounce. The whole label
/// is the target.
public struct SacredCardButtonStyle: ButtonStyle {
    public var scales: Bool
    public init(scales: Bool = true) { self.scales = scales }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .scaleEffect(scales && configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
    }
}

/// The gold act and quiet gold text buttons
public struct GoldCTAButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
    }
}

/// A bare glyph: a header's search glass, a month arrow
public struct QuietGlyphButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
    }
}

// MARK: - Halo

extension View {
    /// The steady glow around the gold act
    public func haloGlow(_ color: Color, radius: CGFloat = 10, intensity: Double = 0.5) -> some View {
        self
            .shadow(color: color.opacity(intensity * 0.7), radius: radius)
            .shadow(color: color.opacity(intensity * 0.35), radius: radius * 2.2)
    }
}
