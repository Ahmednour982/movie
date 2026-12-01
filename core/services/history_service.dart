import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movies/features/home/data/movie_model.dart';

class HistoryService {
  static const String _key = 'watch_history_movies';

  static Future<List<MovieModel>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];
    final list = json.decode(data) as List;
    return list.map((m) => MovieModel.fromJson(m)).toList();
  }

  static Future<void> addToHistory(MovieModel movie) async {
    final prefs = await SharedPreferences.getInstance();
    List<MovieModel> history = await getHistory();

    history.removeWhere((m) => m.id == movie.id);
    history.insert(0, movie);

    if (history.length > 50) history = history.take(50).toList();

    final data = history.map((m) => {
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

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}