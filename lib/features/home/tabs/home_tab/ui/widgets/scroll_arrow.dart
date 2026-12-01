import 'package:flutter/material.dart';
import '../../../../../../core/theming/theming_colors.dart';

class ScrollArrow extends StatelessWidget {
  final bool visible;
  final IconData icon;
  final VoidCallback onTap;
  final Color? backgroundColor;

  const ScrollArrow({
    required this.visible,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: !visible,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              fontWeight: .bold,
              color: ThemingColors.primaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
