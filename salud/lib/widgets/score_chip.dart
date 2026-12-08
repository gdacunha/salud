import 'package:flutter/material.dart';
import '../theme/app_color.dart';

class ScoreChip extends StatelessWidget {
  const ScoreChip({super.key, required this.band, this.fontSize = 15});

  /// One of Poor / Fair / Good / Excellent.
  final String band;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.band(band);
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        band,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: c.fg,
          height: 1,
        ),
      ),
    );
  }
}
