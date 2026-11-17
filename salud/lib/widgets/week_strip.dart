import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Sun–Sat strip for the week containing [selected]. Days with logged food get
/// an orange letter badge; the selected day is a teal circle.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.selected,
    required this.loggedDays,
    required this.onSelected,
  });

  final DateTime selected;
  final Set<DateTime> loggedDays;
  final ValueChanged<DateTime> onSelected;

  static const _letters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  Widget build(BuildContext context) {
    final sel = DateUtils.dateOnly(selected);
    final sunday = DateTime(sel.year, sel.month, sel.day - (sel.weekday % 7));

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Row(
        children: List.generate(7, (i) {
          final day = DateTime(sunday.year, sunday.month, sunday.day + i);
          final isSelected = day == sel;
          final isLogged = loggedDays.contains(day);
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(day),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppColors.teal : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 21,
                        height: 21,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (!isSelected && isLogged)
                              ? AppColors.orangeSoft
                              : Colors.transparent,
                        ),
                        child: Text(
                          _letters[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1,
                            color: isSelected
                                ? Colors.white
                                : (isLogged ? AppColors.orange : AppColors.ink),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                          color: isSelected ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
