import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_templates.dart';
import 'package:libre_skill_tree/features/skill_tree/models/app_settings_model.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/screens/skill_tree_screen.dart';

class _InMemorySkillTreeRepository extends SkillTreeRepository {
  final Map<Id, SkillTreeModel> _store = <Id, SkillTreeModel>{};
  int _nextId = 1;
  AppSettingsModel _settings = AppSettingsModel();

  @override
  Future<void> init() async {}

  @override
  Future<AppSettingsModel> getSettings() async => AppSettingsModel(
    oledMode: _settings.oledMode,
    remindersEnabled: _settings.remindersEnabled,
    reminderHour: _settings.reminderHour,
    reminderMinute: _settings.reminderMinute,
    activeTreeId: _settings.activeTreeId,
  );

  @override
  Future<void> saveSettings(AppSettingsModel settings) async {
    _settings = AppSettingsModel(
      oledMode: settings.oledMode,
      remindersEnabled: settings.remindersEnabled,
      reminderHour: settings.reminderHour,
      reminderMinute: settings.reminderMinute,
      activeTreeId: settings.activeTreeId,
    );
  }

  @override
  Future<bool> getOledMode() async => _settings.oledMode;

  @override
  Future<void> setOledMode(bool enabled) async {
    _settings.oledMode = enabled;
  }

  @override
  Future<List<SkillTreeModel>> getAllTrees() async {
    return _store.values.map(_cloneTree).toList();
  }

  @override
  Future<Id> saveTree(SkillTreeModel tree) async {
    final id = tree.id == Isar.autoIncrement ? _nextId++ : tree.id;
    tree.id = id;
    _store[id] = _cloneTree(tree);
    return id;
  }

  @override
  Future<void> deleteTreeById(Id id) async {
    _store.remove(id);
  }

  @override
  Future<void> deleteTree(String treeName) async {
    _store.removeWhere((_, t) => t.name == treeName);
  }

  SkillTreeModel _cloneTree(SkillTreeModel source) {
    final copy = SkillTreeModel(
      name: source.name,
      nodes: source.nodes.map((n) => n.copy()).toList(),
      edges: source.edges
          .map(
            (e) => SkillEdgeModel(
              fromNodeId: e.fromNodeId,
              toNodeId: e.toNodeId,
            ),
          )
          .toList(),
      enforceLocks: source.enforceLocks,
      currentStreak: source.currentStreak,
      longestStreak: source.longestStreak,
      lastPracticeDate: source.lastPracticeDate,
      practiceDates: List<String>.from(source.practiceDates),
      practiceLog: List<String>.from(source.practiceLog),
      updatedAtIso: source.updatedAtIso,
    );
    copy.id = source.id;
    return copy;
  }
}

