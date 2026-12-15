//
//  RootView.swift
//  Catholic Library
//
//  Three tabs (Library, Search, Saved), each its own navigation stack, and
//  one reader every text opens in. The tab bar is drawn here in the house
//  look; the reader hides it and shows its own foot.
//

import SwiftUI
import LumenDesign

enum AppTab: String, CaseIterable, Identifiable {
    case library, search, saved

    var id: String { rawValue }

    var title: String {
        switch self {
        case .library: "Library"
        case .search: "Search"
        case .saved: "Saved"
        }
    }

    var icon: String {
        switch self {
        case .library: "ph-books"
        case .search: "ph-magnifying-glass"
        case .saved: "ph-bookmark-simple"
        }
    }
}

/// Where a navigation stack can go
enum Route: Hashable {
    case collection(LibraryCollection)
    case work(slug: String, title: String, shelf: String)
    case reader(ReaderTarget)
}

/// What the reader opens: a chapter of a work, optionally at a verse
struct ReaderTarget: Hashable {
    let work: String
    let workTitle: String
    let section: Int
    var verse: Int? = nil
}

/// Shared chrome state: the reader hides the tab bar while it is open
@Observable
final class AppChrome {
    var readersOpen = 0
    var hidesTabBar: Bool { readersOpen > 0 }
}

struct RootView: View {
    @State private var tab: AppTab = .library
    @State private var paths: [AppTab: NavigationPath] = [.library: NavigationPath(), .search: NavigationPath(), .saved: NavigationPath()]
    @State private var chrome = AppChrome()

    var body: some View {
        ZStack {
            ForEach(AppTab.allCases) { item in
                NavigationStack(path: binding(for: item)) {
                    rootScreen(item)
                        .navigationDestination(for: Route.self) { route in
                            destination(route)
                        }
                }
                .opacity(tab == item ? 1 : 0)
                .allowsHitTesting(tab == item)
                .accessibilityHidden(tab != item)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !chrome.hidesTabBar {
                TabBar(selection: tab) { chosen in
                    if chosen == tab {
                        paths[chosen] = NavigationPath()
                    } else {
                        tab = chosen
                    }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Motion.chrome, value: chrome.hidesTabBar)
        .environment(chrome)
        .environment(ReadingStore.shared)
    }

    private func binding(for item: AppTab) -> Binding<NavigationPath> {
        Binding(
            get: { paths[item] ?? NavigationPath() },
            set: { paths[item] = $0 }
        )
    }

    @ViewBuilder
    private func rootScreen(_ item: AppTab) -> some View {
        switch item {
        case .library: LibraryView()
        case .search: SearchView()
        case .saved: SavedView()
        }
    }

    @ViewBuilder
    private func destination(_ route: Route) -> some View {
        switch route {
        case .collection(let collection):
            CollectionView(collection: collection)
        case .work(let slug, let title, let shelf):
            BookView(slug: slug, title: title, shelf: shelf)
        case .reader(let target):
            ReaderView(target: target)
        }
    }
}

// MARK: - Tab bar

private struct TabBar: View {
    let selection: AppTab
    let choose: (AppTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { item in
                let chosen = item == selection
                Button { choose(item) } label: {
                    VStack(spacing: 4) {
                        AppIcon(item.icon, size: 22)
                        Text(item.title.uppercased())
                            .font(AppFonts.labelFont(10))
                            .tracking(1.5)
                    }
                    .foregroundStyle(chosen ? AppColors.gold : AppColors.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: 49)
                    .contentShape(Rectangle())
                }
                .buttonStyle(QuietGlyphButtonStyle())
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(chosen ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(.top, 6)
        .background {
            AppColors.backgroundDeep
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) {
                    Rectangle().fill(AppColors.rule).frame(height: AppLine.hairline)
                }
                .background(alignment: .top) {
                    LinearGradient(colors: [AppColors.backgroundDeep.opacity(0), AppColors.backgroundDeep], startPoint: .top, endPoint: .bottom)
                        .frame(height: 24)
                        .offset(y: -24)
                        .allowsHitTesting(false)
                }
        }
    }
}

// MARK: - Swipe back with the navigation bar hidden

/// Pages hide the system navigation bar and show a `BackCapsule`, which
/// would otherwise turn off the edge swipe back. This keeps it on.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
