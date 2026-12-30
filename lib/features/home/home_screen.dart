import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphx/graphx.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/home/widgets/activity_heatmap.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_state.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/graphx/skill_tree_graphics.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/community_gallery_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/node_detail_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/tree_dialogs.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _shareKey = GlobalKey();
  final SkillTreeSceneController _sceneController = SkillTreeSceneController();

  @override
  void initState() {
    super.initState();
    context.read<SkillTreeBloc>().add(LoadInitialTreeData());
  }

  Future<void> _showSettingsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return BlocBuilder<SkillTreeBloc, SkillTreeState>(
          builder: (context, state) {
            final time = TimeOfDay(
              hour: state.reminderHour,
              minute: state.reminderMinute,
            );
            final timeText = time.format(context);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Settings & Reminders',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Oxanium',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: state.remindersEnabled,
                      activeThumbColor: AppColors.accentAmber,
                      title: const Text(
                        'Daily Streak Reminder',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                      subtitle: Text(
                        state.remindersEnabled
                            ? 'Evening nudge at $timeText if you haven\'t checked in'
                            : 'Get an opt-in nudge when your streak is at risk',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      onChanged: (enabled) {
                        context.read<SkillTreeBloc>().add(
                          ToggleReminders(enabled),
                        );
                      },
                    ),
                    ListTile(
                      enabled: state.remindersEnabled,
                      leading: const Icon(
                        Icons.schedule,
                        color: AppColors.accentAmber,
                      ),
                      title: const Text(
                        'Reminder Time',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                      trailing: Text(
                        timeText,
                        style: const TextStyle(
                          color: AppColors.accentAmber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: !state.remindersEnabled
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: time,
                              );
                              if (picked != null && context.mounted) {
                                context.read<SkillTreeBloc>().add(
                                  SetReminderTime(
                                    hour: picked.hour,
                                    minute: picked.minute,
                                  ),
                                );
                              }
                            },
                    ),
                    SwitchListTile(
                      value: state.oledMode,
                      activeThumbColor: AppColors.accentAmber,
                      title: const Text(
                        'OLED Black Theme',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                      subtitle: const Text(
                        'Saved across restarts',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      onChanged: (_) {
                        context.read<SkillTreeBloc>().add(ToggleOledTheme());
                      },
                    ),
                    const Divider(color: Colors.white12),
                    const ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.widgets_outlined,
                        color: AppColors.rookieAccent,
                      ),
                      title: Text(
                        'Home-Screen Widget',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                      subtitle: Text(
                        'Add "libre_skill_tree" from your Android launcher widgets for % mastered, streak, and one-tap check-in.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _shareTreeImage(String treeName) async {
    try {
      final RenderRepaintBoundary? boundary =
          _shareKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getTemporaryDirectory();
      final imagePath = await File('${directory.path}/skill_tree.png').create();
      await imagePath.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(imagePath.path)],
          text:
              'Check out my "$treeName" skill tree built with Libre SkillTree!',
        ),
      );
    } catch (e) {
      debugPrint('Error sharing image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBackground,
      body: BlocBuilder<SkillTreeBloc, SkillTreeState>(
        builder: (context, state) {
          final activeTree = state.activeTree;
          final pageBg =
              state.oledMode ? Colors.black : AppColors.appBackground;
          final cardBg =
              state.oledMode ? const Color(0xFF11131C) : AppColors.surfaceCard;
          if (activeTree == null) {
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_tree,
                        size: 64,
                        color: AppColors.accentAmber,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Libre SkillTree',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Oxanium',
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Turn your goals into a visual, interactive roadmap with checklists, streaks, and prerequisites.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () => showCreateTreeDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Create or Pick Template'),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.accentAmber,
                        ),
                        onPressed: () => showCommunityGallerySheet(context),
                        icon: const Icon(Icons.explore),
                        label: const Text('Browse Community Roadmaps'),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                        onPressed: () => showImportJsonDialog(context),
                        icon: const Icon(Icons.file_upload),
                        label: const Text('Import JSON Roadmap'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final progress = computeProgress(activeTree);
          final todayIso = formatIsoDate(DateTime.now());
          final focusNodes = activeTree.nodes
              .where((n) => !n.locked && n.level < n.maxLevel)
              .take(8)
              .toList();

          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Overview',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Oxanium',
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Reminders & settings',
                        onPressed: () => _showSettingsSheet(context),
                        icon: Icon(
                          state.remindersEnabled
                              ? Icons.notifications_active
                              : Icons.notifications_none,
                          color: state.remindersEnabled
                              ? AppColors.accentAmber
                              : Colors.white,
                        ),
                      ),
                      IconButton(
                        tooltip: state.oledMode
                            ? 'Switch to Classic Indigo'
                            : 'Switch to OLED Black',
                        onPressed: () =>
                            context.read<SkillTreeBloc>().add(ToggleOledTheme()),
                        icon: Icon(
                          state.oledMode
                              ? Icons.dark_mode
                              : Icons.light_mode_outlined,
                          color: state.oledMode
                              ? AppColors.accentAmber
                              : Colors.white,
                        ),
                      ),
                      IconButton(
                        tooltip: 'New tree',
                        onPressed: () => showCreateTreeDialog(context),
                        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                      ),
                      IconButton(
                        tooltip: 'Export / import JSON',
                        onPressed: () => showExportTreeDialog(context, activeTree),
                        icon: const Icon(Icons.import_export, color: Colors.white),
                      ),
                      IconButton(
                        tooltip: 'Share tree image',
                        onPressed: () => _shareTreeImage(activeTree.name),
                        icon: const Icon(Icons.share, color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // Multi-tree selector chips
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.trees.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final tree = state.trees[index];
                      final selected = tree.id == activeTree.id;
                      return ChoiceChip(
                        label: Text(tree.name),
                        selected: selected,
                        selectedColor: AppColors.accentOrange,
                        backgroundColor: AppColors.surfaceCard,
                        labelStyle: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.accentAmber
                              : Colors.white24,
                        ),
                        onSelected: (_) {
                          context.read<SkillTreeBloc>().add(SelectTree(tree.id));
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // Progress & streak summary card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.surfaceCard, AppColors.surfaceElevated],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${progress.completionPercent.toStringAsFixed(0)}% Mastered',
                              style: const TextStyle(
                                color: AppColors.accentAmber,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Oxanium',
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundDark,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.local_fire_department,
                                    color: AppColors.accentOrange,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${activeTree.currentStreak}d (best ${activeTree.longestStreak}d)',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress.completionPercent / 100.0,
                            minHeight: 8,
                            backgroundColor: AppColors.backgroundDark,
                            color: AppColors.veteranRing,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            _StatPill(
                              label: 'Rookie',
                              value: progress.rookieCount,
                              color: AppColors.rookieRing,
                            ),
                            _StatPill(
                              label: 'Veteran',
                              value: progress.veteranCount,
                              color: AppColors.veteranRing,
                            ),
                            _StatPill(
                              label: 'Master',
                              value: progress.masteredCount,
                              color: AppColors.masterRing,
                            ),
                            if (activeTree.enforceLocks)
                              _StatPill(
                                label: 'Locked',
                                value: progress.lockedCount,
                                color: AppColors.lockedBorder,
                              ),
                            if (progress.totalChecklistItems > 0)
                              _StatPill(
                                label: 'Tasks',
                                value: progress.doneChecklistItems,
                                suffix: '/${progress.totalChecklistItems}',
                                color: AppColors.accentAmber,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Activity Heatmap
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ActivityHeatmap(
                    tree: activeTree,
                    weeks: 12,
                    surfaceColor: cardBg,
                  ),
                ),
                const SizedBox(height: 10),

                // Shareable tree preview
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: RepaintBoundary(
                        key: _shareKey,
                        child: Container(
                          color: pageBg,
                          child: Stack(
                            children: [
                              SceneBuilderWidget(
                                key: ValueKey(
                                  'overview_${activeTree.id}_${state.revision}',
                                ),
                                autoSize: true,
                                builder: () => SceneController(
                                  front: SkillTreeScene(
                                    activeTree,
                                    enableZoom: true,
                                    initialCameraScale: 0.48,
                                    labelBackgroundColor: pageBg,
                                    controller: _sceneController,
                                    highlightNodeId: state.lastLeveledUpNodeId,
                                    onNodeTap: (id) =>
                                        showNodeDetailSheet(context, id),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                right: 12,
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/icons/icon.png',
                                      width: 22,
                                      height: 22,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.account_tree,
                                                color: Colors.amber,
                                                size: 20,
                                              ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Libre SkillTree',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.85,
                                        ),
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Oxanium',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black38,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Tap any skill to inspect or check in',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Next Up / In Progress strip
                if (focusNodes.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Text(
                      'In Progress',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 82,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      scrollDirection: Axis.horizontal,
                      itemCount: focusNodes.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final node = focusNodes[index];
                        return _FocusSkillCard(
                          node: node,
                          checkedInToday: node.lastPracticedIso == todayIso,
                          onTap: () => showNodeDetailSheet(context, node.id),
                          onCheckIn: () {
                            context.read<SkillTreeBloc>().add(
                              CheckInNode(node.id),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ] else
                  const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    this.suffix = '',
  });

  final String label;
  final int value;
  final Color color;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$label $value$suffix',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _FocusSkillCard extends StatelessWidget {
  const _FocusSkillCard({
    required this.node,
    required this.checkedInToday,
    required this.onTap,
    required this.onCheckIn,
  });

  final SkillNodeModel node;
  final bool checkedInToday;
  final VoidCallback onTap;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final done = node.checklist.where((item) => item.done).length;
    final total = node.checklist.length;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 190,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.levelColor(node.level).withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    node.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    total > 0
                        ? '${AppColors.levelLabel(node.level)} • $done/$total tasks'
                        : AppColors.levelLabel(node.level),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: checkedInToday ? 'Checked in today' : 'Check in',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onCheckIn,
              icon: Icon(
                checkedInToday
                    ? Icons.check_circle
                    : Icons.local_fire_department_outlined,
                color: checkedInToday
                    ? AppColors.veteranRing
                    : AppColors.accentOrange,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
