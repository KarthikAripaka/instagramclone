// lib/widgets/top_bar.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onMessageTap;
  final VoidCallback? onAddTap;

  const TopBar({
    super.key,
    this.onNotificationTap,
    this.onMessageTap,
    this.onAddTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      toolbarHeight: 44,
      centerTitle: true,
      leading: IconButton(
        onPressed: onAddTap ?? () => _showComingSoon(context),
        icon: const Icon(
          Iconsax.add,
          size: 28,
          color: Colors.black,
        ),
        padding: const EdgeInsets.only(left: 10),
        constraints: const BoxConstraints(),
      ),
      title: Text(
        'Instagram',
        style: GoogleFonts.dancingScript(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: Colors.black,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        IconButton(
          onPressed: onNotificationTap ??
              () => _showComingSoon(context),
          icon: const Icon(
            Iconsax.heart,
            size: 26,
            color: Colors.black,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          constraints: const BoxConstraints(),
        ),
        IconButton(
          onPressed: onMessageTap ?? () => _showComingSoon(context),
          icon: const Icon(
            Iconsax.send_2,
            size: 26,
            color: Colors.black,
          ),
          padding: const EdgeInsets.only(left: 8, right: 16),
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '🚧 This feature is coming soon!',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFF262626),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
