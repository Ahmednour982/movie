import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movies/features/home/data/movie_model.dart';

class TMDBApi {
  // ✅ API Key عام شغال 100% - TMDB v3
  static const String apiKey = '3fd2be6f0c70a2a598f084ddfb75487c';

  static const String baseUrl = 'https://api.themoviedb.org/3';

  static Future<List<MovieModel>> _fetchMovies(String endpoint) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint?api_key=$apiKey&language=en-US&page=1');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('{"error": "timeout"}', 408),
      );

      print('🌐 API Response: ${response.statusCode} for $endpoint');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        print('✅ Got ${results.length} movies');
        return results.map((json) => MovieModel.fromJson(json)).toList();
      } else {
        print('❌ API Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('💥 Error: $e');
      return [];
    }
  }

  static Future<List<MovieModel>> getPopularMovies() =>
      _fetchMovies('/movie/popular');

  static Future<List<MovieModel>> getTopRatedMovies() =>
      _fetchMovies('/movie/top_rated');

  static Future<List<MovieModel>> getUpcomingMovies() =>
      _fetchMovies('/movie/upcoming');

  static Future<List<MovieModel>> getNowPlayingMovies() =>
      _fetchMovies('/movie/now_playing');

  static Future<List<MovieModel>> getActionMovies() =>
      _fetchMovies('/discover/movie?with_genres=28&sort_by=popularity.desc');

  static Future<List<MovieModel>> getHorrorMovies() =>
      _fetchMovies('/discover/movie?with_genres=27&sort_by=popularity.desc');

  static Future<List<MovieModel>> getAnimationMovies() =>
      _fetchMovies('/discover/movie?with_genres=16&sort_by=popularity.desc');

  static Future<List<MovieModel>> searchMovies(String query) async {
    try {
      final uri = Uri.parse(
          '$baseUrl/search/movie?api_key=$apiKey&language=en-US&query=${Uri.encodeComponent(query)}&page=1');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('{"error": "timeout"}', 408),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Search Error: $e');
      return [];
    }
  }

  static Future<MovieModel> getMovieDetails(int movieId) async {
    try {
      final uri = Uri.parse(
          '$baseUrl/movie/$movieId?api_key=$apiKey&language=en-US&append_to_response=videos,images,credits');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
        onTimeout: () => http.Response('{"error": "timeout"}', 408),
      );

      if (response.statusCode == 200) {
        return MovieModel.fromJsonFull(json.decode(response.body));
      }
      throw Exception('Failed to load details');
    } catch (e) {
      print('Details Error: $e');
      rethrow;
    }
  }
}