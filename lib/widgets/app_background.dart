import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Reusable decorative canvas: soft, low-opacity color blobs (magenta,
/// royal blue, pink, gold) scattered behind content. Wrap any screen's
/// body with this instead of a flat background color, to keep the same
/// "colorful, creative" backdrop consistent everywhere — auth screens,
/// dashboard, and every module we add later.
///
/// Usage:
///   Scaffold(body: AppBackground(child: SafeArea(child: ...)))
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          Positioned(
            top: -70,
            left: -50,
            child: _blob(180, AppColors.magenta.withOpacity(0.08)),
          ),
          Positioned(
            top: 140,
            right: -80,
            child: _blob(220, AppColors.royalBlue.withOpacity(0.07)),
          ),
          Positioned(
            bottom: -90,
            left: -60,
            child: _blob(200, AppColors.blush.withOpacity(0.20)),
          ),
          Positioned(
            bottom: 60,
            right: -40,
            child: _blob(110, AppColors.gold.withOpacity(0.16)),
          ),
          child,
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
