import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_state.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/screens/skill_tree_screen.dart';
import 'package:libre_skill_tree/features/skill_tree/services/home_widget_service.dart';
import 'package:libre_skill_tree/features/skill_tree/services/reminder_service.dart';

class _TreeSnapshot {
  _TreeSnapshot(SkillTreeModel source)
    : id = source.id,
      name = source.name,
      enforceLocks = source.enforceLocks,
      currentStreak = source.currentStreak,
      longestStreak = source.longestStreak,
      lastPracticeDate = source.lastPracticeDate,
      practiceDates = List<String>.from(source.practiceDates),
      practiceLog = List<String>.from(source.practiceLog),
      nodes = source.nodes.map((n) => n.copy()).toList(),
      edges = source.edges
          .map(
            (e) => SkillEdgeModel(
              fromNodeId: e.fromNodeId,
              toNodeId: e.toNodeId,
            ),
          )
          .toList();

  final int id;
  final String name;
  final bool enforceLocks;
  final int currentStreak;
  final int longestStreak;
  final String? lastPracticeDate;
  final List<String> practiceDates;
  final List<String> practiceLog;
  final List<SkillNodeModel> nodes;
  final List<SkillEdgeModel> edges;

  SkillTreeModel toModel() {
    final model = SkillTreeModel(
      name: name,
      nodes: nodes.map((n) => n.copy()).toList(),
      edges: edges
          .map(
            (e) => SkillEdgeModel(
              fromNodeId: e.fromNodeId,
              toNodeId: e.toNodeId,
            ),
          )
          .toList(),
      enforceLocks: enforceLocks,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastPracticeDate: lastPracticeDate,
      practiceDates: List<String>.from(practiceDates),
      practiceLog: List<String>.from(practiceLog),
    );
    model.id = id;
    return model;
  }
}

class SkillTreeBloc extends Bloc<SkillTreeEvent, SkillTreeState> {
  final SkillTreeRepository repository;
  final bool syncPlatformServices;
  int _revision = 0;
  bool _oledMode = false;
  bool _remindersEnabled = false;
  int _reminderHour = 20;
  int _reminderMinute = 0;
  final List<_TreeSnapshot> _undoStack = <_TreeSnapshot>[];
  final List<_TreeSnapshot> _redoStack = <_TreeSnapshot>[];
  static const int _maxHistory = 25;

  SkillTreeBloc(
    this.repository, {
    this.syncPlatformServices = true,
  }) : super(SkillTreeState()) {
    on<LoadInitialTreeData>(_onLoadInitialTreeData);
    on<SelectTree>(_onSelectTree);
    on<CreateNewTree>(_onCreateNewTree);
    on<RenameTree>(_onRenameTree);
    on<DeleteTree>(_onDeleteTree);
    on<ImportTreeJson>(_onImportTreeJson);
    on<ToggleEnforceLocks>(_onToggleEnforceLocks);
    on<AddConnectedNode>(_onAddConnectedNode);
    on<AddPrerequisiteEdge>(_onAddPrerequisiteEdge);
    on<RemovePrerequisiteEdge>(_onRemovePrerequisiteEdge);
    on<EditLevel>(_onEditLevel);
    on<RenameNode>(_onRenameNode);
    on<UpdateNodeDetails>(_onUpdateNodeDetails);
    on<ToggleChecklistItem>(_onToggleChecklistItem);
    on<CheckInNode>(_onCheckInNode);
    on<LogPracticeSession>(_onLogPracticeSession);
    on<DeleteNode>(_onDeleteNode);
    on<RealignTree>(_onRealignTree);
    on<UndoAction>(_onUndo);
    on<RedoAction>(_onRedo);
    on<ToggleOledTheme>(_onToggleOledTheme);
    on<ToggleReminders>(_onToggleReminders);
    on<SetReminderTime>(_onSetReminderTime);
    on<ClearNotification>(_onClearNotification);
  }

  Future<void> _syncIntegrations(SkillTreeModel? activeTree) async {
    if (!syncPlatformServices) return;
    await HomeWidgetService.instance.syncTree(activeTree);
    await ReminderService.instance.syncDailyReminder(
      enabled: _remindersEnabled,
      hour: _reminderHour,
      minute: _reminderMinute,
      activeTree: activeTree,
    );
  }

