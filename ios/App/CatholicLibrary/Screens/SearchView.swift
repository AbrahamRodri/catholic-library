//
//  SearchView.swift
//  Catholic Library
//
//  One field across every text. A result opens the reader at that verse.
//

import SwiftUI
import LumenDesign

struct SearchView: View {
    @State private var query = ""
    @State private var results: [SearchResult] = []
    @State private var nextOffset: Int?
    @State private var searched = ""
    @State private var error: Error?
    @State private var searching = false

    private var trimmed: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(kicker: "Every text at once", title: "Search")
                LumenSearchField("Search the library", text: $query) {
                    Task { await run(trimmed) }
                }

                content
            }
            .housePage()
        }
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .toolbar(.hidden, for: .navigationBar)
        .task(id: trimmed) {
            // Search as the words are typed, after a short pause
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            await run(trimmed)
        }
    }

    @ViewBuilder
    private var content: some View {
        if trimmed.isEmpty {
            EmptyNote(text: "Find a word or a phrase in every book of the library.")
        } else if let error, results.isEmpty {
            LoadState(error: error) { Task { await run(trimmed) } }
        } else if searching && results.isEmpty {
            LoadState(error: nil) {}
        } else if results.isEmpty && searched == trimmed {
            EmptyNote(text: "Nothing found for \u{201C}\(trimmed)\u{201D}.")
        } else {
            VStack(spacing: 0) {
                ForEach(Array(results.enumerated()), id: \.element.id) { index, result in
                    NavigationLink(value: Route.reader(ReaderTarget(work: result.work, workTitle: result.workTitle, section: result.section, verse: result.number))) {
                        ResultRow(result: result, showsRule: index < results.count - 1)
                    }
                    .buttonStyle(SacredCardButtonStyle())
                }
            }
            if nextOffset != nil {
                QuietGoldButton("More") { Task { await more() } }
                    .frame(maxWidth: .infinity)
                    .disabled(searching)
            }
        }
    }

    private func run(_ text: String) async {
        guard !text.isEmpty else {
            results = []
            nextOffset = nil
            searched = ""
            return
        }
        searching = true
        defer { searching = false }
        error = nil
        do {
            let response = try await LibraryAPI.shared.search(text)
            guard text == trimmed else { return }
            results = response.results
            nextOffset = response.nextOffset
            searched = text
        } catch {
            guard text == trimmed else { return }
            results = []
            self.error = error
        }
    }

    private func more() async {
        guard let offset = nextOffset else { return }
        let text = trimmed
        searching = true
        defer { searching = false }
        if let response = try? await LibraryAPI.shared.search(text, offset: offset), text == trimmed {
            results += response.results.filter { new in !results.contains { $0.id == new.id } }
            nextOffset = response.nextOffset
        }
    }
}

private struct ResultRow: View {
    let result: SearchResult
    let showsRule: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(result.reference)
                .font(AppFonts.headlineFont(16))
                .foregroundStyle(AppColors.cream)
            Text(Self.marked(result.snippet))
                .font(AppFonts.readingFont(16))
                .lineSpacing(4)
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            if showsRule { Rectangle().fill(AppColors.rule).frame(height: AppLine.hairline) }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// The API marks the matched words with [ and ]; show them in gold light
    static func marked(_ snippet: String) -> AttributedString {
        var out = AttributedString()
        var inside = false
        var run = ""
        func flush() {
            guard !run.isEmpty else { return }
            var part = AttributedString(run)
            if inside { part.foregroundColor = AppColors.goldLight }
            out += part
            run = ""
        }
        for character in snippet {
            if character == "[" { flush(); inside = true }
            else if character == "]" { flush(); inside = false }
            else { run.append(character) }
        }
        flush()
        return out
    }
}
