//
//  SavedView.swift
//  Catholic Library
//
//  Where you left off, and your bookmarks. Each opens the reader.
//

import SwiftUI
import LumenDesign

struct SavedView: View {
    @Environment(ReadingStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(kicker: "Yours", title: "Saved")

                Text("Where you left off").textStyle(.kicker)
                    .accessibilityAddTraits(.isHeader)
                if store.recent.isEmpty {
                    EmptyNote(text: "Open a book and your place is kept here.")
                } else {
                    ledger(Array(store.recent.prefix(5)), removable: false)
                }

                Text("Bookmarks").textStyle(.kicker)
                    .padding(.top, 8)
                    .accessibilityAddTraits(.isHeader)
                if store.bookmarks.isEmpty {
                    EmptyNote(text: "Tap the bookmark in the reader to keep a chapter here.")
                } else {
                    ledger(store.bookmarks, removable: true)
                }
            }
            .housePage()
        }
        .pageGround()
        .toolbar(.hidden, for: .navigationBar)
    }

    private func ledger(_ places: [Place], removable: Bool) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(places.enumerated()), id: \.element.id) { index, place in
                NavigationLink(value: Route.reader(ReaderTarget(work: place.work, workTitle: place.workTitle, section: place.section))) {
                    LedgerRow(title: place.workTitle, line: place.label, showsRule: index < places.count - 1)
                }
                .buttonStyle(SacredCardButtonStyle())
                .contextMenu {
                    if removable {
                        Button("Remove bookmark", role: .destructive) { store.removeBookmark(place) }
                    }
                }
            }
        }
    }
}
