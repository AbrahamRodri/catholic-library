//
//  Models.swift
//  Catholic Library
//
//  The `/v1` JSON, as the API serves it (snake_case, decoded with
//  `.convertFromSnakeCase`). The contract is in
//  `.claude/skills/api-content/SKILL.md`.
//

import Foundation

struct LibraryCollection: Codable, Hashable, Identifiable {
    let slug: String
    let title: String
    let line: String
    let position: Int
    var workCount: Int?

    var id: String { slug }
}

struct WorkSummary: Codable, Hashable, Identifiable {
    let slug: String
    let title: String
    let latinTitle: String?
    let author: String?
    let position: Int
    let sectionCount: Int

    var id: String { slug }
}

struct WorkSource: Codable, Hashable {
    let edition: String
    let translator: String?
    let year: Int?
    let url: String
    let licence: String
}

struct SectionSummary: Codable, Hashable, Identifiable {
    let number: Int
    let title: String?
    let passageCount: Int

    var id: Int { number }
}

struct Work: Codable, Hashable {
    let slug: String
    let collection: String
    let title: String
    let latinTitle: String?
    let author: String?
    let source: WorkSource
    let updatedAt: String
    let sections: [SectionSummary]
}

struct Passage: Codable, Hashable, Identifiable {
    let number: Int
    let english: String
    let latin: String?

    var id: Int { number }
}

struct LibrarySection: Codable, Hashable {
    struct WorkRef: Codable, Hashable {
        let slug: String
        let title: String
    }

    let work: WorkRef
    let number: Int
    let title: String?
    let sectionCount: Int
    let previous: Int?
    let next: Int?
    let passages: [Passage]
}

struct SearchResult: Codable, Hashable, Identifiable {
    let work: String
    let workTitle: String
    let section: Int
    let number: Int
    let reference: String
    let english: String
    let snippet: String

    var id: String { "\(work)/\(section)/\(number)" }
}

// MARK: - Envelopes

struct CollectionsResponse: Codable { let collections: [LibraryCollection] }
struct WorksResponse: Codable { let collection: LibraryCollection; let works: [WorkSummary] }
struct WorkResponse: Codable { let work: Work }
struct SectionResponse: Codable { let section: LibrarySection }
struct SearchResponse: Codable { let query: String; let results: [SearchResult]; let nextOffset: Int? }
