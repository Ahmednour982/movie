import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movies/core/constants/app_colors.dart';
import 'package:movies/core/services/tmdb_api.dart';
import 'package:movies/core/services/watchlist_service.dart';
import 'package:movies/core/services/history_service.dart';
import 'package:movies/features/home/data/movie_model.dart';
import 'package:movies/features/movie_details/presentation/screens/watch_movie_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  final MovieModel movie;
  const MovieDetailsScreen({super.key, required this.movie});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late MovieModel _movie;
  bool _isLoading = true;
  bool _isSaved = false;

  get TMDBApi => null;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
    _loadFullDetails();
  }

  Future<void> _loadFullDetails() async {
    try {
      final full = await TMDBApi.getMovieDetails(widget.movie.id);
      setState(() {
        _movie = full;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
    final saved = await WatchlistService.isInWatchlist(widget.movie.id);
    setState(() => _isSaved = saved);
  }

  Future<void> _toggleSave() async {
    await WatchlistService.toggleWatchlist(_movie);
    final saved = await WatchlistService.isInWatchlist(_movie.id);
    setState(() => _isSaved = saved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isSaved ? 'Added to Watchlist ✓' : 'Removed from Watchlist'),
        backgroundColor: AppColors.primaryGold,
      ),
    );
  }

  Future<void> _watchTrailer() async {
    if (_movie.trailerKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No trailer available')),
      );
      return;
    }
    final url = Uri.parse('https://www.youtube.com/watch?v=${_movie.trailerKey}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _watchFullMovie() {
    HistoryService.addToHistory(_movie);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WatchMovieScreen(
          movieId: _movie.id,
          movieTitle: _movie.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.backgroundBlack,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundBlack,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: AppColors.backgroundBlack,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: AppColors.white),
            ),
            actions: [
              IconButton(
                onPressed: _toggleSave,
                icon: Icon(
                  _isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: _isSaved ? AppColors.primaryGold : AppColors.white,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _movie.backdropImage,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: Colors.grey[900]),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.backgroundBlack,
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: GestureDetector(
                      onTap: _watchFullMovie,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryGold,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGold.withOpacity(0.6),
                              blurRadius: 25,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.play_arrow, color: Colors.white, size: 45),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    _movie.title,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(_movie.year, style: TextStyle(color: AppColors.textGrey, fontSize: 16)),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[800]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _movie.genre,
                          style: TextStyle(color: AppColors.textLightGrey, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _watchFullMovie,
                      icon: const Icon(Icons.movie, size: 28),
                      label: const Text(
                        'Watch Full Movie',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: _watchTrailer,
                      icon: const Icon(Icons.play_circle_outline, size: 28),
                      label: const Text(
                        'Watch Trailer',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.white,
                        side: BorderSide(color: Colors.grey[800]!, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: _toggleSave,
                      icon: Icon(_isSaved ? Icons.check_circle : Icons.add_circle_outline, size: 24),
                      label: Text(
                        _isSaved ? 'Saved to Watchlist' : 'Save to Watchlist',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryGold,
                        side: BorderSide(color: AppColors.primaryGold, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(Icons.favorite, '${_movie.likes}', Colors.red),
                      _stat(Icons.schedule, '${_movie.duration}m', AppColors.primaryGold),
                      _stat(Icons.star, _movie.rating.toStringAsFixed(1), AppColors.primaryGold),
                    ],
                  ),
                  const SizedBox(height: 30),

                  Text('Overview', style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.white,
                  )),
                  const SizedBox(height: 12),
                  Text(
                    _movie.overview,
                    style: TextStyle(fontSize: 15, color: AppColors.textLightGrey, height: 1.6),
                  ),
                  const SizedBox(height: 30),

                  if (_movie.cast.isNotEmpty) ...[
                    Text('Cast', style: GoogleFonts.poppins(
                      fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.white,
                    )),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 130,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _movie.cast.length,
                        itemBuilder: (c, i) {
                          final member = _movie.cast[i];
                          return Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 12),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 35,
                                  backgroundImage: member.image.isNotEmpty
                                      ? NetworkImage(member.image)
                                      : null,
                                  backgroundColor: Colors.grey[800],
                                  child: member.image.isEmpty
                                      ? Icon(Icons.person, color: AppColors.primaryGold)
                                      : null,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  member.name,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.textGrey, fontSize: 10),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  Text('Screen Shots', style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.white,
                  )),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _movie.screenshots.isNotEmpty ? _movie.screenshots.length : 1,
                      itemBuilder: (c, i) {
                        return Container(
                          width: 280,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: NetworkImage(
                                _movie.screenshots.isNotEmpty
                                    ? _movie.screenshots[i]
                                    : _movie.backdropImage,
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(width: 8),
        Text(value, style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}