import 'package:flutter/material.dart';
import '../theme.dart';

class GradientHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool showBack;

  const GradientHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions,
    this.bottom,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  if (showBack)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 20),
                    )
                  else
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.menu_rounded,
                          color: Colors.white, size: 24),
                    ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600)),
                  ),
                  ...?actions,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 60, bottom: 20, right: 16),
              child: Text(subtitle,
                  style: const TextStyle(
                      color: Color(0xFFBFDBFE), fontSize: 13)),
            ),
            if (bottom != null) bottom!,
          ],
        ),
      ),
    );
  }
}
