import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ActionButton extends StatelessWidget {
  final String? svgPath;
  final String title;
  final VoidCallback onPressed;
  final Widget? child;

  const ActionButton(
      {super.key,
      this.svgPath,
      required this.title,
      required this.onPressed,
      this.child});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            svgPath != null
                ? SvgPicture.asset(
                    svgPath!,
                    width: 24,
                    height: 24,
                    colorFilter: const ColorFilter.mode(
                      Colors.black,
                      BlendMode.srcIn,
                    ),
                  )
                : const SizedBox.shrink(),
            child ?? const SizedBox.shrink(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Text(
                  title,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    color: Color(0xFF1B1E28),
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.50,
                  ),
                ),
              ),
            ),
            Transform.flip(
              flipX: true,
              child: SvgPicture.asset(
                'assets/back_arrow.svg',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
