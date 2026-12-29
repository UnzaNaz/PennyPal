import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// A magenta -> royal blue gradient AppBar, matching the rest of the
/// app's theme. Use this instead of a plain AppBar() on any screen that
/// needs a top bar with a back button/title.
///
/// v2: Material 3's AppBar applies its own tint/elevation overlay by
/// default (via surfaceTintColor + scrolledUnderElevation) and the
/// Android status bar area isn't automatically matched to a custom
/// gradient — both can show through as an unexpected color regardless
/// of what's in flexibleSpace. This version forces all of that off
/// explicitly so the gradient is the only thing that ever renders here.
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;

  const GradientAppBar({super.key, this.title, this.actions});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title != null
          ? Text(
              title!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            )
          : null,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0, // stops Material 3's auto-tint on scroll
      surfaceTintColor: Colors.transparent, // stops the default tint overlay
      shadowColor: Colors.transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
      actions: actions,
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppGradients.primary),
      ),
    );
  }
}
