import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movies/core/constants/app_colors.dart';
import 'package:movies/features/auth/login/presentation/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Find Your Next\nFavorite Movie Here',
      description: 'Get access to a huge library of movies to suit all tastes. You will surely like it.',
      image: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=800', // Cinema
      buttonText: 'Explore Movies',
    ),
    OnboardingData(
      title: 'Discover Movies',
      description: 'Explore a vast collection of movies from all genres, updated daily with the latest releases.',
      image: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800', // Movie theater
      buttonText: 'Next',
    ),
    OnboardingData(
      title: 'Explore All Genres',
      description: 'From action to drama, comedy to horror - find movies in every genre that matches your mood.',
      image: 'https://images.unsplash.com/photo-1440404653325-ab127d49abc1?w=800', // Film reel
      buttonText: 'Next',
    ),
    OnboardingData(
      title: 'Create Watchlists',
      description: 'Save movies you want to watch later and never miss your favorite films again.',
      image: 'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800', // Movie night
      buttonText: 'Next',
    ),
    OnboardingData(
      title: 'Rate, Review, and Learn',
      description: 'Share your thoughts on movies you watched and discover what others think too.',
      image: 'https://images.unsplash.com/photo-1594908900066-3f47337549d8?w=800', // Popcorn
      buttonText: 'Next',
    ),
    OnboardingData(
      title: 'Start Watching Now',
      description: 'Your next favorite movie is just one click away. Start your journey now!',
      image: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=800', // Cinema screen
      buttonText: 'Get Started',
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (c) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBlack,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final page = _pages[index];
              return _buildPage(page, index);
            },
          ),

          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                          (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? AppColors.primaryGold
                              : Colors.grey[700],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? 'Get Started'
                            : _pages[_currentPage].buttonText == 'Next'
                            ? 'Next'
                            : _pages[_currentPage].buttonText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: _goToLogin,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingData page, int index) {
    return Column(
      children: [
        const SizedBox(height: 60),

        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: DecorationImage(
                image: NetworkImage(page.image),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGold.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                page.image,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(
                  color: Colors.grey[800],
                  child: Icon(Icons.movie, size: 80, color: AppColors.primaryGold),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 30),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            page.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              height: 1.3,
            ),
          ),
        ),

        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            page.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textGrey,
              height: 1.6,
            ),
          ),
        ),

        const SizedBox(height: 120),
      ],
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final String image;
  final String buttonText;

  OnboardingData({
    required this.title,
    required this.description,
    required this.image,
    required this.buttonText,
  });
}