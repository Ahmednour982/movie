import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movies/core/constants/app_colors.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_player.dart';

class WatchMovieScreen extends StatefulWidget {
  final int movieId;
  final String movieTitle;

  const WatchMovieScreen({
    super.key,
    required this.movieId,
    required this.movieTitle,
  });

  @override
  State<WatchMovieScreen> createState() => _WatchMovieScreenState();
}

class _WatchMovieScreenState extends State<WatchMovieScreen> {
  String _selectedServer = 'VidSrc.to';

  // ✅ سيرفرات جديدة 2025 - مجربة وشغالة
  final Map<String, String> _servers = {
    'VidSrc.to': 'https://vidsrc.to/embed/movie/{id}',
    'VidSrc.icu': 'https://vidsrc.icu/embed/movie/{id}',
    'MultiEmbed': 'https://multiembed.mov/?video_id={id}&tmdb=1',
    '2Embed': 'https://www.2embed.cc/embed/{id}',
    'MoviesAPI': 'https://moviesapi.club/movie/{id}',
    'EmbedSU': 'https://embed.su/embed/movie/{id}',
  };

  void _changeServer(String server) {
    setState(() => _selectedServer = server);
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
          widget.movieTitle,
          style: GoogleFonts.poppins(
            color: AppColors.primaryGold,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.cloud, color: AppColors.primaryGold),
            color: AppColors.cardBlack,
            onSelected: _changeServer,
            itemBuilder: (context) => _servers.keys.map((server) {
              return PopupMenuItem<String>(
                value: server,
                child: Row(
                  children: [
                    Icon(
                      _selectedServer == server
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: _selectedServer == server
                          ? AppColors.primaryGold
                          : AppColors.textGrey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      server,
                      style: TextStyle(
                        color: _selectedServer == server
                            ? AppColors.primaryGold
                            : AppColors.white,
                        fontWeight: _selectedServer == server
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: buildMoviePlayer(
        movieId: widget.movieId,
        movieTitle: widget.movieTitle,
        servers: _servers,
        selectedServer: _selectedServer,
        onServerChanged: _changeServer,
      ),
    );
  }
}