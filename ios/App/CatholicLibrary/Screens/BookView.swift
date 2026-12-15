//
//  BookView.swift
//  Catholic Library
//
//  A book and its contents. Untitled chapters (the books of the Bible) sit
//  in a grid of numbers; titled ones (a classic's chapters) in a ledger.
//  The one gold act opens the book where it was left off, or at the start.
//

import SwiftUI
import LumenDesign

struct BookView: View {
    let slug: String
    let title: String
    let shelf: String

    @Environment(ReadingStore.self) private var store
    @State private var work: Work?
    @State private var error: Error?
    @State private var attempt = 0
    @State private var opening: ReaderTarget?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                BackBar(shelf)
                PageHeader(
                    kicker: work?.author ?? shelf,
                    title: work?.title ?? title,
                    line: work?.latinTitle
                )

                if let work {
                    act(for: work)
                    contents(of: work)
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
        .navigationDestination(item: $opening) { ReaderView(target: $0) }
    }

    // MARK: The gold act

    @ViewBuilder
    private func act(for work: Work) -> some View {
        if let place = store.lastPlace(in: work.slug) {
            VStack(spacing: 6) {
                GoldCTAButton("Continue", glyph: .chevron) {
                    opening = ReaderTarget(work: work.slug, workTitle: work.title, section: place.section)
                }
                Text(place.label).textStyle(.italicLine)
            }
        } else if let first = work.sections.first {
            GoldCTAButton("Begin", glyph: .chevron) {
                opening = ReaderTarget(work: work.slug, workTitle: work.title, section: first.number)
            }
        }
    }

    // MARK: Contents

    @ViewBuilder
    private func contents(of work: Work) -> some View {
        Text("Contents").textStyle(.kicker)
            .accessibilityAddTraits(.isHeader)

        let untitled = work.sections.allSatisfy { ($0.title ?? "").isEmpty }
        let current = store.lastPlace(in: work.slug)?.section

        if untitled {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(work.sections) { section in
                    NavigationLink(value: Route.reader(ReaderTarget(work: work.slug, workTitle: work.title, section: section.number))) {
                        Text("\(section.number)")
                            .font(AppFonts.titleFont(15))
                            .foregroundStyle(section.number == current ? AppColors.goldLight : AppColors.cream)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(section.number == current ? AppColors.cardElevated : .clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .strokeBorder(section.number == current ? AppColors.gold : AppColors.rule, lineWidth: AppLine.hairline)
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(SacredCardButtonStyle())
                    .accessibilityLabel("Chapter \(section.number)")
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(Array(work.sections.enumerated()), id: \.element.id) { index, section in
                    NavigationLink(value: Route.reader(ReaderTarget(work: work.slug, workTitle: work.title, section: section.number))) {
                        LedgerRow(
                            lead: "\(section.number)",
                            title: Place.label(section: section.number, title: section.title),
                            showsRule: index < work.sections.count - 1
                        )
                    }
                    .buttonStyle(SacredCardButtonStyle())
                }
            }
        }
    }

    private func load() async {
        error = nil
        do {
            work = try await LibraryAPI.shared.work(slug)
        } catch {
            self.error = error
        }
    }
}
