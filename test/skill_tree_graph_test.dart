import 'package:flutter_test/flutter_test.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_templates.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

void main() {
  group('DAG graph utilities', () {
    test('detects cycles before adding prerequisite edges', () {
      final edges = [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'a'),
        SkillEdgeModel(fromNodeId: 'a', toNodeId: 'b'),
      ];

      expect(wouldCreateCycle(edges, 'b', 'root'), isTrue);
      expect(wouldCreateCycle(edges, 'b', 'a'), isTrue);
      expect(wouldCreateCycle(edges, 'a', 'a'), isTrue);
      expect(wouldCreateCycle(edges, 'root', 'b'), isFalse);
    });

    test('preserves DAG child that still has another surviving parent', () {
      final nodes = [
        SkillNodeModel(id: 'root', title: 'Root'),
        SkillNodeModel(id: 'a', title: 'A'),
        SkillNodeModel(id: 'b', title: 'B'),
        SkillNodeModel(id: 'c', title: 'C'),
        SkillNodeModel(id: 'd', title: 'D'),
      ];
      final edges = [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'a'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'b'),
        SkillEdgeModel(fromNodeId: 'a', toNodeId: 'c'),
        SkillEdgeModel(fromNodeId: 'b', toNodeId: 'c'),
        SkillEdgeModel(fromNodeId: 'a', toNodeId: 'd'),
      ];

      final removed = getIdsToRemoveOnDelete(nodes, edges, 'a');
      expect(removed, {'a', 'd'});
      expect(removed.contains('c'), isFalse);
    });

    test('layouts DAG layers by longest path from root', () {
      final nodes = [
        SkillNodeModel(id: 'root', title: 'Root'),
        SkillNodeModel(id: 'a', title: 'A'),
        SkillNodeModel(id: 'b', title: 'B'),
        SkillNodeModel(id: 'goal', title: 'Goal'),
      ];
      final edges = [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'a'),
        SkillEdgeModel(fromNodeId: 'a', toNodeId: 'b'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'goal'),
        SkillEdgeModel(fromNodeId: 'b', toNodeId: 'goal'),
      ];

      layoutSkillTree(nodes, edges, verticalGap: 100);
      final byId = {for (final n in nodes) n.id: n};

      expect(byId['root']!.y, 0);
      expect(byId['a']!.y, 100);
      expect(byId['b']!.y, 200);
      expect(byId['goal']!.y, 300);
    });
  });

  group('Locks & progress', () {
    test('enforces multi-parent unlock requirements', () {
      final tree = SkillTreeModel(
        name: 'DAG',
        enforceLocks: true,
        nodes: [
          SkillNodeModel(id: 'root', title: 'Root', level: 1),
          SkillNodeModel(id: 'a', title: 'A', level: 2),
          SkillNodeModel(id: 'b', title: 'B', level: 1),
          SkillNodeModel(id: 'goal', title: 'Goal', minParentLevel: 2),
        ],
        edges: [
          SkillEdgeModel(fromNodeId: 'root', toNodeId: 'a'),
          SkillEdgeModel(fromNodeId: 'root', toNodeId: 'b'),
          SkillEdgeModel(fromNodeId: 'a', toNodeId: 'goal'),
          SkillEdgeModel(fromNodeId: 'b', toNodeId: 'goal'),
        ],
      );

      recomputeLocks(tree);
      expect(tree.nodes.firstWhere((n) => n.id == 'goal').locked, isTrue);

      tree.nodes.firstWhere((n) => n.id == 'b').level = 2;
      recomputeLocks(tree);
      expect(tree.nodes.firstWhere((n) => n.id == 'goal').locked, isFalse);

      tree.enforceLocks = false;
      tree.nodes.firstWhere((n) => n.id == 'b').level = 0;
      recomputeLocks(tree);
      expect(tree.nodes.every((n) => !n.locked), isTrue);
    });

    test('computes weighted progress and checklist level suggestions', () {
      final node = SkillNodeModel(
        id: 'n1',
        title: 'Tasked',
        level: 1,
        checklist: [
          SkillChecklistItem(id: '1', text: 'A', done: true),
          SkillChecklistItem(id: '2', text: 'B', done: true),
        ],
      );
      expect(suggestedLevelFromChecklist(node), 3);

      final tree = SkillTreeModel(
        name: 'Stats',
        nodes: [
          node,
          SkillNodeModel(id: 'n2', title: 'Master', level: 3),
        ],
        edges: const [],
      );
      final progress = computeProgress(tree);
      expect(progress.totalNodes, 2);
      expect(progress.masteredCount, 1);
      expect(progress.rookieCount, 1);
      expect(progress.doneChecklistItems, 2);
      expect(progress.totalChecklistItems, 2);
      expect(progress.completionPercent, closeTo(66.67, 0.1));
    });

    test('tracks daily streaks accurately', () {
      final tree = SkillTreeModel(
        name: 'Streak',
        nodes: [SkillNodeModel(id: 'root', title: 'Root')],
        edges: const [],
      );

      recordPractice(tree, 'root', now: DateTime(2026, 12, 1));
      expect(tree.currentStreak, 1);
      expect(tree.longestStreak, 1);

      // Same day check-in does not double-increment.
      recordPractice(tree, 'root', now: DateTime(2026, 12, 1));
      expect(tree.currentStreak, 1);

      // Next day increments.
      recordPractice(tree, 'root', now: DateTime(2026, 12, 2));
      expect(tree.currentStreak, 2);
      expect(tree.longestStreak, 2);

      // Gap resets current streak but preserves longest.
      recordPractice(tree, 'root', now: DateTime(2026, 12, 5));
      expect(tree.currentStreak, 1);
      expect(tree.longestStreak, 2);

      // Practice log tracks daily counts and minutes.
      recordPractice(tree, 'root', now: DateTime(2026, 12, 5), minutes: 25);
      final counts = getPracticeCountMap(tree);
      expect(counts['2026-12-01'], 2);
      expect(counts['2026-12-02'], 1);
      expect(counts['2026-12-05'], 2);
      expect(tree.nodes.first.practiceMinutes, 25);
    });

    test('filters nodes by query and status', () {
      final nodes = [
        SkillNodeModel(id: 'a', title: 'Dart Basics', notes: 'types', level: 3, locked: false),
        SkillNodeModel(id: 'b', title: 'Flutter UI', notes: 'widgets', level: 1, locked: false),
        SkillNodeModel(id: 'c', title: 'Ship App', notes: 'release', level: 0, locked: true),
      ];

      expect(filterNodes(nodes, query: 'widgets').map((n) => n.id), ['b']);
      expect(filterNodes(nodes, filter: SkillTreeFilter.mastered).map((n) => n.id), ['a']);
      expect(filterNodes(nodes, filter: SkillTreeFilter.inProgress).map((n) => n.id), ['b']);
      expect(filterNodes(nodes, filter: SkillTreeFilter.locked).map((n) => n.id), ['c']);
    });
  });

  group('JSON & templates', () {
    test('roundtrips JSON and rejects invalid payloads', () {
      final original = skillTreeTemplates.first.build();
      final encoded = encodeTreePretty(original);
      final decoded = decodeTreeJson(encoded);

      expect(decoded.name, original.name);
      expect(decoded.nodes.length, original.nodes.length);
      expect(decoded.edges.length, original.edges.length);

      expect(() => decodeTreeJson(''), throwsFormatException);
      expect(() => decodeTreeJson('[]'), throwsFormatException);
      expect(() => decodeTreeJson('{"name": "Empty", "nodes": []}'), throwsFormatException);
    });

    test('all starter templates are valid acyclic DAGs', () {
      for (final template in skillTreeTemplates) {
        final tree = template.build();
        expect(tree.nodes, isNotEmpty);
        final nodeIds = tree.nodes.map((n) => n.id).toSet();
        for (final edge in tree.edges) {
          expect(nodeIds.contains(edge.fromNodeId), isTrue);
          expect(nodeIds.contains(edge.toNodeId), isTrue);
          expect(edge.fromNodeId == edge.toNodeId, isFalse);
        }
      }
    });
  });
}
