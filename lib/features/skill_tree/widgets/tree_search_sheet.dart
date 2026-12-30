import 'package:flutter/material.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_icons.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

class TreeSearchSelection {
  const TreeSearchSelection({
    this.focusedNodeId,
    required this.query,
    required this.filter,
  });

  final String? focusedNodeId;
  final String query;
  final SkillTreeFilter filter;
}

Future<TreeSearchSelection?> showTreeSearchSheet(
  BuildContext context, {
  required SkillTreeModel tree,
  required String initialQuery,
  required SkillTreeFilter initialFilter,
}) async {
  final controller = TextEditingController(text: initialQuery);
  SkillTreeFilter filter = initialFilter;

  final result = await showModalBottomSheet<TreeSearchSelection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final matches = filterNodes(
            tree.nodes,
            query: controller.text,
            filter: filter,
          );

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.72,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Search & Filter Skills',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Oxanium',
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              sheetContext,
                              const TreeSearchSelection(
                                query: '',
                                filter: SkillTreeFilter.all,
                              ),
                            );
                          },
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                        ),
                        hintText: 'Search title or notes...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final option in SkillTreeFilter.values)
                          ChoiceChip(
                            label: Text(_filterLabel(option)),
                            selected: filter == option,
                            selectedColor: AppColors.accentOrange,
                            backgroundColor: AppColors.surfaceCard,
                            labelStyle: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => setState(() => filter = option),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: matches.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Text(
                                  'No skills match this filter.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: matches.length,
                              itemBuilder: (context, index) {
                                final node = matches[index];
                                final icon = iconDataForKey(node.iconKey);
                                return ListTile(
                                  leading: Icon(
                                    node.locked
                                        ? Icons.lock
                                        : (icon ?? Icons.circle),
                                    color: node.locked
                                        ? AppColors.lockedBorder
                                        : AppColors.levelColor(node.level),
                                  ),
                                  title: Text(
                                    node.title,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    node.practiceMinutes > 0
                                        ? '${AppColors.levelLabel(node.level)} • ${node.practiceMinutes}m practiced'
                                        : AppColors.levelLabel(node.level),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.my_location,
                                    color: AppColors.accentAmber,
                                    size: 18,
                                  ),
                                  onTap: () {
                                    Navigator.pop(
                                      sheetContext,
                                      TreeSearchSelection(
                                        focusedNodeId: node.id,
                                        query: controller.text,
                                        filter: filter,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentOrange,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(
                            sheetContext,
                            TreeSearchSelection(
                              query: controller.text,
                              filter: filter,
                            ),
                          );
                        },
                        child: Text('Highlight ${matches.length} matching skill(s)'),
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
  controller.dispose();
  return result;
}

String _filterLabel(SkillTreeFilter filter) {
  switch (filter) {
    case SkillTreeFilter.all:
      return 'All';
    case SkillTreeFilter.inProgress:
      return 'In Progress';
    case SkillTreeFilter.mastered:
      return 'Mastered';
    case SkillTreeFilter.locked:
      return 'Locked';
  }
}
