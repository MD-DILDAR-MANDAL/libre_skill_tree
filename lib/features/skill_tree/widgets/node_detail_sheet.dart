import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_state.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_icons.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/screens/skill_tree_screen.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/node_focus_timer.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/tree_dialogs.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showNodeDetailSheet(BuildContext context, String nodeId) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _NodeDetailSheet(nodeId: nodeId),
  );
}

class _NodeDetailSheet extends StatefulWidget {
  const _NodeDetailSheet({required this.nodeId});
  final String nodeId;

  @override
  State<_NodeDetailSheet> createState() => _NodeDetailSheetState();
}

class _NodeDetailSheetState extends State<_NodeDetailSheet> {
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  bool _initializedNotes = false;

  @override
  void dispose() {
    _notesController.dispose();
    _taskController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Level _levelFromInt(int level) {
    switch (level) {
      case 1:
        return Level.rookie;
      case 2:
        return Level.veteran;
      case 3:
        return Level.master;
      default:
        return Level.root;
    }
  }

  Future<void> _openResourceLink(BuildContext context, String rawLink) async {
    final trimmed = rawLink.trim();
    if (trimmed.isEmpty) return;
    final hasScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(trimmed);
    final uri = Uri.tryParse(hasScheme ? trimmed : 'https://$trimmed');
    if (uri == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid link: $trimmed')),
        );
      }
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $trimmed')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open link: $e')),
        );
      }
    }
  }

  Future<void> _showRenameNodeDialog(
    BuildContext context,
    SkillNodeModel node,
  ) async {
    final controller = TextEditingController(text: node.title);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text(
          'Rename Skill',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Enter skill title',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentOrange,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                context.read<SkillTreeBloc>().add(RenameNode(node.id, title));
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _showAddChildDialog(
    BuildContext context,
    SkillNodeModel node,
  ) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Text(
          'Add Child to "${node.title}"',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'e.g. Widgets, Async, Testing',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentOrange,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final title = controller.text.trim();
              context.read<SkillTreeBloc>().add(
                AddConnectedNode(
                  node.id,
                  title: title.isEmpty ? 'New Skill' : title,
                ),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _showAddPrerequisiteDialog(
    BuildContext context,
    SkillTreeModel tree,
    SkillNodeModel node,
  ) async {
    final existingParents = getParentIds(tree.edges, node.id).toSet();
    final candidates = tree.nodes.where((candidate) {
      if (candidate.id == node.id) return false;
      if (existingParents.contains(candidate.id)) return false;
      if (wouldCreateCycle(tree.edges, candidate.id, node.id)) return false;
      return true;
    }).toList();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text(
          'Add Prerequisite (DAG)',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: candidates.isEmpty
            ? const Text(
                'No valid prerequisite nodes available (adding any other node would create a cycle or duplicate link).',
                style: TextStyle(color: AppColors.textSecondary),
              )
            : SizedBox(
                width: 320,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  itemBuilder: (context, index) {
                    final candidate = candidates[index];
                    return ListTile(
                      leading: Icon(
                        Icons.link,
                        color: AppColors.levelColor(candidate.level),
                      ),
                      title: Text(
                        candidate.title,
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                      subtitle: Text(
                        AppColors.levelLabel(candidate.level),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      onTap: () {
                        context.read<SkillTreeBloc>().add(
                          AddPrerequisiteEdge(candidate.id, node.id),
                        );
                        Navigator.pop(dialogContext);
                      },
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocBuilder<SkillTreeBloc, SkillTreeState>(
      builder: (context, state) {
        final tree = state.activeTree;
        if (tree == null) return const SizedBox.shrink();

        final nodeIndex = tree.nodes.indexWhere((n) => n.id == widget.nodeId);
        if (nodeIndex == -1) return const SizedBox.shrink();

        final node = tree.nodes[nodeIndex];
        if (!_initializedNotes) {
          _notesController.text = node.notes;
          _initializedNotes = true;
        }

        final suggested = suggestedLevelFromChecklist(node);
        final parentIds = getParentIds(tree.edges, node.id);
        final nodeMap = <String, SkillNodeModel>{
          for (final n in tree.nodes) n.id: n,
        };
        final doneCount = node.checklist.where((item) => item.done).length;
        final totalCount = node.checklist.length;
        final todayIso = formatIsoDate(DateTime.now());
        final checkedInToday = node.lastPracticedIso == todayIso;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.82,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                node.title,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Oxanium',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  _StatusChip(
                                    label: AppColors.levelLabel(node.level),
                                    color: AppColors.levelColor(node.level),
                                  ),
                                  if (tree.enforceLocks && node.locked)
                                    const _StatusChip(
                                      label: 'Locked',
                                      color: AppColors.lockedBorder,
                                      icon: Icons.lock,
                                    ),
                                  if (node.lastPracticedIso != null)
                                    _StatusChip(
                                      label: checkedInToday
                                          ? 'Practiced today'
                                          : 'Last: ${node.lastPracticedIso}',
                                      color: AppColors.veteranAccent,
                                      icon: Icons.local_fire_department,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Rename skill',
                          onPressed: () => _showRenameNodeDialog(context, node),
                          icon: const Icon(Icons.edit, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Quick Action Buttons
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: checkedInToday
                                ? AppColors.surfaceElevated
                                : AppColors.accentOrange,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            context.read<SkillTreeBloc>().add(
                              CheckInNode(node.id),
                            );
                          },
                          icon: Icon(
                            checkedInToday
                                ? Icons.check_circle
                                : Icons.local_fire_department,
                            size: 18,
                          ),
                          label: Text(
                            checkedInToday ? 'Checked In' : 'Check In Today',
                          ),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentAmber,
                            side: const BorderSide(color: AppColors.accentAmber),
                          ),
                          onPressed: () => _showAddChildDialog(context, node),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Child'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Focus Timer
                    NodeFocusTimer(
                      totalMinutesLogged: node.practiceMinutes,
                      onLogMinutes: (minutes) {
                        context.read<SkillTreeBloc>().add(
                          LogPracticeSession(node.id, minutes),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Custom Icon Picker
                    const _SectionTitle('Node Icon'),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: skillNodeIcons.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final option = skillNodeIcons[index];
                          final selected = node.iconKey == option.key;
                          return ChoiceChip(
                            avatar: Icon(
                              option.icon,
                              size: 16,
                              color: selected
                                  ? AppColors.accentAmber
                                  : AppColors.textSecondary,
                            ),
                            label: Text(option.label),
                            selected: selected,
                            selectedColor: AppColors.surfaceElevated,
                            backgroundColor: AppColors.surfaceCard,
                            labelStyle: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                            ),
                            onSelected: (_) {
                              context.read<SkillTreeBloc>().add(
                                UpdateNodeDetails(
                                  nodeId: node.id,
                                  iconKey: option.key,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Level Picker
                    const _SectionTitle('Mastery Level'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [0, 1, 2, 3].map((lvl) {
                        final selected = node.level == lvl;
                        final color = AppColors.levelColor(lvl);
                        final isBlocked =
                            tree.enforceLocks && node.locked && lvl > 0;
                        return ChoiceChip(
                          label: Text(AppColors.levelLabel(lvl)),
                          selected: selected,
                          selectedColor: color.withValues(alpha: 0.35),
                          backgroundColor: AppColors.surfaceCard,
                          labelStyle: TextStyle(
                            color: isBlocked
                                ? AppColors.lockedBorder
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide(
                            color: selected ? color : Colors.white24,
                          ),
                          onSelected: (_) {
                            context.read<SkillTreeBloc>().add(
                              EditLevel(node.id, _levelFromInt(lvl)),
                            );
                          },
                        );
                      }).toList(),
                    ),
                    if (suggested != null && suggested != node.level)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.veteranAccent,
                          ),
                          onPressed: () {
                            context.read<SkillTreeBloc>().add(
                              EditLevel(node.id, _levelFromInt(suggested)),
                            );
                          },
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: Text(
                            'Checklist suggests ${AppColors.levelLabel(suggested)} — apply',
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Checklist
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _SectionTitle('Checklist Milestones'),
                        if (totalCount > 0)
                          Text(
                            '$doneCount / $totalCount',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                    if (totalCount > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: doneCount / totalCount,
                            minHeight: 6,
                            backgroundColor: AppColors.surfaceCard,
                            color: AppColors.veteranRing,
                          ),
                        ),
                      ),
                    for (final item in node.checklist)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: CheckboxListTile(
                          dense: true,
                          value: item.done,
                          activeColor: AppColors.veteranRing,
                          checkColor: AppColors.backgroundDark,
                          title: Text(
                            item.text,
                            style: TextStyle(
                              color: item.done
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              decoration: item.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          secondary: IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              final updated = node.checklist
                                  .where((c) => c.id != item.id)
                                  .toList();
                              context.read<SkillTreeBloc>().add(
                                UpdateNodeDetails(
                                  nodeId: node.id,
                                  checklist: updated,
                                ),
                              );
                            },
                          ),
                          onChanged: (_) {
                            context.read<SkillTreeBloc>().add(
                              ToggleChecklistItem(node.id, item.id),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _taskController,
                            style: const TextStyle(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Add milestone task...',
                              hintStyle: const TextStyle(color: Colors.white38),
                              filled: true,
                              fillColor: AppColors.surfaceCard,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.accentOrange,
                          ),
                          onPressed: () {
                            final text = _taskController.text.trim();
                            if (text.isEmpty) return;
                            final updated = [
                              ...node.checklist,
                              SkillChecklistItem(
                                id: generateSkillId('chk'),
                                text: text,
                              ),
                            ];
                            _taskController.clear();
                            context.read<SkillTreeBloc>().add(
                              UpdateNodeDetails(
                                nodeId: node.id,
                                checklist: updated,
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Notes
                    const _SectionTitle('Notes'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'What should you practice or remember?',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          context.read<SkillTreeBloc>().add(
                            UpdateNodeDetails(
                              nodeId: node.id,
                              notes: _notesController.text.trim(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save, size: 16),
                        label: const Text('Save Notes'),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Resource Links
                    const _SectionTitle('Resources & Links'),
                    const SizedBox(height: 6),
                    for (int i = 0; i < node.links.length; i++)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          dense: true,
                          onTap: () => _openResourceLink(context, node.links[i]),
                          leading: const Icon(
                            Icons.open_in_new,
                            color: AppColors.rookieAccent,
                            size: 18,
                          ),
                          title: Text(
                            node.links[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.rookieAccent,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.rookieAccent,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Copy link',
                                icon: const Icon(
                                  Icons.copy,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: node.links[i]),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Link copied to clipboard'),
                                      ),
                                    );
                                  }
                                },
                              ),
                              IconButton(
                                tooltip: 'Remove link',
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () {
                                  final updated = List<String>.from(node.links)
                                    ..removeAt(i);
                                  context.read<SkillTreeBloc>().add(
                                    UpdateNodeDetails(
                                      nodeId: node.id,
                                      links: updated,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _linkController,
                            style: const TextStyle(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Add URL or book/course ref...',
                              hintStyle: const TextStyle(color: Colors.white38),
                              filled: true,
                              fillColor: AppColors.surfaceCard,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surfaceElevated,
                          ),
                          onPressed: () {
                            final link = _linkController.text.trim();
                            if (link.isEmpty) return;
                            _linkController.clear();
                            context.read<SkillTreeBloc>().add(
                              UpdateNodeDetails(
                                nodeId: node.id,
                                links: [...node.links, link],
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_link, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Prerequisites (DAG)
                    if (node.id != 'root') ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const _SectionTitle('Prerequisites (DAG)'),
                          TextButton.icon(
                            onPressed: () =>
                                _showAddPrerequisiteDialog(context, tree, node),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Link Parent'),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: parentIds.map((pid) {
                          final parent = nodeMap[pid];
                          return Chip(
                            backgroundColor: AppColors.surfaceCard,
                            label: Text(
                              parent?.title ?? pid,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            deleteIcon: const Icon(
                              Icons.close,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            onDeleted: parentIds.length > 1
                                ? () {
                                    context.read<SkillTreeBloc>().add(
                                      RemovePrerequisiteEdge(pid, node.id),
                                    );
                                  }
                                : null,
                          );
                        }).toList(),
                      ),
                      if (tree.enforceLocks) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text(
                              'Unlock when parents reach:',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<int>(
                              value: node.minParentLevel.clamp(0, 3),
                              dropdownColor: AppColors.surfaceCard,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                              items: const [
                                DropdownMenuItem(value: 0, child: Text('Root')),
                                DropdownMenuItem(value: 1, child: Text('Rookie')),
                                DropdownMenuItem(value: 2, child: Text('Veteran')),
                                DropdownMenuItem(value: 3, child: Text('Master')),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                context.read<SkillTreeBloc>().add(
                                  UpdateNodeDetails(
                                    nodeId: node.id,
                                    minParentLevel: value,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],

                    // Delete with confirmation
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        onPressed: () async {
                          final isRoot = node.id == 'root';
                          final confirmed = await showDeleteConfirmationDialog(
                            context,
                            title: isRoot
                                ? 'Delete Entire Tree?'
                                : 'Delete "${node.title}"?',
                            message: isRoot
                                ? 'Deleting the root node will permanently delete "${tree.name}" and all its skills.'
                                : 'This removes "${node.title}" and any child skills that have no other prerequisite path.',
                            confirmLabel: isRoot ? 'Delete Tree' : 'Delete',
                          );
                          if (confirmed && context.mounted) {
                            Navigator.pop(context);
                            context.read<SkillTreeBloc>().add(
                              DeleteNode(node.id),
                            );
                          }
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: Text(
                          node.id == 'root'
                              ? 'Delete Entire Tree'
                              : 'Delete Skill',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
