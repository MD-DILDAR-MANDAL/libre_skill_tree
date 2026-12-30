import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/screens/skill_tree_screen.dart';

abstract class SkillTreeEvent {}

class LoadInitialTreeData extends SkillTreeEvent {}

class SelectTree extends SkillTreeEvent {
  SelectTree(this.treeId);
  final int treeId;
}

class CreateNewTree extends SkillTreeEvent {
  CreateNewTree({this.name = 'New Skill Tree', this.template});
  final String name;
  final SkillTreeModel? template;
}

class RenameTree extends SkillTreeEvent {
  RenameTree(this.treeId, this.newName);
  final int treeId;
  final String newName;
}

class DeleteTree extends SkillTreeEvent {
  DeleteTree(this.treeId);
  final int treeId;
}

class ImportTreeJson extends SkillTreeEvent {
  ImportTreeJson(this.jsonString);
  final String jsonString;
}

class ToggleEnforceLocks extends SkillTreeEvent {
  ToggleEnforceLocks(this.enabled);
  final bool enabled;
}

class AddConnectedNode extends SkillTreeEvent {
  AddConnectedNode(this.parentId, {this.title = 'New Skill'});
  final String parentId;
  final String title;
}

class AddPrerequisiteEdge extends SkillTreeEvent {
  AddPrerequisiteEdge(this.fromNodeId, this.toNodeId);
  final String fromNodeId;
  final String toNodeId;
}

class RemovePrerequisiteEdge extends SkillTreeEvent {
  RemovePrerequisiteEdge(this.fromNodeId, this.toNodeId);
  final String fromNodeId;
  final String toNodeId;
}

class DeleteNode extends SkillTreeEvent {
  DeleteNode(this.nodeId);
  final String nodeId;
}

class EditLevel extends SkillTreeEvent {
  EditLevel(this.nodeId, this.level);
  final String nodeId;
  final Level level;
}

class RenameNode extends SkillTreeEvent {
  RenameNode(this.nodeId, this.newTitle);
  final String nodeId;
  final String newTitle;
}

class UpdateNodeDetails extends SkillTreeEvent {
  UpdateNodeDetails({
    required this.nodeId,
    this.title,
    this.notes,
    this.links,
    this.checklist,
    this.minParentLevel,
    this.iconKey,
  });

  final String nodeId;
  final String? title;
  final String? notes;
  final List<String>? links;
  final List<SkillChecklistItem>? checklist;
  final int? minParentLevel;
  final String? iconKey;
}

class ToggleChecklistItem extends SkillTreeEvent {
  ToggleChecklistItem(this.nodeId, this.itemId);
  final String nodeId;
  final String itemId;
}

class CheckInNode extends SkillTreeEvent {
  CheckInNode(this.nodeId);
  final String nodeId;
}

class LogPracticeSession extends SkillTreeEvent {
  LogPracticeSession(this.nodeId, this.minutes);
  final String nodeId;
  final int minutes;
}

class UndoAction extends SkillTreeEvent {}

class RedoAction extends SkillTreeEvent {}

class ToggleOledTheme extends SkillTreeEvent {}

class ToggleReminders extends SkillTreeEvent {
  ToggleReminders(this.enabled);
  final bool enabled;
}

class SetReminderTime extends SkillTreeEvent {
  SetReminderTime({required this.hour, required this.minute});
  final int hour;
  final int minute;
}

class ExportTreeJson extends SkillTreeEvent {}

class RealignTree extends SkillTreeEvent {}

class ClearNotification extends SkillTreeEvent {}
