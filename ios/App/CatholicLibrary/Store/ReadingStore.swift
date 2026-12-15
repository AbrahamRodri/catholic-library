//
//  ReadingStore.swift
//  Catholic Library
//
//  What the reader keeps on this phone: where each book was left off and
//  the chapters bookmarked. No account; it lives in UserDefaults.
//

import Foundation
import Observation

/// A place in a work: a chapter (section) of a book
struct Place: Codable, Hashable, Identifiable {
    let work: String
    let workTitle: String
    let section: Int
    let sectionTitle: String?
    var savedAt: Date = .now

    var id: String { "\(work)/\(section)" }

    /// "Chapter 3", or the section's own title where it has one
    var label: String { Place.label(section: section, title: sectionTitle) }

    static func label(section: Int, title: String?) -> String {
        if let title, !title.isEmpty { return title }
        return "Chapter \(section)"
    }
}

@Observable
final class ReadingStore {
    static let shared = ReadingStore()

    private(set) var recent: [Place] = []
    private(set) var bookmarks: [Place] = []

    private let recentKey = "reading.recent"
    private let bookmarksKey = "reading.bookmarks"

    private init() {
        recent = load(recentKey)
        bookmarks = load(bookmarksKey)
    }

    // MARK: Where you left off (one place per book, newest first)

    func lastPlace(in work: String) -> Place? {
        recent.first { $0.work == work }
    }

    func markRead(_ place: Place) {
        var place = place
        place.savedAt = .now
        recent.removeAll { $0.work == place.work }
        recent.insert(place, at: 0)
        if recent.count > 20 { recent.removeLast(recent.count - 20) }
        save(recent, recentKey)
    }

    // MARK: Bookmarks (one per chapter)

    func isBookmarked(work: String, section: Int) -> Bool {
        bookmarks.contains { $0.work == work && $0.section == section }
    }

    func toggleBookmark(_ place: Place) {
        if isBookmarked(work: place.work, section: place.section) {
            bookmarks.removeAll { $0.work == place.work && $0.section == place.section }
        } else {
            var place = place
            place.savedAt = .now
            bookmarks.insert(place, at: 0)
        }
        save(bookmarks, bookmarksKey)
    }

    func removeBookmark(_ place: Place) {
        bookmarks.removeAll { $0.id == place.id }
        save(bookmarks, bookmarksKey)
    }

    // MARK: Storage

    private func load(_ key: String) -> [Place] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([Place].self, from: data)) ?? []
    }

    private func save(_ places: [Place], _ key: String) {
        if let data = try? JSONEncoder().encode(places) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
