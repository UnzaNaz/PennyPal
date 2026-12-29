import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Decorative header for Login/Register: gradient logo badge, gold coin
/// icons, a sparkle accent, and a coin emoji baked right into the title
/// for a playful, money-themed feel instead of plain text.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(top: -6, right: 46, child: _coin(30)),
          Positioned(top: 58, right: -6, child: _coin(18)),
          Positioned(
            top: 6,
            right: 96,
            child: Icon(Icons.auto_awesome_rounded,
                color: AppColors.gold.withOpacity(0.8), size: 16),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 68,
                  width: 68,
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.magenta.withOpacity(0.30),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.savings_rounded,
                      color: Colors.white, size: 32),
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(width: 6),
                    const Text('🪙', style: TextStyle(fontSize: 22)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A small matte-gold coin icon in a soft gradient badge — the
  /// recurring "money" motif scattered around the auth header.
  Widget _coin(double size) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        gradient: AppGradients.gold,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.monetization_on_rounded,
        color: Colors.white.withOpacity(0.85),
        size: size * 0.62,
      ),
    );
  }
}
