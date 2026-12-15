//
//  ReaderView.swift
//  Catholic Library
//
//  The one reader every text opens in: the words, text size (Aa), a
//  bookmark, and the chapter before and after. It hides the tab bar and
//  shows its own foot.
//

import SwiftUI
import LumenDesign

struct ReaderView: View {
    let target: ReaderTarget

    @Environment(ReadingStore.self) private var store
    @Environment(AppChrome.self) private var chrome

    @State private var number: Int
    @State private var section: LibrarySection?
    @State private var error: Error?
    @State private var attempt = 0
    @State private var showsTextOptions = false
    @AppStorage("reader.textSize") private var textSize: Double = ReaderTextSize.standard.rawValue

    init(target: ReaderTarget) {
        self.target = target
        _number = State(initialValue: target.section)
    }

    private var size: CGFloat { CGFloat(textSize) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Color.clear.frame(height: 0).id("top")
                    if let section, section.number == number {
                        header(section)
                            .padding(.bottom, 28)
                        LazyVStack(alignment: .leading, spacing: (size * 0.85).rounded()) {
                            ForEach(section.passages) { passage in
                                VerseBlock(number: passage.number, english: passage.english, latin: nil, size: size)
                                    .id(passage.number)
                                    .textSelection(.enabled)
                            }
                        }
                    } else {
                        LoadState(error: error) { attempt += 1 }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .onChange(of: section) { _, loaded in
                guard let loaded else { return }
                if let verse = target.verse, loaded.number == target.section {
                    DispatchQueue.main.async { proxy.scrollTo(verse, anchor: .top) }
                } else {
                    proxy.scrollTo("top", anchor: .top)
                }
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) { foot }
        .pageGround()
        .dynamicTypeSize(...DynamicTypeSize.readerMaximum)
        .toolbar(.hidden, for: .navigationBar)
        .task(id: "\(number)-\(attempt)") { await load() }
        .onAppear { chrome.readersOpen += 1 }
        .onDisappear { chrome.readersOpen -= 1 }
        .sheet(isPresented: $showsTextOptions) { TextOptionsSheet(textSize: $textSize) }
    }

    // MARK: Top bar

    private var topBar: some View {
        BackBar(title: target.workTitle) {
            HStack(spacing: 10) {
                CircleGlyphButton("Text size", action: { showsTextOptions = true }) {
                    Text(verbatim: "Aa").font(AppFonts.titleFont(15))
                }
                let saved = store.isBookmarked(work: target.work, section: number)
                CircleGlyphButton(saved ? "Remove bookmark" : "Bookmark this chapter", action: toggleBookmark) {
                    AppIcon(saved ? "ph-bookmark-simple-fill" : "ph-bookmark-simple", size: 18)
                }
                .disabled(section == nil)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 4)
        .padding(.bottom, 10)
        .background(alignment: .top) { scrim(top: true) }
    }

    // MARK: Header

    private func header(_ section: LibrarySection) -> some View {
        VStack(spacing: 10) {
            Text(section.work.title).textStyle(.kicker)
                .multilineTextAlignment(.center)
            Text(Place.label(section: section.number, title: section.title))
                .textStyle(.title)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            OrnamentDivider(showsCross: false)
                .frame(width: 140)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Foot

    private var foot: some View {
        HStack(spacing: 12) {
            CircleGlyphButton("Previous chapter", action: { go(to: section?.previous) }) {
                AppIcon("ph-caret-left", size: 16)
            }
            .disabled(section?.previous == nil)
            .opacity(section?.previous == nil ? 0.35 : 1)

            Text(placeLine)
                .font(AppFonts.labelFont(11))
                .tracking(2)
                .foregroundStyle(AppColors.textSecondary)
                .frame(maxWidth: .infinity)
                .contentTransition(.opacity)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            CircleGlyphButton("Next chapter", action: { go(to: section?.next) }) {
                AppIcon("ph-caret-right", size: 16)
            }
            .disabled(section?.next == nil)
            .opacity(section?.next == nil ? 0.35 : 1)
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(alignment: .bottom) { scrim(top: false) }
    }

    private var placeLine: String {
        guard let section else { return " " }
        let position = section.number
        return "Chapter \(position) of \(section.sectionCount)".uppercased()
    }

    private func scrim(top: Bool) -> some View {
        LinearGradient(
            colors: top
                ? [AppColors.backgroundDeep, AppColors.backgroundDeep.opacity(0.9), AppColors.backgroundDeep.opacity(0)]
                : [AppColors.backgroundDeep.opacity(0), AppColors.backgroundDeep.opacity(0.9), AppColors.backgroundDeep],
            startPoint: .top,
            endPoint: .bottom
        )
        .padding(top ? .bottom : .top, -16)
        .ignoresSafeArea(edges: top ? .top : .bottom)
        .allowsHitTesting(false)
    }

    // MARK: Acts

    private func go(to next: Int?) {
        guard let next else { return }
        withAnimation(Motion.words) { number = next }
    }

    private func toggleBookmark() {
        guard let section else { return }
        store.toggleBookmark(Place(work: target.work, workTitle: section.work.title, section: section.number, sectionTitle: section.title))
    }

    private func load() async {
        error = nil
        do {
            let loaded = try await LibraryAPI.shared.section(target.work, number)
            guard loaded.number == number else { return }
            section = loaded
            store.markRead(Place(work: target.work, workTitle: loaded.work.title, section: loaded.number, sectionTitle: loaded.title))
        } catch is CancellationError {
            return
        } catch {
            self.error = error
        }
    }
}

// MARK: - Text size

enum ReaderTextSize: Double, CaseIterable, Identifiable {
    case small = 16, standard = 19, large = 22, larger = 25, largest = 28

    var id: Double { rawValue }

    var title: String {
        switch self {
        case .small: "Small"
        case .standard: "Standard"
        case .large: "Large"
        case .larger: "Larger"
        case .largest: "Largest"
        }
    }
}

private struct TextOptionsSheet: View {
    @Binding var textSize: Double
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(kicker: "Reading", title: "Text size") {
                SheetHeaderAction("Done") { dismiss() }
            }
            ForEach(ReaderTextSize.allCases) { option in
                let chosen = textSize == option.rawValue
                Button {
                    withAnimation(Motion.choice) { textSize = option.rawValue }
                } label: {
                    SheetRow(option.title, accessory: chosen ? .check : .none, isLit: chosen)
                }
                .buttonStyle(SacredCardButtonStyle())
                .accessibilityAddTraits(chosen ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
        .sheetGround()
        .presentationDetents([.medium])
    }
}
