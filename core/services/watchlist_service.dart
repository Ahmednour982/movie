import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movies/features/home/data/movie_model.dart';

class WatchlistService {
  static const String _key = 'watchlist_movies';

  static Future<List<MovieModel>> getWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];
    final list = json.decode(data) as List;
    return list.map((m) => MovieModel.fromJson(m)).toList();
  }

  static Future<bool> isInWatchlist(int movieId) async {
    final watchlist = await getWatchlist();
    return watchlist.any((m) => m.id == movieId);
  }

  static Future<void> toggleWatchlist(MovieModel movie) async {
    final prefs = await SharedPreferences.getInstance();
    List<MovieModel> watchlist = await getWatchlist();

    final exists = watchlist.any((m) => m.id == movie.id);
    if (exists) {
      watchlist.removeWhere((m) => m.id == movie.id);
    } else {
      watchlist.add(movie);
    }

    final data = watchlist.map((m) => {
      'id': m.id,
      'title': m.title,
      'poster_path': m.posterImage.replaceAll('https://image.tmdb.org/t/p/w500', ''),
      'backdrop_path': m.backdropImage.replaceAll('https://image.tmdb.org/t/p/original', ''),
      'vote_average': m.rating,
      'release_date': '${m.year}-01-01',
      'overview': m.overview,
      'runtime': m.duration,
      'vote_count': m.likes * 10,
    }).toList();

    await prefs.setString(_key, json.encode(data));
  }
}