import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

enum SkillTreeStateStatus { initial, loading, loaded, error }

class SkillTreeState {
  SkillTreeState({
    List<SkillTreeModel>? trees,
    this.activeTree,
    this.status = SkillTreeStateStatus.initial,
    this.exception,
    this.message,
    this.isErrorMessage = false,
    this.lastLeveledUpNodeId,
    this.canUndo = false,
    this.canRedo = false,
    this.oledMode = false,
    this.remindersEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.revision = 0,
  }) : trees = List<SkillTreeModel>.from(trees ?? const <SkillTreeModel>[]);

  final List<SkillTreeModel> trees;
  final SkillTreeModel? activeTree;
  final SkillTreeStateStatus status;
  final Exception? exception;
  final String? message;
  final bool isErrorMessage;
  final String? lastLeveledUpNodeId;
  final bool canUndo;
  final bool canRedo;
  final bool oledMode;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int revision;
}