void main() {
  late _InMemorySkillTreeRepository repo;
  late SkillTreeBloc bloc;

  setUp(() {
    repo = _InMemorySkillTreeRepository();
    bloc = SkillTreeBloc(repo, syncPlatformServices: false);
  });

  tearDown(() async {
    await bloc.close();
  });

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('supports multi-tree create, select, rename, and delete', () async {
    bloc.add(CreateNewTree(name: 'Alpha'));
    await settle();
    expect(bloc.state.trees, hasLength(1));
    final alphaId = bloc.state.activeTree!.id;
    expect(bloc.state.activeTree!.name, 'Alpha');

    bloc.add(CreateNewTree(name: 'Beta'));
    await settle();
    expect(bloc.state.trees, hasLength(2));
    final betaId = bloc.state.activeTree!.id;
    expect(bloc.state.activeTree!.name, 'Beta');

    bloc.add(SelectTree(alphaId));
    await settle();
    expect(bloc.state.activeTree!.id, alphaId);

    bloc.add(RenameTree(alphaId, 'Alpha Renamed'));
    await settle();
    expect(bloc.state.activeTree!.name, 'Alpha Renamed');

    bloc.add(DeleteTree(alphaId));
    await settle();
    expect(bloc.state.trees, hasLength(1));
    expect(bloc.state.activeTree!.id, betaId);
  });

  test('enforces prerequisite locks and DAG cycle protection', () async {
    bloc.add(
      CreateNewTree(
        name: 'Flutter Template',
        template: skillTreeTemplates.first.build(),
      ),
    );
    await settle();

    final shipBefore = bloc.state.activeTree!.nodes.firstWhere(
      (n) => n.id == 'ship',
    );
    expect(shipBefore.locked, isTrue);

    // Attempting to level up a locked node is rejected with error message.
    bloc.add(EditLevel('ship', Level.rookie));
    await settle();
    expect(bloc.state.isErrorMessage, isTrue);
    expect(
      bloc.state.activeTree!.nodes.firstWhere((n) => n.id == 'ship').level,
      0,
    );

    // Adding a cycle edge ship -> root is rejected.
    bloc.add(AddPrerequisiteEdge('ship', 'root'));
    await settle();
    expect(bloc.state.isErrorMessage, isTrue);
    expect(
      bloc.state.activeTree!.edges.any(
        (e) => e.fromNodeId == 'ship' && e.toNodeId == 'root',
      ),
      isFalse,
    );

    // Disabling locks allows leveling up any node.
    bloc.add(ToggleEnforceLocks(false));
    await settle();
    bloc.add(EditLevel('ship', Level.veteran));
    await settle();
    expect(
      bloc.state.activeTree!.nodes.firstWhere((n) => n.id == 'ship').level,
      2,
    );
  });

  test('imports JSON, updates details, toggles checklist, and checks in', () async {
    final json = encodeTreePretty(skillTreeTemplates[1].build());
    bloc.add(ImportTreeJson(json));
    await settle();

    expect(bloc.state.activeTree, isNotNull);
    expect(bloc.state.activeTree!.name, 'Fitness Roadmap');

    bloc.add(
      UpdateNodeDetails(
        nodeId: 'root',
        notes: 'Updated notes',
        links: ['https://example.com'],
      ),
    );
    await settle();

    final root = bloc.state.activeTree!.nodes.firstWhere((n) => n.id == 'root');
    expect(root.notes, 'Updated notes');
    expect(root.links, ['https://example.com']);

    bloc.add(CheckInNode('root'));
    await settle();
    expect(bloc.state.activeTree!.currentStreak, 1);
    expect(bloc.state.lastLeveledUpNodeId, 'root');
  });

  test('rejects invalid JSON import safely', () async {
    bloc.add(ImportTreeJson('{not valid json'));
    await settle();
    expect(bloc.state.isErrorMessage, isTrue);
    expect(bloc.state.activeTree, isNull);
  });

  test('supports undo, redo, practice session logging, icon, and OLED toggle', () async {
    bloc.add(CreateNewTree(name: 'Practice Tree'));
    await settle();
    expect(bloc.state.canUndo, isFalse);

    bloc.add(UpdateNodeDetails(nodeId: 'root', iconKey: 'code', notes: 'v1'));
    await settle();
    expect(bloc.state.canUndo, isTrue);
    expect(bloc.state.activeTree!.nodes.first.iconKey, 'code');

    bloc.add(UndoAction());
    await settle();
    expect(bloc.state.activeTree!.nodes.first.iconKey, '');
    expect(bloc.state.canRedo, isTrue);

    bloc.add(RedoAction());
    await settle();
    expect(bloc.state.activeTree!.nodes.first.iconKey, 'code');

    bloc.add(LogPracticeSession('root', 25));
    await settle();
    expect(bloc.state.activeTree!.nodes.first.practiceMinutes, 25);
    expect(bloc.state.activeTree!.currentStreak, 1);

    expect(bloc.state.oledMode, isFalse);
    bloc.add(ToggleOledTheme());
    await settle();
    expect(bloc.state.oledMode, isTrue);

    // Persists across a fresh BLoC instance simulating app restart.
    bloc.add(ToggleReminders(true));
    await settle();
    bloc.add(SetReminderTime(hour: 21, minute: 30));
    await settle();

    final restartedBloc = SkillTreeBloc(repo, syncPlatformServices: false);
    restartedBloc.add(LoadInitialTreeData());
    await settle();
    expect(restartedBloc.state.oledMode, isTrue);
    expect(restartedBloc.state.remindersEnabled, isTrue);
    expect(restartedBloc.state.reminderHour, 21);
    expect(restartedBloc.state.reminderMinute, 30);
    await restartedBloc.close();
  });
}
