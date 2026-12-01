import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movies/core/constants/app_colors.dart';
import 'package:movies/core/services/tmdb_api.dart';
import 'package:movies/features/browse/presentation/screens/browse_screen.dart';
import 'package:movies/features/home/data/movie_model.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_details_screen.dart';
import 'package:movies/features/profile/presentation/screens/profile_screen.dart';
import 'package:movies/features/search/presentation/screens/search_screen.dart';
import 'package:movies/features/watchlist/presentation/screens/watchlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _HomeContent(),
      const SearchScreen(),
      const WatchlistScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundBlack,
      body: screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBlack,
          border: Border(top: BorderSide(color: Colors.grey[900]!)),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppColors.cardBlack,
          selectedItemColor: AppColors.primaryGold,
          unselectedItemColor: Colors.grey[600],
          currentIndex: _selectedIndex,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  List<MovieModel> _featuredMovies = [];
  List<MovieModel> _actionMovies = [];
  List<MovieModel> _topRatedMovies = [];
  List<MovieModel> _upcomingMovies = [];

  bool _isLoading = true;
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    print('🔄 Loading movies...');

    try {
      final popular = await TMDBApi.getPopularMovies();
      final action = await TMDBApi.getActionMovies();
      final topRated = await TMDBApi.getTopRatedMovies();
      final upcoming = await TMDBApi.getUpcomingMovies();

      print('✅ Popular: ${popular.length}, Action: ${action.length}, TopRated: ${topRated.length}, Upcoming: ${upcoming.length}');

      if (mounted) {
        setState(() {
          _featuredMovies = popular.take(10).toList();
          _actionMovies = action;
          _topRatedMovies = topRated;
          _upcomingMovies = upcoming;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading movies: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryGold),
      );
    }

    if (_featuredMovies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.grey[700]),
            const SizedBox(height: 16),
            Text(
              'Failed to load movies',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMovies,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGold,
                foregroundColor: Colors.black,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final currentMovie = _featuredMovies[_currentPage];

    return Stack(
      children: [
        // Background Image
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Image.network(
            currentMovie.backdropImage,
            key: ValueKey(currentMovie.id),
            width: double.infinity,
            height: 500,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(
              color: Colors.grey[900],
              child: Icon(Icons.movie, size: 100, color: Colors.grey[700]),
            ),
          ),
        ),

        // Gradient Overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.7),
                  AppColors.backgroundBlack,
                  AppColors.backgroundBlack,
                ],
                stops: const [0.0, 0.4, 0.7, 1.0],
              ),
            ),
          ),
        ),

        // Content
        SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'Available Now',
                    style: GoogleFonts.dancingScript(
                      fontSize: 42,
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black.withOpacity(0.8),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // PageView
                SizedBox(
                  height: 340,
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    dragStartBehavior: DragStartBehavior.start,
                    scrollBehavior: const _MouseScrollBehavior(),
                    itemCount: _featuredMovies.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final movie = _featuredMovies[index];
                      final isSelected = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(
                          horizontal: isSelected ? 40 : 50,
                          vertical: isSelected ? 0 : 20,
                        ),
                        child: GestureDetector(
                          onTap: () => _openMovie(movie),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              image: DecorationImage(
                                image: NetworkImage(movie.posterImage),
                                fit: BoxFit.cover,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.6),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: _ratingBadge(movie.rating),
                                ),
                                Positioned(
                                  bottom: 12,
                                  left: 12,
                                  right: 12,
                                  child: Text(
                                    movie.tagline.isNotEmpty
                                        ? movie.tagline.toUpperCase()
                                        : 'WATCH NOW',
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 11,
                                      letterSpacing: 1.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _featuredMovies.length > 10 ? 10 : _featuredMovies.length,
                        (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentPage == i ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentPage == i
                            ? AppColors.primaryGold
                            : Colors.grey[700],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                Center(
                  child: Text(
                    'Watch Now',
                    style: GoogleFonts.dancingScript(
                      fontSize: 56,
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 15,
                          color: Colors.black.withOpacity(0.8),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Action Section
                if (_actionMovies.isNotEmpty) ...[
                  _sectionHeader(
                    context,
                    'Action',
                    const BrowseScreen(
                      title: 'Action Movies',
                      initialMovies: [],
                      genreId: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _moviesRow(_actionMovies),
                  const SizedBox(height: 24),
                ],

                // Top Rated Section
                if (_topRatedMovies.isNotEmpty) ...[
                  _sectionHeader(
                    context,
                    'Top Rated',
                    const BrowseScreen(
                      title: 'Top Rated',
                      initialMovies: [],
                      endpoint: 'top_rated',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _moviesRow(_topRatedMovies),
                  const SizedBox(height: 24),
                ],

                // Upcoming Section
                if (_upcomingMovies.isNotEmpty) ...[
                  _sectionHeader(
                    context,
                    'Upcoming',
                    const BrowseScreen(
                      title: 'Upcoming',
                      initialMovies: [],
                      endpoint: 'upcoming',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _moviesRow(_upcomingMovies),
                  const SizedBox(height: 100),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title, Widget screen) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => screen),
            ),
            child: const Text(
              'See More +',
              style: TextStyle(
                color: AppColors.primaryGold,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moviesRow(List<MovieModel> movies) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return GestureDetector(
            onTap: () => _openMovie(movie),
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: NetworkImage(movie.posterImage),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _ratingBadge(movie.rating, small: true),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _ratingBadge(double rating, {bool small = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(small ? 6 : 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: AppColors.primaryGold, size: small ? 12 : 14),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: AppColors.white,
              fontSize: small ? 10 : 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _openMovie(MovieModel movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (c) => MovieDetailsScreen(movie: movie)),
    );
  }
}

class _MouseScrollBehavior extends ScrollBehavior {
  const _MouseScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}