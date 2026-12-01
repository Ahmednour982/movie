import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:movies/core/constants/app_colors.dart';
import 'package:movies/core/services/tmdb_api.dart';
import 'package:movies/features/home/data/movie_model.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_details_screen.dart';

class BrowseScreen extends StatefulWidget {
  final String title;
  final List<MovieModel> initialMovies;
  final int? genreId;
  final String? endpoint;

  const BrowseScreen({
    super.key,
    required this.title,
    required this.initialMovies,
    this.genreId,
    this.endpoint,
  });

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  List<MovieModel> _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() => _isLoading = true);

    List<MovieModel> data = [];

    try {
      if (widget.genreId != null) {
        // لو genreId موجود، نستخدم endpoint مخصص
        final uri = Uri.parse(
          'https://api.themoviedb.org/3/discover/movie?api_key=${TMDBApi.apiKey}&with_genres=${widget.genreId}&sort_by=popularity.desc&language=en-US',
        );
        data = await _fetchFromUri(uri);
      } else if (widget.endpoint == 'top_rated') {
        data = await TMDBApi.getTopRatedMovies();
      } else if (widget.endpoint == 'upcoming') {
        data = await TMDBApi.getUpcomingMovies();
      } else {
        data = await TMDBApi.getPopularMovies();
      }
    } catch (e) {
      print('Error loading browse movies: $e');
    }

    if (mounted) {
      setState(() {
        _movies = data;
        _isLoading = false;
      });
    }
  }

  Future<List<MovieModel>> _fetchFromUri(Uri uri) async {
    try {
      final response = await _httpClient.get(uri).timeout(
        const Duration(seconds: 15),
        onTimeout: () => _httpResponse('{"error": "timeout"}', 408),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => MovieModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Fetch error: $e');
      return [];
    }
  }

  // نستخدم http مباشرة هنا
  final _httpClient = http.Client();
  _httpResponse(String body, int statusCode) => http.Response(body, statusCode);

  @override
  void dispose() {
    _httpClient.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBlack,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBlack,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
        ),
        title: Text(
          widget.title,
          style: GoogleFonts.poppins(
            color: AppColors.primaryGold,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(color: AppColors.primaryGold),
      )
          : _movies.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_outlined,
              size: 80,
              color: Colors.grey[700],
            ),
            const SizedBox(height: 16),
            Text(
              'No movies found',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: _movies.length,
        itemBuilder: (context, index) {
          final movie = _movies[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (c) => MovieDetailsScreen(movie: movie),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(movie.posterImage),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star,
                        color: AppColors.primaryGold, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      movie.rating.toStringAsFixed(1),
                      style: TextStyle(
                          color: AppColors.textGrey, fontSize: 12),
                    ),
                    const Spacer(),
                    Text(
                      movie.year,
                      style: TextStyle(
                          color: AppColors.textGrey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}