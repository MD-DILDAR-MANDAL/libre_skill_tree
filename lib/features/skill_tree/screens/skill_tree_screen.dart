import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphx/graphx.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_state.dart';
import 'package:libre_skill_tree/features/skill_tree/graphx/skill_tree_graphics.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/node_detail_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/tree_dialogs.dart';

enum Level { root, rookie, veteran, master }

class SkillTreeScreen extends StatefulWidget {
  final SkillTreeRepository repository;
  const SkillTreeScreen({super.key, required this.repository});

  @override
  State<SkillTreeScreen> createState() => _SkillTreeScreenState();
}

class _SkillTreeScreenState extends State<SkillTreeScreen> {
  final SkillTreeSceneController _sceneController = SkillTreeSceneController();
  double _lastPinchScale = 1.0;

  @override
  void initState() {
    super.initState();
    context.read<SkillTreeBloc>().add(LoadInitialTreeData());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SkillTreeBloc, SkillTreeState>(
      builder: (context, state) {
        final activeTree = state.activeTree;

        return SafeArea(
          top: false,
          bottom: true,
          child: Scaffold(
            backgroundColor: AppColors.appBackground,
            appBar: AppBar(
              backgroundColor: AppColors.appBackground,
              foregroundColor: Colors.white,
              title: activeTree == null
                  ? const Text(
                      'Libre SkillTree',
                      style: TextStyle(
                        letterSpacing: 2,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Oxanium',
                      ),
                    )
                  : DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: activeTree.id,
                        dropdownColor: AppColors.surfaceCard,
                        iconEnabledColor: Colors.white,
                        isExpanded: true,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Oxanium',
                        ),
                        items: state.trees
                            .map(
                              (tree) => DropdownMenuItem<int>(
                                value: tree.id,
                                child: Text(
                                  tree.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (treeId) {
                          if (treeId != null) {
                            context.read<SkillTreeBloc>().add(
                              SelectTree(treeId),
                            );
                          }
                        },
                      ),
                    ),
              actions: [
                if (activeTree != null)
                  IconButton(
                    tooltip: activeTree.enforceLocks
                        ? 'Prerequisite locks ON (tap to disable)'
                        : 'Prerequisite locks OFF (tap to enable)',
                    onPressed: () {
                      context.read<SkillTreeBloc>().add(
                        ToggleEnforceLocks(!activeTree.enforceLocks),
                      );
                    },
                    icon: Icon(
                      activeTree.enforceLocks ? Icons.lock : Icons.lock_open,
                      color: activeTree.enforceLocks
                          ? AppColors.accentAmber
                          : Colors.white70,
                    ),
                  ),
                IconButton(
                  tooltip: 'Create new tree',
                  onPressed: () => showCreateTreeDialog(context),
                  icon: const Icon(Icons.add),
                ),
                PopupMenuButton<String>(
                  color: AppColors.surfaceCard,
                  onSelected: (value) async {
                    if (value == 'import') {
                      await showImportJsonDialog(context);
                    } else if (value == 'export' && activeTree != null) {
                      await showExportTreeDialog(context, activeTree);
                    } else if (value == 'rename' && activeTree != null) {
                      await showRenameTreeDialog(context, activeTree);
                    } else if (value == 'realign' && activeTree != null) {
                      context.read<SkillTreeBloc>().add(RealignTree());
                    } else if (value == 'delete' && activeTree != null) {
                      final confirmed = await showDeleteConfirmationDialog(
                        context,
                        title: 'Delete "${activeTree.name}"?',
                        message:
                            'This will permanently delete this skill tree and all of its nodes, notes, and checklists.',
                        confirmLabel: 'Delete Tree',
                      );
                      if (confirmed && context.mounted) {
                        context.read<SkillTreeBloc>().add(
                          DeleteTree(activeTree.id),
                        );
                      }
                    }
                  },
                  itemBuilder: (context) => [
                    if (activeTree != null) ...[
                      const PopupMenuItem(
                        value: 'export',
                        child: Text(
                          'Export / Share JSON',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'rename',
                        child: Text(
                          'Rename Tree',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'realign',
                        child: Text(
                          'Realign Layout',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                    const PopupMenuItem(
                      value: 'import',
                      child: Text(
                        'Import JSON Roadmap',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    if (activeTree != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete Tree',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            body: activeTree == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                            label: const Text(
                              'Start New Tree',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.accentAmber,
                            ),
                            onPressed: () => showImportJsonDialog(context),
                            icon: const Icon(Icons.file_upload),
                            label: const Text('Import JSON Roadmap'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onScaleStart: (_) => _lastPinchScale = 1.0,
                        onScaleUpdate: (details) {
                          if (details.pointerCount < 2) return;
                          final delta = details.scale / _lastPinchScale;
                          _lastPinchScale = details.scale;
                          if (delta.isFinite && (delta - 1.0).abs() > 0.005) {
                            _sceneController.zoomBy(delta);
                          }
                        },
                        child: SceneBuilderWidget(
                          key: ValueKey('tree_${activeTree.id}_${state.revision}'),
                          autoSize: true,
                          builder: () => SceneController(
                            front: SkillTreeScene(
                              activeTree,
                              onNodeTap: (id) =>
                                  showNodeDetailSheet(context, id),
                              enableZoom: true,
                              initialCameraScale: 0.72,
                              controller: _sceneController,
                              highlightNodeId: state.lastLeveledUpNodeId,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 16,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ZoomButton(
                              tooltip: 'Zoom in',
                              icon: Icons.add,
                              onPressed: () => _sceneController.zoomBy(1.2),
                            ),
                            const SizedBox(height: 6),
                            _ZoomButton(
                              tooltip: 'Zoom out',
                              icon: Icons.remove,
                              onPressed: () => _sceneController.zoomBy(0.82),
                            ),
                            const SizedBox(height: 6),
                            _ZoomButton(
                              tooltip: 'Center tree',
                              icon: Icons.center_focus_strong,
                              onPressed: _sceneController.resetView,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      elevation: 3,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
