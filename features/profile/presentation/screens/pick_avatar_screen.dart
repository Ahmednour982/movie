import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movies/core/constants/app_colors.dart';

class PickAvatarScreen extends StatelessWidget {
  const PickAvatarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final avatars = List.generate(9, (index) => 'https://i.pravatar.cc/150?img=${index + 1}');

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
          'Pick Avatar',
          style: GoogleFonts.poppins(
            color: AppColors.primaryGold,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: avatars.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.pop(context, index);
              },
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey[800]!, width: 2),
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundImage: NetworkImage(avatars[index]),
                  backgroundColor: Colors.grey[800],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}