  void _pushUndo(SkillTreeModel tree) {
    _undoStack.add(_TreeSnapshot(tree));
    if (_undoStack.length > _maxHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _clearHistory() {
    _undoStack.clear();
    _redoStack.clear();
  }

  Future<void> _emitWithReload(
    Emitter<SkillTreeState> emit, {
    int? activeTreeId,
    String? message,
    bool isErrorMessage = false,
    String? lastLeveledUpNodeId,
  }) async {
    final trees = await repository.getAllTrees();
    SkillTreeModel? active;
    if (trees.isNotEmpty) {
      if (activeTreeId != null) {
        active = trees.firstWhere(
          (t) => t.id == activeTreeId,
          orElse: () => trees.first,
        );
      } else {
        active = trees.first;
      }
      recomputeLocks(active);
    }
    final settings = await repository.getSettings();
    settings.activeTreeId = active?.id;
    await repository.saveSettings(settings);
    await _syncIntegrations(active);
    _revision += 1;
    emit(
      SkillTreeState(
        trees: trees,
        activeTree: active,
        status: SkillTreeStateStatus.loaded,
        message: message,
        isErrorMessage: isErrorMessage,
        lastLeveledUpNodeId: lastLeveledUpNodeId,
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
        oledMode: _oledMode,
        remindersEnabled: _remindersEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        revision: _revision,
      ),
    );
  }

  Future<void> _saveAndEmit(
    SkillTreeModel tree,
    Emitter<SkillTreeState> emit, {
    bool relayout = false,
    String? message,
    bool isErrorMessage = false,
    String? lastLeveledUpNodeId,
  }) async {
    recomputeLocks(tree);
    if (relayout) {
      layoutSkillTree(tree.nodes, tree.edges);
    }
    tree.updatedAtIso = DateTime.now().toIso8601String();
    final savedId = await repository.saveTree(tree);
    await _emitWithReload(
      emit,
      activeTreeId: savedId,
      message: message,
      isErrorMessage: isErrorMessage,
      lastLeveledUpNodeId: lastLeveledUpNodeId,
    );
  }

  void _emitNotice(
    Emitter<SkillTreeState> emit,
    String message, {
    bool isError = true,
  }) {
    _revision += 1;
    emit(
      SkillTreeState(
        trees: state.trees,
        activeTree: state.activeTree,
        status: isError
            ? SkillTreeStateStatus.error
            : SkillTreeStateStatus.loaded,
        message: message,
        isErrorMessage: isError,
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
        oledMode: _oledMode,
        remindersEnabled: _remindersEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        revision: _revision,
      ),
    );
  }

  Future<void> _onLoadInitialTreeData(
    LoadInitialTreeData event,
    Emitter<SkillTreeState> emit,
  ) async {
    final settings = await repository.getSettings();
    _oledMode = settings.oledMode;
    _remindersEnabled = settings.remindersEnabled;
    _reminderHour = settings.reminderHour;
    _reminderMinute = settings.reminderMinute;
    final activeId = state.activeTree?.id ?? settings.activeTreeId;
    await _emitWithReload(emit, activeTreeId: activeId);
  }

  Future<void> _onSelectTree(
    SelectTree event,
    Emitter<SkillTreeState> emit,
  ) async {
    if (state.activeTree?.id != event.treeId) {
      _clearHistory();
    }
    await _emitWithReload(emit, activeTreeId: event.treeId);
  }

  Future<void> _onCreateNewTree(
    CreateNewTree event,
    Emitter<SkillTreeState> emit,
  ) async {
    final trimmedName = event.name.trim().isEmpty
        ? 'New Skill Tree'
        : event.name.trim();

    final SkillTreeModel newTree;
    if (event.template != null) {
      newTree = event.template!;
      newTree.name = trimmedName;
    } else {
      newTree = SkillTreeModel(
        name: trimmedName,
        enforceLocks: false,
        nodes: [
          SkillNodeModel(
            id: 'root',
            title: trimmedName,
            x: 0,
            y: 0,
            level: 0,
            locked: false,
          ),
        ],
        edges: const [],
      );
    }

    _clearHistory();
    await _saveAndEmit(
      newTree,
      emit,
      relayout: true,
      message: 'Created "$trimmedName"',
    );
  }

  Future<void> _onRenameTree(
    RenameTree event,
    Emitter<SkillTreeState> emit,
  ) async {
    final trimmed = event.newName.trim();
    if (trimmed.isEmpty) return;

    final trees = await repository.getAllTrees();
    final index = trees.indexWhere((t) => t.id == event.treeId);
    if (index == -1) return;

    final tree = trees[index];
    if (state.activeTree?.id == tree.id) {
      _pushUndo(tree);
    }
    tree.name = trimmed;
    await _saveAndEmit(tree, emit, message: 'Renamed tree to "$trimmed"');
  }

  Future<void> _onDeleteTree(
    DeleteTree event,
    Emitter<SkillTreeState> emit,
  ) async {
    _clearHistory();
    await repository.deleteTreeById(event.treeId);
    await _emitWithReload(emit, message: 'Deleted skill tree');
  }

  Future<void> _onImportTreeJson(
    ImportTreeJson event,
    Emitter<SkillTreeState> emit,
  ) async {
    try {
      final tree = decodeTreeJson(event.jsonString);
      _clearHistory();
      await _saveAndEmit(
        tree,
        emit,
        relayout: true,
        message: 'Imported "${tree.name}" (${tree.nodes.length} skills)',
      );
    } on FormatException catch (e) {
      _emitNotice(emit, 'Import failed: ${e.message}');
    }
  }

  Future<void> _onToggleEnforceLocks(
    ToggleEnforceLocks event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;
    _pushUndo(tree);
    tree.enforceLocks = event.enabled;
    await _saveAndEmit(
      tree,
      emit,
      message: event.enabled
          ? 'Prerequisite locks enabled'
          : 'Prerequisite locks disabled (all unlocked)',
    );
  }

  Future<void> _onAddConnectedNode(
    AddConnectedNode event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    _pushUndo(tree);
    final newId = generateSkillId('skill');
    final newNode = SkillNodeModel(
      id: newId,
      title: event.title.trim().isEmpty ? 'New Skill' : event.title.trim(),
      locked: tree.enforceLocks,
    );

    tree.nodes = [...tree.nodes, newNode];
    tree.edges = [
      ...tree.edges,
      SkillEdgeModel(fromNodeId: event.parentId, toNodeId: newId),
    ];

    await _saveAndEmit(tree, emit, relayout: true);
  }

  Future<void> _onAddPrerequisiteEdge(
    AddPrerequisiteEdge event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    final exists = tree.edges.any(
      (e) =>
          e.fromNodeId == event.fromNodeId && e.toNodeId == event.toNodeId,
    );
    if (exists) {
      _emitNotice(emit, 'Prerequisite already linked');
      return;
    }

    if (wouldCreateCycle(tree.edges, event.fromNodeId, event.toNodeId)) {
      _emitNotice(emit, 'Cannot add prerequisite: would create a cycle');
      return;
    }

    _pushUndo(tree);
    tree.edges = [
      ...tree.edges,
      SkillEdgeModel(fromNodeId: event.fromNodeId, toNodeId: event.toNodeId),
    ];
    await _saveAndEmit(
      tree,
      emit,
      relayout: true,
      message: 'Prerequisite added',
    );
  }

  Future<void> _onRemovePrerequisiteEdge(
    RemovePrerequisiteEdge event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    final parentCount = getParentIds(tree.edges, event.toNodeId).length;
    if (parentCount <= 1 && event.toNodeId != 'root') {
      _emitNotice(
        emit,
        'Keep at least one prerequisite so this skill stays connected',
      );
      return;
    }

    _pushUndo(tree);
    tree.edges = tree.edges
        .where(
          (e) =>
              !(e.fromNodeId == event.fromNodeId &&
                  e.toNodeId == event.toNodeId),
        )
        .toList();
    await _saveAndEmit(
      tree,
      emit,
      relayout: true,
      message: 'Prerequisite removed',
    );
  }

  Future<void> _onRealignTree(
    RealignTree event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null || tree.nodes.isEmpty) return;
    await _saveAndEmit(tree, emit, relayout: true, message: 'Tree realigned');
  }

  Future<void> _onEditLevel(
    EditLevel event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    final index = tree.nodes.indexWhere((n) => n.id == event.nodeId);
    if (index == -1) return;

    final node = tree.nodes[index];
    final previousLevel = node.level;

    final newLevel = switch (event.level) {
      Level.rookie => 1,
      Level.veteran => 2,
      Level.master => 3,
      Level.root => 0,
    };

    if (tree.enforceLocks && node.locked && newLevel > 0) {
      _emitNotice(
        emit,
        'Unlock prerequisites first (or disable prerequisite locks)',
      );
      return;
    }

    if (previousLevel == newLevel) return;

    _pushUndo(tree);
    node.level = newLevel;
    final leveledUp = newLevel > previousLevel;
    if (leveledUp) {
      recordPractice(tree, node.id);
    }

    await _saveAndEmit(
      tree,
      emit,
      lastLeveledUpNodeId: leveledUp ? node.id : null,
      message: leveledUp
          ? '${node.title} reached ${node.level == 3 ? "Master" : node.level == 2 ? "Veteran" : "Rookie"}!'
          : null,
    );
  }

  Future<void> _onRenameNode(
    RenameNode event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    final trimmed = event.newTitle.trim();
    if (trimmed.isEmpty) return;

    _pushUndo(tree);
    for (final node in tree.nodes) {
      if (node.id == event.nodeId) {
        node.title = trimmed;
        break;
      }
    }

    await _saveAndEmit(tree, emit);
  }

  Future<void> _onUpdateNodeDetails(
    UpdateNodeDetails event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    _pushUndo(tree);
    for (final node in tree.nodes) {
      if (node.id == event.nodeId) {
        if (event.title != null && event.title!.trim().isNotEmpty) {
          node.title = event.title!.trim();
        }
        if (event.notes != null) {
          node.notes = event.notes!;
        }
        if (event.links != null) {
          node.links = List<String>.from(event.links!);
        }
        if (event.checklist != null) {
          node.checklist = List<SkillChecklistItem>.from(event.checklist!);
        }
        if (event.minParentLevel != null) {
          node.minParentLevel = event.minParentLevel!.clamp(0, 3);
        }
        if (event.iconKey != null) {
          node.iconKey = event.iconKey!;
        }
        break;
      }
    }

    await _saveAndEmit(tree, emit, message: 'Skill updated');
  }

  Future<void> _onToggleChecklistItem(
    ToggleChecklistItem event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    _pushUndo(tree);
    for (final node in tree.nodes) {
      if (node.id == event.nodeId) {
        for (final item in node.checklist) {
          if (item.id == event.itemId) {
            item.done = !item.done;
            if (item.done) {
              recordPractice(tree, node.id);
            }
            break;
          }
        }
        break;
      }
    }

    await _saveAndEmit(tree, emit);
  }

  Future<void> _onCheckInNode(
    CheckInNode event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    _pushUndo(tree);
    recordPractice(tree, event.nodeId);
    await _saveAndEmit(
      tree,
      emit,
      lastLeveledUpNodeId: event.nodeId,
      message: 'Checked in! Streak: ${tree.currentStreak} day(s)',
    );
  }

  Future<void> _onLogPracticeSession(
    LogPracticeSession event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null || event.minutes <= 0) return;

    _pushUndo(tree);
    recordPractice(tree, event.nodeId, minutes: event.minutes);
    await _saveAndEmit(
      tree,
      emit,
      lastLeveledUpNodeId: event.nodeId,
      message: 'Logged ${event.minutes}m practice • ${tree.currentStreak}d streak',
    );
  }

