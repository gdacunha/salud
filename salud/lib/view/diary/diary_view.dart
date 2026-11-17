import 'package:flutter/material.dart';
import '../../services/database_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/diary_summary_card.dart';
import '../../widgets/week_strip.dart';

class DiaryView extends StatefulWidget {
  const DiaryView({
    super.key,
    required this.refreshToken,
    required this.onAddFood,
  });

  /// Bump this to make the diary reload (e.g. after a new scan is logged).
  final int refreshToken;
  final VoidCallback onAddFood;

  @override
  State<DiaryView> createState() => _DiaryViewState();
}

class _DiaryViewState extends State<DiaryView> {
  /// Placeholder until the calorie goal is derived from the user's profile.
  static const double _calorieGoal = 2200;

  final _db = DatabaseHelper();
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
  List<ScannedProductRecord> _entries = [];
  Set<DateTime> _loggedDays = {};
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DiaryView old) {
    super.didUpdateWidget(old);
    if (old.refreshToken != widget.refreshToken) {
      _selected = DateUtils.dateOnly(DateTime.now()); // new logs land on today
      _load();
    }
  }

  Future<void> _load() async {
    final day = _selected;
    final entries = await _db.getScansForDay(day);
    final logged = await _db.getLoggedDays();
    final streak = await _db.getCurrentStreak();
    if (!mounted || day != _selected) return;
    setState(() {
      _entries = entries;
      _loggedDays = logged;
      _streak = streak;
    });
  }

  void _selectDay(DateTime day) {
    if (day == _selected) return;
    setState(() => _selected = day);
    _load();
  }

  /// Mean score (0–100) of everything logged that day. Unweighted for now.
  int? get _dailyScore {
    if (_entries.isEmpty) return null;
    final mean = _entries.map((e) => e.healthScore).reduce((a, b) => a + b) /
        _entries.length;
    return (mean * 100).round();
  }

  double _sum(String key) {
    var total = 0.0;
    for (final e in _entries) {
      final v = (e.getNutrients()[key] as num?)?.toDouble() ?? 0;
      total += v * e.servingGrams / 100.0;
    }
    return total;
  }

  DiaryTotals get _totals => DiaryTotals(
        kcal: _entries.fold(0.0, (s, e) => s + e.calories),
        protein: _sum('proteins'),
        carbs: _sum('carbohydrates'),
        fat: _sum('fat'),
        fiber: _sum('fiber'),
        sugar: _sum('sugars'),
        sodiumMg: _sum('sodium') * 1000, // stored in grams
      );

  // TODO: _logTitle ("Today's Log" / "Yesterday's Log" / "MMM d Log")
  // TODO: _openEntry -> food detail sheet + delete
  // TODO: overflow menu with "Clear All History" + confirm dialog

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: AppColors.background,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          media.padding.top + 8,
          16,
          media.padding.bottom + 110,
        ),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 0, 14),
            child: Text(
              'Diary',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                letterSpacing: -0.8,
              ),
            ),
          ),
          WeekStrip(
            selected: _selected,
            loggedDays: _loggedDays,
            onSelected: _selectDay,
          ),
          const SizedBox(height: 11),
          DiarySummaryCard(
            streak: _streak,
            score: _dailyScore,
            calorieGoal: _calorieGoal,
            totals: _totals,
          ),
          // TODO: FoodLogCard for the selected day's entries
        ],
      ),
    );
  }
}