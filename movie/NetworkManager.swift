//
//  NetworkManager.swift
//  movie
//
//  Created by Taras Miroch on 07.09.2025.
//

import Foundation

struct TMDB {
    static let apiKey = "561b3dea2c8c1ba861594a59fee0127f"
    static let baseURL = "https://api.themoviedb.org/3"
    static let imageBase = "https://image.tmdb.org/t/p/w500"
    static let language = "ru-RU"
}

final class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    private func makeURL(path: String, queryItems: [URLQueryItem] = []) -> URL? {
        var comps = URLComponents(string: TMDB.baseURL + path)
        var items = [
            URLQueryItem(name: "api_key", value: TMDB.apiKey),
            URLQueryItem(name: "language", value: TMDB.language)
        ]
        items.append(contentsOf: queryItems)
        comps?.queryItems = items
        return comps?.url
    }
    
    func fetchPopularMovies() async throws -> [Movie] {
        guard let url = makeURL(path: "/movie/popular") else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(MovieResponse.self, from: data).results
    }
    
    func fetchGenres() async throws -> [Genre] {
        guard let url = makeURL(path: "/genre/movie/list") else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(GenreResponse.self, from: data).genres
    }
    
    func fetchCredits(movieId: Int) async throws -> [CastMember] {
        guard let url = makeURL(path: "/movie/\(movieId)/credits") else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(CreditsResponse.self, from: data).cast
    }
}
