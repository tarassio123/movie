//
//  ContentView.swift
//  movie
//
//  Created by Taras Miroch on 07.09.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var movies: [Movie] = []
    @State private var genres: [Genre] = []
    
    var body: some View {
        NavigationView {
            List(movies) { movie in
                NavigationLink(destination: MovieDetailView(movie: movie, genres: genres)) {
                    HStack {
                        if let posterPath = movie.poster_path,
                           let url = URL(string: TMDB.imageBase + posterPath) {
                            AsyncImage(url: url) { image in
                                image.resizable()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 80, height: 120)
                            .cornerRadius(8)
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(movie.title ?? "Без названия")
                                .font(.headline)
                            Text("Дата выхода: \(movie.release_date ?? "-")")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("Рейтинг: \(String(format: "%.1f", movie.vote_average ?? 0.0))")
                                .foregroundColor(.orange)
                        }
                    }
                }
            }
            .navigationTitle("Популярные фильмы")
            .task {
                do {
                    genres = try await NetworkManager.shared.fetchGenres()
                    movies = try await NetworkManager.shared.fetchPopularMovies()
                } catch {
                    print("Ошибка загрузки: \(error)")
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