  Future<void> _onDeleteNode(
    DeleteNode event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    if (event.nodeId == 'root') {
      _clearHistory();
      await repository.deleteTreeById(tree.id);
      await _emitWithReload(emit, message: 'Deleted "${tree.name}"');
      return;
    }

    _pushUndo(tree);
    final removedIds = getIdsToRemoveOnDelete(
      tree.nodes,
      tree.edges,
      event.nodeId,
    );

    tree.nodes = tree.nodes.where((n) => !removedIds.contains(n.id)).toList();
    tree.edges = tree.edges
        .where(
          (e) =>
              !removedIds.contains(e.fromNodeId) &&
              !removedIds.contains(e.toNodeId),
        )
        .toList();

    await _saveAndEmit(
      tree,
      emit,
      relayout: true,
      message: removedIds.length == 1
          ? 'Skill deleted'
          : 'Removed ${removedIds.length} skills',
    );
  }

  Future<void> _onUndo(
    UndoAction event,
    Emitter<SkillTreeState> emit,
  ) async {
    final current = state.activeTree;
    if (current == null || _undoStack.isEmpty) return;

    _redoStack.add(_TreeSnapshot(current));
    final previous = _undoStack.removeLast().toModel();
    await _saveAndEmit(
      previous,
      emit,
      relayout: true,
      message: 'Undid last change',
    );
  }

