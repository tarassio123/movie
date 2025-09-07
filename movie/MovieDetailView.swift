//
//  MovieDetailView.swift
//  movie
//
//  Created by Taras Miroch on 07.09.2025.
//

import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    let genres: [Genre]
    
    @State private var cast: [CastMember] = []
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                if let posterPath = movie.poster_path,
                   let url = URL(string: TMDB.imageBase + posterPath) {
                    AsyncImage(url: url) { image in
                        image.resizable()
                            .scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(movie.title ?? "Без названия")
                        .font(.title)
                        .bold()
                    
                    Text("Дата выхода: \(movie.release_date ?? "-")")
                        .foregroundColor(.secondary)
                    
                    Text("Рейтинг: \(String(format: "%.1f", movie.vote_average ?? 0.0)) ⭐️")
                        .foregroundColor(.orange)
                    
                    if let ids = movie.genre_ids {
                        let movieGenres = genres.filter { ids.contains($0.id) }.map { $0.name }
                        Text("Жанры: \(movieGenres.joined(separator: ", "))")
                            .foregroundColor(.secondary)
                    }
                    
                    if let overview = movie.overview, !overview.isEmpty {
                        Text("Описание:")
                            .font(.headline)
                        Text(overview)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    if !cast.isEmpty {
                        Text("Главные роли:")
                            .font(.headline)
                            .padding(.top, 8)
                        ForEach(cast.prefix(5)) { actor in
                            Text("\(actor.name) как \(actor.character ?? "-")")
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(movie.title ?? "Фильм")
        .task {
            do {
                cast = try await NetworkManager.shared.fetchCredits(movieId: movie.id)
            } catch {
                print("Ошибка загрузки актёров: \(error)")
            }
        }
    }
}
