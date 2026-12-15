//
//  Shared.swift
//  Catholic Library
//
//  Small pieces the app's screens share: the pushed-page top bar, the
//  loading and "needs a connection" states, and Roman numerals.
//

import SwiftUI
import LumenDesign

/// A pushed page's top: a `BackCapsule` naming where it goes
struct BackBar<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: 12) {
            BackCapsule(title) { dismiss() }
            Spacer(minLength: 0)
            trailing()
        }
    }
}

extension BackBar where Trailing == EmptyView {
    init(_ title: String) {
        self.title = title
        self.trailing = { EmptyView() }
    }
}

/// Loading, or what went wrong in plain words with a way to try again
struct LoadState: View {
    let error: Error?
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            if let error {
                Text(error.localizedDescription)
                    .textStyle(.italicLine)
                    .multilineTextAlignment(.center)
                QuietGoldButton("Try again", action: retry)
            } else {
                ProgressView()
                    .tint(AppColors.gold)
                    .accessibilityLabel("Loading")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

/// A quiet note on an empty page
struct EmptyNote: View {
    let text: String

    var body: some View {
        Text(text)
            .textStyle(.italicLine)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
    }
}

enum Roman {
    static func numeral(_ value: Int) -> String {
        guard value > 0 else { return "" }
        let table: [(Int, String)] = [(1000, "M"), (900, "CM"), (500, "D"), (400, "CD"), (100, "C"), (90, "XC"),
                                      (50, "L"), (40, "XL"), (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")]
        var rest = value
        var out = ""
        for (n, s) in table {
            while rest >= n { out += s; rest -= n }
        }
        return out
    }
}

extension View {
    /// The house page: gutters 24, the system navigation bar hidden
    func housePage() -> some View {
        self
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
    }
}
