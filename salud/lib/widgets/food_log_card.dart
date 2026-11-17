import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../services/health_score_calculator.dart';
import '../theme/app_colors.dart';
import 'score_chip.dart';

class FoodLogCard extends StatelessWidget {
  const FoodLogCard({
    super.key,
    required this.title,
    required this.entries,
    required this.onEntryTap,
    required this.onAddFood,
  });

  final String title;
  final List<ScannedProductRecord> entries;
  final ValueChanged<ScannedProductRecord> onEntryTap;
  final VoidCallback onAddFood;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 22),
              child: Center(
                child: Text(
                  'Nothing logged yet',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < entries.length; i++) ...[
              _EntryRow(record: entries[i], onTap: () => onEntryTap(entries[i])),
              if (i != entries.length - 1)
                const Divider(height: 1, thickness: 1, color: AppColors.divider),
            ],
          const SizedBox(height: 14),
          if (entries.isNotEmpty)
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
          if (entries.isNotEmpty) const SizedBox(height: 14),
          _AddFoodButton(onTap: onAddFood),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.record, required this.onTap});
  final ScannedProductRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final band = HealthScoreCalculator.getScoreDescription(record.healthScore);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      ScoreChip(band: band),
                      const SizedBox(width: 12),
                      Text(
                        '${record.calories.round()} cals',
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 26,
              color: Color(0xFFAEAEB2),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddFoodButton extends StatelessWidget {
  const _AddFoodButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.teal,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: const Icon(Icons.add_rounded,
                    size: 18, color: AppColors.teal),
              ),
              const SizedBox(width: 8),
              const Text(
                'Add Food',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
