import 'package:flutter/material.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({
    super.key,
    required this.tree,
    this.weeks = 12,
    this.today,
    this.surfaceColor = AppColors.surfaceCard,
  });

  final SkillTreeModel tree;
  final int weeks;
  final DateTime? today;
  final Color surfaceColor;

  Color _cellColor(int count) {
    if (count <= 0) return Colors.white10;
    if (count == 1) return AppColors.veteranRing.withValues(alpha: 0.35);
    if (count == 2) return AppColors.veteranRing.withValues(alpha: 0.65);
    return AppColors.veteranRing;
  }

  @override
  Widget build(BuildContext context) {
    final counts = getPracticeCountMap(tree);
    final now = today ?? DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final totalDays = weeks * 7;
    final startDate = todayDate.subtract(Duration(days: totalDays - 1));
    final totalCheckIns = counts.values.fold<int>(0, (sum, v) => sum + v);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Activity ($weeks weeks)',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$totalCheckIns check-ins',
                style: const TextStyle(
                  color: AppColors.veteranAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              children: List.generate(weeks, (weekIndex) {
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Column(
                    children: List.generate(7, (dayIndex) {
                      final offset = weekIndex * 7 + dayIndex;
                      final date = startDate.add(Duration(days: offset));
                      final iso = formatIsoDate(date);
                      final count = counts[iso] ?? 0;
                      return Tooltip(
                        message: count == 0
                            ? '$iso: No practice'
                            : '$iso: $count check-in(s)',
                        child: Container(
                          width: 11,
                          height: 11,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: _cellColor(count),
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
        ],
      ),
    );
  }
}
