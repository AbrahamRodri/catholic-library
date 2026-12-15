//
//  Previews.swift
//  LumenDesign
//
//  A gallery of the components on the Candlelit ground, for Xcode's canvas.
//

import SwiftUI

private struct Gallery: View {
        @State private var filter = "All"
        @State private var search = ""

        init() { FontRegistrar.registerBundledFonts() }

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PageHeader(kicker: "Tuesday · 15 December", title: "Third Week of Advent")
                    VestmentLine(.violet, text: "Feria · violet")
                    QuoteCard(
                        kicker: "Verse for today",
                        text: "And the light shineth in darkness, and the darkness did not comprehend it.",
                        reference: "John 1:5"
                    )
                    #if os(iOS)
                    LumenSearchField("Search the library", text: $search)
                    #endif
                    ChoicePill(["All", "Saved", "Recent"], selection: $filter) { $0 }
                    VStack(spacing: 0) {
                        LedgerRow(lead: "I", title: "Holy Scripture", line: "Douay-Rheims beside the Latin Vulgate")
                        LedgerRow(lead: "II", title: "The Catechisms", line: "Trent, Baltimore, St. Pius X", showsRule: false)
                    }
                    OrnamentDivider().frame(width: 200).frame(maxWidth: .infinity)
                    VerseBlock(
                        number: 1,
                        english: "In the beginning was the Word, and the Word was with God, and the Word was God.",
                        latin: "In principio erat Verbum, et Verbum erat apud Deum, et Deus erat Verbum."
                    )
                    GoldCTAButton("Read today's Gospel") {}
                    QuietGoldButton("Save", trailingIcon: "ph-bookmark-simple") {}
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 40)
            }
            .pageGround()
        }
}

#Preview("Gallery") {
    Gallery()
}
