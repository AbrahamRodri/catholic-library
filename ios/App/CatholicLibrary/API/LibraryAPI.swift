//
//  LibraryAPI.swift
//  Catholic Library
//
//  The one API client. Every text comes from the hosted API and is kept in
//  the Caches folder once opened, so a chapter read before opens at once and
//  without a connection. Content changes rarely, so a cached copy is shown
//  first and refreshed quietly behind it.
//

import Foundation

enum LibraryError: LocalizedError {
    case offline
    case notFound

    var errorDescription: String? {
        switch self {
        case .offline: "This needs a connection the first time."
        case .notFound: "This is not in the library yet."
        }
    }
}

actor LibraryAPI {
    static let shared = LibraryAPI()

    private let base: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let cacheFolder: URL

    init() {
        let configured = Bundle.main.object(forInfoDictionaryKey: "CatholicLibraryAPIBase") as? String
        base = URL(string: configured ?? "https://catholic-library-api.rodriguez-abraham63.workers.dev/v1")!

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 20
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = URLSession(configuration: config)

        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        cacheFolder = caches.appendingPathComponent("library-v1", isDirectory: true)
        try? FileManager.default.createDirectory(at: cacheFolder, withIntermediateDirectories: true)
    }

    // MARK: Routes

    func collections() async throws -> [LibraryCollection] {
        try await get(CollectionsResponse.self, "collections").collections
    }

    func works(in collection: String) async throws -> [WorkSummary] {
        try await get(WorksResponse.self, "collections/\(collection)/works").works
    }

    func work(_ slug: String) async throws -> Work {
        try await get(WorkResponse.self, "works/\(slug)").work
    }

    func section(_ work: String, _ number: Int) async throws -> LibrarySection {
        try await get(SectionResponse.self, "works/\(work)/sections/\(number)").section
    }

    /// Search is never cached: it is only useful live
    func search(_ query: String, offset: Int = 0) async throws -> SearchResponse {
        var components = URLComponents(url: base.appendingPathComponent("search"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: "20"),
            URLQueryItem(name: "offset", value: String(offset)),
        ]
        let data = try await fetch(components.url!)
        return try decoder.decode(SearchResponse.self, from: data)
    }

    // MARK: Cache, then network

    private func get<T: Decodable>(_ type: T.Type, _ path: String) async throws -> T {
        let file = cacheFolder.appendingPathComponent(path.replacingOccurrences(of: "/", with: "_") + ".json")
        let url = base.appendingPathComponent(path)

        if let cached = try? Data(contentsOf: file), let value = try? decoder.decode(T.self, from: cached) {
            Task { await self.refresh(url, into: file) }
            return value
        }

        let data = try await fetch(url)
        let value = try decoder.decode(T.self, from: data)
        try? data.write(to: file, options: .atomic)
        return value
    }

    private func refresh(_ url: URL, into file: URL) async {
        guard let data = try? await fetch(url) else { return }
        try? data.write(to: file, options: .atomic)
    }

    private func fetch(_ url: URL) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw LibraryError.offline
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 404 { throw LibraryError.notFound }
        guard (200..<300).contains(status) else { throw LibraryError.offline }
        return data
    }
}
