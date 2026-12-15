//
//  LibraryView.swift
//  Catholic Library
//
//  The Library tab: the collections (shelves), I to VIII.
//

import SwiftUI
import LumenDesign

struct LibraryView: View {
    @State private var collections: [LibraryCollection] = []
    @State private var error: Error?
    @State private var attempt = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(kicker: "Catholic Library", title: "Library")

                if collections.isEmpty {
                    LoadState(error: error) { attempt += 1 }
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(collections.enumerated()), id: \.element.id) { index, collection in
                            NavigationLink(value: Route.collection(collection)) {
                                LedgerRow(
                                    lead: Roman.numeral(collection.position),
                                    title: collection.title,
                                    line: line(for: collection),
                                    showsRule: index < collections.count - 1
                                )
                            }
                            .buttonStyle(SacredCardButtonStyle())
                        }
                    }
                }
            }
            .housePage()
        }
        .refreshable { await load() }
        .pageGround()
        .toolbar(.hidden, for: .navigationBar)
        .task(id: attempt) { await load() }
    }

    private func line(for collection: LibraryCollection) -> String? {
        if (collection.workCount ?? 0) == 0 { return "Coming later" }
        return collection.line.isEmpty ? nil : collection.line
    }

    private func load() async {
        error = nil
        do {
            collections = try await LibraryAPI.shared.collections()
        } catch {
            self.error = error
        }
    }
}
