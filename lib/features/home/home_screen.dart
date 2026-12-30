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
import 'package:libre_skill_tree/features/skill_tree/widgets/ai_generator_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/community_gallery_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/node_detail_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/tree_dialogs.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenCanvas});

  final VoidCallback? onOpenCanvas;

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
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return BlocBuilder<SkillTreeBloc, SkillTreeState>(
          builder: (context, state) {
            final palette = AppPalette.of(oledMode: state.oledMode);
            final time = TimeOfDay(
              hour: state.reminderHour,
              minute: state.reminderMinute,
            );
            final timeText = time.format(context);

            return Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: palette.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        'Settings & Preferences',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Oxanium',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: state.remindersEnabled,
                        activeThumbColor: AppColors.accentAmber,
                        title: Text(
                          'Daily Streak Reminder',
                          style: TextStyle(color: palette.textPrimary),
                        ),
                        subtitle: Text(
                          state.remindersEnabled
                              ? 'Evening nudge at $timeText if streak is at risk'
                              : 'Opt-in nudge when you haven\'t checked in',
                          style: TextStyle(
                            color: palette.textSecondary,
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
                        contentPadding: EdgeInsets.zero,
                        enabled: state.remindersEnabled,
                        leading: const Icon(
                          Icons.schedule,
                          color: AppColors.accentAmber,
                        ),
                        title: Text(
                          'Reminder Time',
                          style: TextStyle(color: palette.textPrimary),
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
                        contentPadding: EdgeInsets.zero,
                        value: state.oledMode,
                        activeThumbColor: AppColors.accentAmber,
                        title: Text(
                          'OLED Black Theme',
                          style: TextStyle(color: palette.textPrimary),
                        ),
                        subtitle: Text(
                          'True black canvas saved across restarts',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        onChanged: (_) {
                          context.read<SkillTreeBloc>().add(ToggleOledTheme());
                        },
                      ),
                      Divider(color: palette.border),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(
                          Icons.widgets_outlined,
                          color: AppColors.rookieAccent,
                        ),
                        title: Text(
                          'Home-Screen Widget',
                          style: TextStyle(color: palette.textPrimary),
                        ),
                        subtitle: Text(
                          'Add "libre_skill_tree" from Android launcher widgets for % mastered, streak, and one-tap check-in.',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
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
    return BlocBuilder<SkillTreeBloc, SkillTreeState>(
      builder: (context, state) {
        final palette = AppPalette.of(oledMode: state.oledMode);
        final activeTree = state.activeTree;

        if (activeTree == null) {
          return Scaffold(
            backgroundColor: palette.background,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.accentOrange.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_tree_rounded,
                          size: 52,
                          color: AppColors.accentOrange,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Libre SkillTree',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Oxanium',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Turn your goals into a visual roadmap with checklists, streaks, DAG prerequisites, and AI generation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => showCreateTreeDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Create or Pick Template',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.accentAmber,
                            ),
                            onPressed: () => showAiGeneratorSheet(context),
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Generate with AI'),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.rookieAccent,
                            ),
                            onPressed: () => showCommunityGallerySheet(context),
                            icon: const Icon(Icons.explore, size: 18),
                            label: const Text('Community Gallery'),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: palette.textSecondary,
                            ),
                            onPressed: () => showImportJsonDialog(context),
                            icon: const Icon(Icons.file_upload, size: 18),
                            label: const Text('Import JSON'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final progress = computeProgress(activeTree);
        final todayIso = formatIsoDate(DateTime.now());
        final focusNodes = activeTree.nodes
            .where((n) => !n.locked && n.level < n.maxLevel)
            .take(10)
            .toList();

        return Scaffold(
          backgroundColor: palette.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // Crisp, uncluttered Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Overview',
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Oxanium',
                        ),
                      ),
                    ),
                    _HeaderIconButton(
                      tooltip: 'Generate with AI',
                      icon: Icons.auto_awesome,
                      color: AppColors.accentAmber,
                      bgColor: AppColors.accentAmber.withValues(alpha: 0.14),
                      onPressed: () => showAiGeneratorSheet(context),
                    ),
                    const SizedBox(width: 6),
                    _HeaderIconButton(
                      tooltip: 'New tree / Gallery / Import',
                      icon: Icons.add,
                      color: Colors.white,
                      bgColor: AppColors.accentOrange,
                      onPressed: () => showCreateTreeDialog(context),
                    ),
                    const SizedBox(width: 6),
                    _HeaderIconButton(
                      tooltip: 'Share image',
                      icon: Icons.share_outlined,
                      color: palette.textPrimary,
                      bgColor: palette.surface,
                      borderColor: palette.border,
                      onPressed: () => _shareTreeImage(activeTree.name),
                    ),
                    const SizedBox(width: 6),
                    _HeaderIconButton(
                      tooltip: 'Settings & Reminders',
                      icon: state.remindersEnabled
                          ? Icons.notifications_active
                          : Icons.tune,
                      color: state.remindersEnabled
                          ? AppColors.accentAmber
                          : palette.textPrimary,
                      bgColor: palette.surface,
                      borderColor: palette.border,
                      onPressed: () => _showSettingsSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Multi-tree selector chips + quick Community/Import actions
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final tree in state.trees)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(tree.name),
                            selected: tree.id == activeTree.id,
                            selectedColor: AppColors.accentOrange,
                            backgroundColor: palette.surface,
                            labelStyle: TextStyle(
                              color: tree.id == activeTree.id
                                  ? Colors.white
                                  : palette.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            side: BorderSide(
                              color: tree.id == activeTree.id
                                  ? AppColors.accentOrange
                                  : palette.border,
                            ),
                            onSelected: (_) {
                              context.read<SkillTreeBloc>().add(
                                SelectTree(tree.id),
                              );
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(
                            Icons.explore_outlined,
                            size: 16,
                            color: AppColors.rookieAccent,
                          ),
                          backgroundColor: palette.surface,
                          side: BorderSide(color: palette.border),
                          label: Text(
                            'Explore',
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: () => showCommunityGallerySheet(context),
                        ),
                      ),
                      ActionChip(
                        avatar: Icon(
                          Icons.import_export,
                          size: 16,
                          color: palette.textSecondary,
                        ),
                        backgroundColor: palette.surface,
                        side: BorderSide(color: palette.border),
                        label: Text(
                          'JSON',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        onPressed: () =>
                            showExportTreeDialog(context, activeTree),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Progress & streak summary card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: palette.isOled
                          ? [const Color(0xFF131722), const Color(0xFF0E1119)]
                          : [palette.surface, palette.surfaceElevated],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${progress.completionPercent.toStringAsFixed(0)}% Mastered',
                                style: const TextStyle(
                                  color: AppColors.accentAmber,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Oxanium',
                                ),
                              ),
                              Text(
                                '${progress.totalNodes} skills in ${activeTree.name}',
                                style: TextStyle(
                                  color: palette.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentOrange.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accentOrange.withValues(
                                  alpha: 0.45,
                                ),
                              ),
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
                                  '${activeTree.currentStreak}d • best ${activeTree.longestStreak}d',
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress.completionPercent / 100.0,
                          minHeight: 8,
                          backgroundColor: palette.emptyCell,
                          color: AppColors.veteranRing,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 14,
                        runSpacing: 8,
                        children: [
                          _StatPill(
                            label: 'Rookie',
                            value: progress.rookieCount,
                            color: AppColors.rookieRing,
                            textColor: palette.textPrimary,
                          ),
                          _StatPill(
                            label: 'Veteran',
                            value: progress.veteranCount,
                            color: AppColors.veteranRing,
                            textColor: palette.textPrimary,
                          ),
                          _StatPill(
                            label: 'Master',
                            value: progress.masteredCount,
                            color: AppColors.masterRing,
                            textColor: palette.textPrimary,
                          ),
                          if (activeTree.enforceLocks)
                            _StatPill(
                              label: 'Locked',
                              value: progress.lockedCount,
                              color: AppColors.lockedBorder,
                              textColor: palette.textSecondary,
                            ),
                          if (progress.totalChecklistItems > 0)
                            _StatPill(
                              label: 'Tasks',
                              value: progress.doneChecklistItems,
                              suffix: '/${progress.totalChecklistItems}',
                              color: AppColors.accentAmber,
                              textColor: palette.textPrimary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Full-width auto-fitting Activity Heatmap
                ActivityHeatmap(
                  tree: activeTree,
                  surfaceColor: palette.surface,
                  borderColor: palette.border,
                  emptyCellColor: palette.emptyCell,
                ),
                const SizedBox(height: 16),

                // Tree Preview section header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Roadmap Preview',
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 0.4,
                      ),
                    ),
                    if (widget.onOpenCanvas != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.rookieAccent,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: widget.onOpenCanvas,
                        icon: const Icon(Icons.open_in_full, size: 15),
                        label: const Text(
                          'Open Canvas',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Spacious 360px Shareable Tree Preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 360,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: palette.border),
                    ),
                    child: RepaintBoundary(
                      key: _shareKey,
                      child: Container(
                        color: palette.isOled
                            ? Colors.black
                            : palette.surface,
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
                                  initialCameraScale: 0.44,
                                  labelBackgroundColor: palette.isOled
                                      ? Colors.black
                                      : palette.surface,
                                  nodeInnerFillColor: palette.background,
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
                                    width: 20,
                                    height: 20,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                              Icons.account_tree,
                                              color: AppColors.accentAmber,
                                              size: 18,
                                            ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Libre SkillTree',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.78,
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Oxanium',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.42),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Tap any skill to inspect or check in',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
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

                // Next Up / In Progress strip
                if (focusNodes.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    'In Progress (${focusNodes.length})',
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: focusNodes.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final node = focusNodes[index];
                        return _FocusSkillCard(
                          node: node,
                          palette: palette,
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
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onPressed,
    this.borderColor,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: borderColor != null
            ? BorderSide(color: borderColor!)
            : BorderSide.none,
      ),
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: 19),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
    this.suffix = '',
  });

  final String label;
  final int value;
  final Color color;
  final Color textColor;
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
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FocusSkillCard extends StatelessWidget {
  const _FocusSkillCard({
    required this.node,
    required this.palette,
    required this.checkedInToday,
    required this.onTap,
    required this.onCheckIn,
  });

  final SkillNodeModel node;
  final AppPalette palette;
  final bool checkedInToday;
  final VoidCallback onTap;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final done = node.checklist.where((item) => item.done).length;
    final total = node.checklist.length;
    final accent = AppColors.levelColor(node.level);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 205,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent.withValues(alpha: 0.45),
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
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    total > 0
                        ? '${AppColors.levelLabel(node.level)} • $done/$total tasks'
                        : AppColors.levelLabel(node.level),
                    style: TextStyle(
                      color: palette.textSecondary,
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
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