  Future<void> _onRedo(
    RedoAction event,
    Emitter<SkillTreeState> emit,
  ) async {
    final current = state.activeTree;
    if (current == null || _redoStack.isEmpty) return;

    _undoStack.add(_TreeSnapshot(current));
    final restored = _redoStack.removeLast().toModel();
    await _saveAndEmit(
      restored,
      emit,
      relayout: true,
      message: 'Redid change',
    );
  }

  Future<void> _onToggleOledTheme(
    ToggleOledTheme event,
    Emitter<SkillTreeState> emit,
  ) async {
    _oledMode = !_oledMode;
    await repository.setOledMode(_oledMode);
    _revision += 1;
    emit(
      SkillTreeState(
        trees: state.trees,
        activeTree: state.activeTree,
        status: state.status,
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
        oledMode: _oledMode,
        remindersEnabled: _remindersEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        message: _oledMode ? 'OLED Black theme enabled' : 'Classic Indigo theme enabled',
        revision: _revision,
      ),
    );
  }

  Future<void> _onToggleReminders(
    ToggleReminders event,
    Emitter<SkillTreeState> emit,
  ) async {
    bool granted = true;
    if (event.enabled && syncPlatformServices) {
      granted = await ReminderService.instance.requestPermission();
    }
    if (!granted) {
      _emitNotice(
        emit,
        'Notification permission denied. Enable it in system settings.',
      );
      return;
    }

    _remindersEnabled = event.enabled;
    final settings = await repository.getSettings();
    settings.remindersEnabled = _remindersEnabled;
    await repository.saveSettings(settings);
    await _syncIntegrations(state.activeTree);

    final timeLabel =
        '${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}';
    _revision += 1;
    emit(
      SkillTreeState(
        trees: state.trees,
        activeTree: state.activeTree,
        status: state.status,
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
        oledMode: _oledMode,
        remindersEnabled: _remindersEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        message: _remindersEnabled
            ? 'Daily streak reminder set for $timeLabel'
            : 'Daily streak reminders turned off',
        revision: _revision,
      ),
    );
  }

