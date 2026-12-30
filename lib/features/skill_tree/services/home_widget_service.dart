import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/services/reminder_service.dart';

const String kAndroidWidgetProviderName = 'SkillTreeWidgetProvider';

@pragma('vm:entry-point')
Future<void> homeWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null || uri.host != 'checkin') return;
  try {
    final repo = SkillTreeRepository();
    await repo.init();
    final trees = await repo.getAllTrees();
    if (trees.isEmpty) return;

    final settings = await repo.getSettings();
    final targetId = settings.activeTreeId;
    final tree = targetId == null
        ? trees.first
        : trees.firstWhere((t) => t.id == targetId, orElse: () => trees.first);

    // Check in the first unlocked unfinished node, or root if all mastered.
    final node = tree.nodes.firstWhere(
      (n) => !n.locked && n.level < n.maxLevel,
      orElse: () => tree.nodes.first,
    );
    recordPractice(tree, node.id);
    await repo.saveTree(tree);
    await HomeWidgetService.instance.syncTree(tree);
    await ReminderService.instance.syncDailyReminder(
      enabled: settings.remindersEnabled,
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
      activeTree: tree,
    );
  } catch (e) {
    debugPrint('HomeWidget background check-in failed: $e');
  }
}

class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();

  Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await HomeWidget.registerInteractivityCallback(
        homeWidgetBackgroundCallback,
      );
    } catch (e) {
      debugPrint('HomeWidgetService init skipped: $e');
    }
  }

  Future<void> syncTree(SkillTreeModel? tree) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      if (tree == null) {
        await HomeWidget.saveWidgetData<String>(
          'tree_name',
          'No active tree',
        );
        await HomeWidget.saveWidgetData<int>('progress_percent', 0);
        await HomeWidget.saveWidgetData<int>('streak_days', 0);
        await HomeWidget.saveWidgetData<bool>('checked_in_today', false);
      } else {
        final progress = computeProgress(tree);
        final todayIso = formatIsoDate(DateTime.now());
        await HomeWidget.saveWidgetData<String>('tree_name', tree.name);
        await HomeWidget.saveWidgetData<int>(
          'progress_percent',
          progress.completionPercent.round(),
        );
        await HomeWidget.saveWidgetData<int>('streak_days', tree.currentStreak);
        await HomeWidget.saveWidgetData<bool>(
          'checked_in_today',
          tree.lastPracticeDate == todayIso,
        );
      }
      await HomeWidget.updateWidget(androidName: kAndroidWidgetProviderName);
    } catch (e) {
      debugPrint('HomeWidgetService sync skipped: $e');
    }
  }
}
