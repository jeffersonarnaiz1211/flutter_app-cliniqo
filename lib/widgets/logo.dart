import 'package:flutter/material.dart';

import '../theme.dart';

/// The Cliniqo logo and name.
///
/// WEEK 14 - Assets: the picture comes from assets/images/logo.png, which is
/// registered in pubspec.yaml and shown with Image.asset.
class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ExcludeSemantics: the name next to it already tells a screen reader
        // what this is, so the picture should not be read out twice.
        ExcludeSemantics(
          // ClipRRect rounds the square image's corners.
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/logo.png',
              width: 44,
              height: 44,
              // The image is 192 px so it stays sharp on high-density screens.
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Cliniqo',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
