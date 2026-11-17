import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../services/health_score_calculator.dart';
import '../theme/app_colors.dart';
import 'score_chip.dart';

/// Bottom sheet for a logged food. Pops with `'delete'` if the user removes it.
Future<String?> showFoodDetailSheet(
  BuildContext context,
  ScannedProductRecord record,
) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FoodDetailSheet(record: record),
  );
}

class _FoodDetailSheet extends StatelessWidget {
  const _FoodDetailSheet({required this.record});
  final ScannedProductRecord record;

  @override
  Widget build(BuildContext context) {
    final n = record.getNutrients();
    String g(String key, {String unit = 'g', double scale = 1}) {
      final v = (n[key] as num?)?.toDouble();
      return v == null ? '–' : '${(v * scale).toStringAsFixed(1)} $unit';
    }

    final band = HealthScoreCalculator.getScoreDescription(record.healthScore);
    final score = (record.healthScore * 100).round();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC7C7CC),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                record.productName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              if (record.brand != null && record.brand!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    record.brand!,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ScoreChip(band: band),
                  const SizedBox(width: 10),
                  Text(
                    '$score / 100',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Card(
                title:
                    'Logged · ${record.servingGrams.round()} g · ${record.calories.round()} kcal',
                rows: [
                  ('Calories', g('energyKCal', unit: 'kcal')),
                  ('Protein', g('proteins')),
                  ('Carbs', g('carbohydrates')),
                  ('Sugars', g('sugars')),
                  ('Fat', g('fat')),
                  ('Fiber', g('fiber')),
                  ('Sodium', g('sodium', unit: 'mg', scale: 1000)),
                ],
                footnote: 'Nutrition values are per 100 g',
              ),
              if (record.ingredientsText != null &&
                  record.ingredientsText!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ingredients',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        record.ingredientsText!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton(
                  color: AppColors.band('Poor').bg,
                  borderRadius: BorderRadius.circular(22),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onPressed: () => Navigator.pop(context, 'delete'),
                  child: Text(
                    'Remove from diary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.band('Poor').fg,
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

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.rows, this.footnote});
  final String title;
  final List<(String, String)> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.secondaryText)),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink)),
                ],
              ),
            ),
          if (footnote != null) ...[
            const SizedBox(height: 6),
            Text(footnote!,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.secondaryText)),
          ],
        ],
      ),
    );
  }
}
