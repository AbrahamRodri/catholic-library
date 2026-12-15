//
//  CollectionView.swift
//  Catholic Library
//
//  One collection: its books, in order.
//

import SwiftUI
import LumenDesign

struct CollectionView: View {
    let collection: LibraryCollection

    @State private var works: [WorkSummary]?
    @State private var error: Error?
    @State private var attempt = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BackBar("Library")
                PageHeader(
                    kicker: "Collection",
                    title: collection.title,
                    line: collection.line.isEmpty ? nil : collection.line
                )

                if let works {
                    if works.isEmpty {
                        EmptyNote(text: "Nothing on this shelf yet. Its books are coming.")
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(works.enumerated()), id: \.element.id) { index, work in
                                NavigationLink(value: Route.work(slug: work.slug, title: work.title, shelf: collection.title)) {
                                    LedgerRow(
                                        title: work.title,
                                        line: work.author ?? work.latinTitle,
                                        showsRule: index < works.count - 1
                                    )
                                }
                                .buttonStyle(SacredCardButtonStyle())
                            }
                        }
                    }
                } else {
                    LoadState(error: error) { attempt += 1 }
                }
            }
            .housePage()
        }
        .refreshable { await load() }
        .pageGround()
        .toolbar(.hidden, for: .navigationBar)
        .task(id: attempt) { await load() }
    }

    private func load() async {
        error = nil
        do {
            works = try await LibraryAPI.shared.works(in: collection.slug)
        } catch {
            self.error = error
        }
    }
}
