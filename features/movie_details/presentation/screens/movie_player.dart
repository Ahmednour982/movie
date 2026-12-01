import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:movies/features/movie_details/presentation/screens/movie_player_mobile.dart';

/// Factory function - بيختار الـ Player المناسب حسب الجهاز
Widget buildMoviePlayer({
  required int movieId,
  required String movieTitle,
  required Map<String, String> servers,
  required String selectedServer,
  required Function(String) onServerChanged,
}) {
  // لو شغال على الويندوز، نفتح الفيلم في المتصفح الافتراضي
  if (defaultTargetPlatform == TargetPlatform.windows) {
    return _DesktopPlayer(
      movieId: movieId,
      movieTitle: movieTitle,
      servers: servers,
      selectedServer: selectedServer,
      onServerChanged: onServerChanged,
    );
  }

  // لو شغال على أي جهاز تاني (Android, iOS, Mac, Linux)
  return MoviePlayerMobile(
    movieId: movieId,
    movieTitle: movieTitle,
    servers: servers,
    selectedServer: selectedServer,
    onServerChanged: onServerChanged,
  );
}

/// نسخة الويندوز - بتفتح الفيلم في المتصفح الخارجي
class _DesktopPlayer extends StatelessWidget {
  final int movieId;
  final String movieTitle;
  final Map<String, String> servers;
  final String selectedServer;
  final Function(String) onServerChanged;

  const _DesktopPlayer({
    required this.movieId,
    required this.movieTitle,
    required this.servers,
    required this.selectedServer,
    required this.onServerChanged,
  });

  String _getServerUrl() {
    return servers[selectedServer]!
        .replaceAll('{id}', movieId.toString());
  }

  Future<void> _openInBrowser(BuildContext context) async {
    final url = Uri.parse(_getServerUrl());
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open browser'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0A0A),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.movie_creation,
                size: 100,
                color: const Color(0xFFD4AF37),
              ),
              const SizedBox(height: 24),
              Text(
                movieTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Select a server and click below to watch the movie in your browser',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              // Server Selector
              Text(
                'Choose Server:',
                style: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: servers.keys.map((server) {
                  final isSelected = server == selectedServer;
                  return ChoiceChip(
                    label: Text(server),
                    selected: isSelected,
                    onSelected: (_) => onServerChanged(server),
                    selectedColor: const Color(0xFFD4AF37),
                    backgroundColor: Colors.grey[800],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 30),

              // Watch Button
              ElevatedButton.icon(
                onPressed: () => _openInBrowser(context),
                icon: const Icon(Icons.play_arrow, size: 28),
                label: const Text(
                  'Open in Browser',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'The movie will open in your default browser (Chrome/Edge)',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}