  Future<void> _onSetReminderTime(
    SetReminderTime event,
    Emitter<SkillTreeState> emit,
  ) async {
    _reminderHour = event.hour.clamp(0, 23);
    _reminderMinute = event.minute.clamp(0, 59);
    final settings = await repository.getSettings();
    settings.reminderHour = _reminderHour;
    settings.reminderMinute = _reminderMinute;
    await repository.saveSettings(settings);
    await _syncIntegrations(state.activeTree);

    final timeLabel =
        '${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}';
    _revision += 1;
    emit(
      SkillTreeState(
        trees: state.trees,
        activeTree: state.activeTree,
        status: state.status,
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
        oledMode: _oledMode,
        remindersEnabled: _remindersEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        message: 'Reminder time updated to $timeLabel',
        revision: _revision,
      ),
    );
  }

  void _onClearNotification(
    ClearNotification event,
    Emitter<SkillTreeState> emit,
  ) {
    emit(
      SkillTreeState(
        trees: state.trees,
        activeTree: state.activeTree,
        status: state.status,
        lastLeveledUpNodeId: state.lastLeveledUpNodeId,
        canUndo: _undoStack.isNotEmpty,
        canRedo: _redoStack.isNotEmpty,
        oledMode: _oledMode,
        remindersEnabled: _remindersEnabled,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
        revision: state.revision,
      ),
    );
  }
}
