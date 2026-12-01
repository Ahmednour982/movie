class OnboardingModel {
  final String image;
  final String title;
  final String description;
  final String buttonText;

  OnboardingModel({
    required this.image,
    required this.title,
    required this.description,
    required this.buttonText,
  });
}

final List<OnboardingModel> onboardingData = [
  OnboardingModel(
    image: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800',
    title: 'Find Your Next\nFavorite Movie Here',
    description: 'Discover a vast collection of movies from all genres, curated just for you.',
    buttonText: 'Explore Now',
  ),
  OnboardingModel(
    image: 'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=800',
    title: 'Discover Movies',
    description: 'Explore a wide collection of movies with detailed information, ratings, and reviews.',
    buttonText: 'Next',
  ),
  OnboardingModel(
    image: 'https://images.unsplash.com/photo-1440404653325-ab127d49abc1?w=800',
    title: 'Explore All Genres',
    description: 'From action to romance, find movies in every genre that matches your taste.',
    buttonText: 'Next',
  ),
  OnboardingModel(
    image: 'https://images.unsplash.com/photo-1485846234645-a62644f84728?w=800',
    title: 'Create Watchlists',
    description: 'Save movies to your watchlist and never miss the ones you want to watch.',
    buttonText: 'Next',
  ),
  OnboardingModel(
    image: 'https://images.unsplash.com/photo-1594909122845-11baa439b7bf?w=800',
    title: 'Rate, Review, and Learn',
    description: 'Share your thoughts and rate movies after watching them.',
    buttonText: 'Next',
  ),
  OnboardingModel(
    image: 'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800',
    title: 'Start Watching Now',
    description: 'Start your cinematic journey now and explore the world of movies.',
    buttonText: 'Start Watching Now',
  ),
];