import 'package:flutter/material.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({
    super.key,
    required this.tree,
    this.weeks,
    this.today,
    this.surfaceColor,
    this.borderColor,
    this.emptyCellColor,
  });

  final SkillTreeModel tree;
  final int? weeks;
  final DateTime? today;
  final Color? surfaceColor;
  final Color? borderColor;
  final Color? emptyCellColor;

  Color _cellColor(int count, Color emptyColor) {
    if (count <= 0) return emptyColor;
    if (count == 1) return AppColors.veteranRing.withValues(alpha: 0.42);
    if (count == 2) return AppColors.veteranRing.withValues(alpha: 0.72);
    return AppColors.veteranRing;
  }

  @override
  Widget build(BuildContext context) {
    final counts = getPracticeCountMap(tree);
    final now = today ?? DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final totalCheckIns = counts.values.fold<int>(0, (sum, v) => sum + v);
    final checkInLabel =
        totalCheckIns == 1 ? '1 check-in' : '$totalCheckIns check-ins';
    final cardColor = surfaceColor ?? AppColors.surfaceCard;
    final strokeColor = borderColor ?? AppColors.borderSubtle;
    final emptyColor = emptyCellColor ?? AppPalette.classic.emptyCell;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: strokeColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double cellSize = 12;
          const double cellGap = 4;
          const double colStep = cellSize + cellGap;
          final fittedWeeks =
              weeks ?? ((constraints.maxWidth + cellGap) ~/ colStep).clamp(8, 22);
          final totalDays = fittedWeeks * 7;
          final startDate = todayDate.subtract(Duration(days: totalDays - 1));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Activity ($fittedWeeks weeks)',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    checkInLabel,
                    style: const TextStyle(
                      color: AppColors.veteranAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(fittedWeeks, (weekIndex) {
                    return Padding(
                      padding: EdgeInsets.only(
                        right: weekIndex == fittedWeeks - 1 ? 0 : cellGap,
                      ),
                      child: Column(
                        children: List.generate(7, (dayIndex) {
                          final offset = weekIndex * 7 + dayIndex;
                          final date = startDate.add(Duration(days: offset));
                          final iso = formatIsoDate(date);
                          final count = counts[iso] ?? 0;
                          return Tooltip(
                            message: count == 0
                                ? '$iso: No practice'
                                : '$iso: $count check-in${count == 1 ? '' : 's'}',
                            child: Container(
                              width: cellSize,
                              height: cellSize,
                              margin: EdgeInsets.only(
                                bottom: dayIndex == 6 ? 0 : cellGap,
                              ),
                              decoration: BoxDecoration(
                                color: _cellColor(count, emptyColor),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Less',
                    style: TextStyle(color: Color(0xFF7B87B8), fontSize: 10),
                  ),
                  const SizedBox(width: 4),
                  for (final level in const [0, 1, 2, 3])
                    Container(
                      width: 9,
                      height: 9,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: _cellColor(level, emptyColor),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Text(
                    'More',
                    style: TextStyle(color: Color(0xFF7B87B8), fontSize: 10),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
