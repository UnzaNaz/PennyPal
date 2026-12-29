import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// "Rs" text prefix for amount fields, used instead of a currency icon
/// glyph — avoids the ambiguity of icons like Icons.currency_rupee_rounded
/// (₹), which is India's Rupee sign, not Pakistan's.
class RsPrefix extends StatelessWidget {
  const RsPrefix({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 4),
      child: Center(
        widthFactor: 1,
        child: Text(
          'Rs',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
