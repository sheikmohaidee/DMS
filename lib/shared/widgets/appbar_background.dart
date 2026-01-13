// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';

Widget AppBarBackGround(BuildContext context, double height) {
  return Container(
    height: height,
    decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(height > 180 ? 25 : 18),
            bottomLeft: Radius.circular(height > 180 ? 25 : 18)),
        gradient: LinearGradient(
            colors: const <Color>[
              Color(0xDA212121),
              Color(0x8F424242),
            ],
            begin: Alignment.bottomCenter,
            end: height > 180 ? const Alignment(1, -6) : const Alignment(3, -9),
            tileMode: TileMode.mirror)),
  );
}

Widget ShopAppBarBackGround(BuildContext context, double height) {
  final screenWidth = MediaQuery.of(context).size.width;

  return Stack(
    children: [
      Container(
        height: height,
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(25),
                bottomLeft: Radius.circular(25)),
            gradient: LinearGradient(
                colors: <Color>[
                  Color(0xDA212121),
                  Color(0x8F424242),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment(1, -6),
                tileMode: TileMode.mirror)),
      ),
      Positioned(
        top: 48,
        child: ClipPath(
          clipper: WaveClipper(),
          child: Container(
            height: 174,
            width: screenWidth, // account for padding
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: <Color>[
                    AppTheme.productCardButtonActiveColor,
                    const Color(0xFFEAFBF6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  tileMode: TileMode.mirror),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(25)),
            ),
          ),
        ),
      ),
    ],
  );
}

// Custom clipper for wave top
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const waveCount = 10;
    final waveWidth = size.width / waveCount;
    final path = Path()..moveTo(0, 0);

    for (int i = 0; i < waveCount; i++) {
      path.quadraticBezierTo(
        waveWidth * i + waveWidth / 2,
        33, // ⬆️ Increased from 20 to 40 for taller waves
        waveWidth * (i + 1),
        0,
      );
    }

    path.lineTo(size.width, 180); // Match this to wave height
    path.lineTo(0, 180);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
