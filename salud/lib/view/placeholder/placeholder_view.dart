import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class PlaceholderView extends StatelessWidget {
  const PlaceholderView({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  letterSpacing: -0.8,
                ),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Coming soon',
                    style: TextStyle(
                      fontSize: 17,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
