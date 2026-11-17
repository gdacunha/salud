import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'calorie_ring.dart';

class DiaryTotals {
  const DiaryTotals({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.sodiumMg,
  });

  final double kcal, protein, carbs, fat, fiber, sugar, sodiumMg;
}

/// Swipeable summary card: page 1 is streak / calorie ring / daily score.
class DiarySummaryCard extends StatefulWidget {
  const DiarySummaryCard({
    super.key,
    required this.streak,
    required this.score,
    required this.calorieGoal,
    required this.totals,
  });

  final int streak;

  /// Mean 0–100 score of the day's foods, or null if nothing is logged.
  final int? score;
  final double calorieGoal;
  final DiaryTotals totals;

  @override
  State<DiarySummaryCard> createState() => _DiarySummaryCardState();
}

class _DiarySummaryCardState extends State<DiarySummaryCard> {
  static const _pageCount = 4;
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.totals;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 100,
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                _SummaryPage(
                  streak: widget.streak,
                  score: widget.score,
                  kcal: t.kcal,
                  goal: widget.calorieGoal,
                ),
                _StatsPage(items: [
                  ('Protein', '${t.protein.round()} g'),
                  ('Carbs', '${t.carbs.round()} g'),
                  ('Fat', '${t.fat.round()} g'),
                ]),
                _StatsPage(items: [
                  ('Fiber', '${t.fiber.round()} g'),
                  ('Sugar', '${t.sugar.round()} g'),
                  ('Sodium', '${t.sodiumMg.round()} mg'),
                ]),
                const _ComingSoonPage(label: 'Goals'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pageCount, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _page ? Colors.black : const Color(0xFFC7C7CC),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SummaryPage extends StatelessWidget {
  const _SummaryPage({
    required this.streak,
    required this.score,
    required this.kcal,
    required this.goal,
  });

  final int streak;
  final int? score;
  final double kcal;
  final double goal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Stat(
            value: '$streak',
            label: 'Streak',
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.orange,
            iconBg: AppColors.orangeSoft,
          ),
        ),
        CalorieRing(consumed: kcal, goal: goal),
        Expanded(
          child: _Stat(
            value: score?.toString() ?? '–',
            label: 'Score',
            icon: Icons.star_rounded,
            iconColor: AppColors.green,
            iconBg: AppColors.greenSoft,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });

  final String value, label;
  final IconData icon;
  final Color iconColor, iconBg;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
                height: 1.1,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(shape: BoxShape.circle, color: iconBg),
              child: Icon(icon, size: 18, color: iconColor),
            ),
          ],
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}

class _StatsPage extends StatelessWidget {
  const _StatsPage({required this.items});
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (label, value) in items)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ComingSoonPage extends StatelessWidget {
  const _ComingSoonPage({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label · coming soon',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryText,
        ),
      ),
    );
  }
}
