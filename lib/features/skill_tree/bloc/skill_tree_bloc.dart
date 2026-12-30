import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_state.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/screens/skill_tree_screen.dart';

class SkillTreeBloc extends Bloc<SkillTreeEvent, SkillTreeState> {
  final SkillTreeRepository repository;
  int _revision = 0;

  SkillTreeBloc(this.repository) : super(SkillTreeState()) {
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
    on<DeleteNode>(_onDeleteNode);
    on<RealignTree>(_onRealignTree);
    on<ClearNotification>(_onClearNotification);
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
    _revision += 1;
    emit(
      SkillTreeState(
        trees: trees,
        activeTree: active,
        status: SkillTreeStateStatus.loaded,
        message: message,
        isErrorMessage: isErrorMessage,
        lastLeveledUpNodeId: lastLeveledUpNodeId,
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

  Future<void> _onLoadInitialTreeData(
    LoadInitialTreeData event,
    Emitter<SkillTreeState> emit,
  ) async {
    final activeId = state.activeTree?.id;
    await _emitWithReload(emit, activeTreeId: activeId);
  }

  Future<void> _onSelectTree(
    SelectTree event,
    Emitter<SkillTreeState> emit,
  ) async {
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
    tree.name = trimmed;
    await _saveAndEmit(tree, emit, message: 'Renamed tree to "$trimmed"');
  }

  Future<void> _onDeleteTree(
    DeleteTree event,
    Emitter<SkillTreeState> emit,
  ) async {
    await repository.deleteTreeById(event.treeId);
    await _emitWithReload(emit, message: 'Deleted skill tree');
  }

  Future<void> _onImportTreeJson(
    ImportTreeJson event,
    Emitter<SkillTreeState> emit,
  ) async {
    try {
      final tree = decodeTreeJson(event.jsonString);
      await _saveAndEmit(
        tree,
        emit,
        relayout: true,
        message: 'Imported "${tree.name}" (${tree.nodes.length} skills)',
      );
    } on FormatException catch (e) {
      _revision += 1;
      emit(
        SkillTreeState(
          trees: state.trees,
          activeTree: state.activeTree,
          status: SkillTreeStateStatus.error,
          message: 'Import failed: ${e.message}',
          isErrorMessage: true,
          revision: _revision,
        ),
      );
    }
  }

  Future<void> _onToggleEnforceLocks(
    ToggleEnforceLocks event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;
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
      _revision += 1;
      emit(
        SkillTreeState(
          trees: state.trees,
          activeTree: tree,
          status: SkillTreeStateStatus.loaded,
          message: 'Prerequisite already linked',
          isErrorMessage: true,
          revision: _revision,
        ),
      );
      return;
    }

    if (wouldCreateCycle(tree.edges, event.fromNodeId, event.toNodeId)) {
      _revision += 1;
      emit(
        SkillTreeState(
          trees: state.trees,
          activeTree: tree,
          status: SkillTreeStateStatus.loaded,
          message: 'Cannot add prerequisite: would create a cycle',
          isErrorMessage: true,
          revision: _revision,
        ),
      );
      return;
    }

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
      _revision += 1;
      emit(
        SkillTreeState(
          trees: state.trees,
          activeTree: tree,
          status: SkillTreeStateStatus.loaded,
          message: 'Keep at least one prerequisite so this skill stays connected',
          isErrorMessage: true,
          revision: _revision,
        ),
      );
      return;
    }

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
      _revision += 1;
      emit(
        SkillTreeState(
          trees: state.trees,
          activeTree: tree,
          status: SkillTreeStateStatus.loaded,
          message:
              'Unlock prerequisites first (or disable prerequisite locks)',
          isErrorMessage: true,
          revision: _revision,
        ),
      );
      return;
    }

    node.level = newLevel;
    final leveledUp = newLevel > previousLevel;
    if (leveledUp) {
      recordPractice(tree, node.id);
    }

    await _saveAndEmit(
      tree,
      emit,
      lastLeveledUpNodeId: leveledUp ? node.id : null,
      message: leveledUp ? '${node.title} reached ${node.level == 3 ? "Master" : node.level == 2 ? "Veteran" : "Rookie"}!' : null,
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

    recordPractice(tree, event.nodeId);
    await _saveAndEmit(
      tree,
      emit,
      lastLeveledUpNodeId: event.nodeId,
      message: 'Checked in! Streak: ${tree.currentStreak} day(s)',
    );
  }

  Future<void> _onDeleteNode(
    DeleteNode event,
    Emitter<SkillTreeState> emit,
  ) async {
    final tree = state.activeTree;
    if (tree == null) return;

    if (event.nodeId == 'root') {
      await repository.deleteTreeById(tree.id);
      await _emitWithReload(emit, message: 'Deleted "${tree.name}"');
      return;
    }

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
        revision: state.revision,
      ),
    );
  }
}
