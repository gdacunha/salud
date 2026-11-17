import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../services/database_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/diary_summary_card.dart';
import '../../widgets/food_detail_sheet.dart';
import '../../widgets/food_log_card.dart';
import '../../widgets/glass.dart';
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

  String get _logTitle {
    final today = DateUtils.dateOnly(DateTime.now());
    if (_selected == today) return "Today's Log";
    if (_selected == DateTime(today.year, today.month, today.day - 1)) {
      return "Yesterday's Log";
    }
    return '${DateFormat('MMM d').format(_selected)} Log';
  }

  Future<void> _openEntry(ScannedProductRecord record) async {
    final result = await showFoodDetailSheet(context, record);
    if (result == 'delete' && record.id != null) {
      await _db.deleteScan(record.id!);
      await _load();
    }
  }

  Future<void> _showMenu() async {
    final action = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, 'clear'),
            child: const Text('Clear All History'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (action == 'clear') await _confirmClear();
  }

  Future<void> _confirmClear() async {
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Clear History'),
        content: const Text('Delete all logged foods? This can\'t be undone.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.clearAllScans();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: AppColors.background,
      child: ListView(
        // Extra bottom padding so the last card can scroll above (and under)
        // the floating glass tab bar.
        padding: EdgeInsets.fromLTRB(
          16,
          media.padding.top + 8,
          16,
          media.padding.bottom + 110,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Diary',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    letterSpacing: -0.8,
                  ),
                ),
                GestureDetector(
                  onTap: _showMenu,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: GlassContainer(
                      borderRadius: 22,
                      blur: 16,
                      child: Center(
                        child: Icon(
                          Icons.more_horiz_rounded,
                          size: 26,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
          const SizedBox(height: 11),
          FoodLogCard(
            title: _logTitle,
            entries: _entries,
            onEntryTap: _openEntry,
            onAddFood: widget.onAddFood,
          ),
        ],
      ),
    );
  }
}
