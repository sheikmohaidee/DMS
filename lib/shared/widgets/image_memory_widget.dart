import 'dart:convert';
import 'package:beez_dms/core/utils/utility.dart';
import 'package:flutter/material.dart';

class ImageMemoryWidget extends StatelessWidget {
  final String image;
  final String? name;
  final BoxFit fit;
  final double radius;
  final double height;
  final double width;
  final bool? boldInitials;
  final bool? whiteBackground;

  const ImageMemoryWidget(
      {super.key,
      required this.image,
      this.name,
      this.fit = BoxFit.cover,
      required this.radius,
      required this.width,
      required this.height,
      this.boldInitials,
      this.whiteBackground});

  @override
  Widget build(BuildContext context) {
    final text = name ?? image;
    if (image.isEmpty) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color:
              whiteBackground ?? false ? Colors.white : const Color(0xC8F5F5F5),
        ),
        child: Center(
          child: Text(
            Utility.getInitials(text),
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: boldInitials ?? false ? 24 : 16,
                color: Colors.black54),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.memory(
        base64Decode(image.split(',').last),
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: const Color(0xC8F5F5F5),
            ),
            child: const Icon(
              Icons.error,
              size: 50,
            ),
          );
        },
      ),
    );
  }
}
