class MovieModel {
  final int id;
  final String title;
  final String posterImage;
  final String backdropImage;
  final double rating;
  final String year;
  final String genre;
  final String tagline;
  final String overview;
  final int duration;
  final int likes;
  final List<String> screenshots;
  final List<CastMember> cast;
  final String trailerKey;

  MovieModel({
    required this.id,
    required this.title,
    required this.posterImage,
    required this.backdropImage,
    required this.rating,
    required this.year,
    required this.genre,
    required this.tagline,
    required this.overview,
    required this.duration,
    required this.likes,
    required this.screenshots,
    required this.cast,
    this.trailerKey = '',
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown Movie',
      posterImage: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : 'https://via.placeholder.com/500x750?text=No+Image',
      backdropImage: json['backdrop_path'] != null
          ? 'https://image.tmdb.org/t/p/original${json['backdrop_path']}'
          : 'https://via.placeholder.com/1920x1080?text=No+Image',
      rating: (json['vote_average'] ?? 0).toDouble(),
      year: json['release_date'] != null && json['release_date'].toString().length >= 4
          ? json['release_date'].toString().substring(0, 4)
          : '2024',
      genre: 'Movie',
      tagline: json['tagline'] ?? '',
      overview: json['overview'] ?? 'No description available.',
      duration: json['runtime'] ?? 0,
      likes: (json['vote_count'] ?? 0) ~/ 10,
      screenshots: [],
      cast: [],
    );
  }

  factory MovieModel.fromJsonFull(Map<String, dynamic> json) {
    String trailerKey = '';
    if (json['videos'] != null && json['videos']['results'] != null) {
      for (var video in json['videos']['results']) {
        if (video['site'] == 'YouTube' && video['type'] == 'Trailer') {
          trailerKey = video['key'] ?? '';
          break;
        }
      }
    }

    List<String> screenshots = [];
    if (json['images'] != null && json['images']['backdrops'] != null) {
      screenshots = (json['images']['backdrops'] as List)
          .take(5)
          .map((img) => 'https://image.tmdb.org/t/p/w500${img['file_path']}')
          .toList();
    }

    List<CastMember> cast = [];
    if (json['credits'] != null && json['credits']['cast'] != null) {
      cast = (json['credits']['cast'] as List)
          .take(10)
          .map((c) => CastMember(
        name: c['name'] ?? 'Unknown',
        image: c['profile_path'] != null
            ? 'https://image.tmdb.org/t/p/w200${c['profile_path']}'
            : '',
      ))
          .toList();
    }

    String genreName = 'Movie';
    if (json['genres'] != null && (json['genres'] as List).isNotEmpty) {
      genreName = json['genres'][0]['name'] ?? 'Movie';
    }

    return MovieModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown Movie',
      posterImage: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : 'https://via.placeholder.com/500x750?text=No+Image',
      backdropImage: json['backdrop_path'] != null
          ? 'https://image.tmdb.org/t/p/original${json['backdrop_path']}'
          : 'https://via.placeholder.com/1920x1080?text=No+Image',
      rating: (json['vote_average'] ?? 0).toDouble(),
      year: json['release_date'] != null && json['release_date'].toString().length >= 4
          ? json['release_date'].toString().substring(0, 4)
          : '2024',
      genre: genreName,
      tagline: json['tagline'] ?? '',
      overview: json['overview'] ?? 'No description available.',
      duration: json['runtime'] ?? 0,
      likes: (json['vote_count'] ?? 0) ~/ 10,
      screenshots: screenshots,
      cast: cast,
      trailerKey: trailerKey,
    );
  }
}

class CastMember {
  final String name;
  final String image;
  CastMember({required this.name, required this.image});
}