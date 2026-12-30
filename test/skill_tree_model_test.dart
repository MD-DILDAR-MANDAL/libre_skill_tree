import 'package:flutter_test/flutter_test.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

void main() {
  group('SkillNodeModel', () {
    test('uses expected default values', () {
      final node = SkillNodeModel();

      expect(node.id, '');
      expect(node.title, '');
      expect(node.x, 0);
      expect(node.y, 0);
      expect(node.level, 0);
      expect(node.maxLevel, 3);
      expect(node.locked, isTrue);
      expect(node.notes, '');
      expect(node.links, isEmpty);
      expect(node.checklist, isEmpty);
      expect(node.minParentLevel, 1);
      expect(node.lastPracticedIso, isNull);
    });

    test('serializes and deserializes full fields', () {
      final node = SkillNodeModel(
        id: 'root',
        title: 'Goal',
        x: 10.5,
        y: 20.0,
        level: 2,
        locked: false,
        notes: 'Practice daily',
        links: ['https://example.com'],
        checklist: [
          SkillChecklistItem(id: 'c1', text: 'Read docs', done: true),
        ],
        minParentLevel: 2,
        lastPracticedIso: '2026-12-30',
      );

      final roundTripped = SkillNodeModel.fromJson(node.toJson());
      expect(roundTripped.id, 'root');
      expect(roundTripped.title, 'Goal');
      expect(roundTripped.x, 10.5);
      expect(roundTripped.y, 20.0);
      expect(roundTripped.level, 2);
      expect(roundTripped.locked, isFalse);
      expect(roundTripped.notes, 'Practice daily');
      expect(roundTripped.links, ['https://example.com']);
      expect(roundTripped.checklist, hasLength(1));
      expect(roundTripped.checklist.first.done, isTrue);
      expect(roundTripped.minParentLevel, 2);
      expect(roundTripped.lastPracticedIso, '2026-12-30');
    });

    test('parses legacy JSON without new fields', () {
      final node = SkillNodeModel.fromJson({
        'id': 'legacy',
        'title': 'Old Node',
        'x': 0,
        'y': 10,
        'level': 1,
        'locked': false,
      });

      expect(node.notes, '');
      expect(node.links, isEmpty);
      expect(node.checklist, isEmpty);
      expect(node.minParentLevel, 1);
    });
  });

  group('SkillEdgeModel', () {
    test('serializes fields with toJson', () {
      final edge = SkillEdgeModel(fromNodeId: 'root', toNodeId: 'child');

      expect(edge.toJson(), {
        'fromNodeId': 'root',
        'toNodeId': 'child',
      });
    });
  });

  group('SkillTreeModel', () {
    test('serializes nested nodes and edges with toJson', () {
      final tree = SkillTreeModel(
        name: 'My Tree',
        enforceLocks: true,
        nodes: [
          SkillNodeModel(id: 'root', title: 'Root', locked: false),
          SkillNodeModel(id: 'n1', title: 'Child'),
        ],
        edges: [
          SkillEdgeModel(fromNodeId: 'root', toNodeId: 'n1'),
        ],
      );

      final json = tree.toJson();

      expect(json['name'], 'My Tree');
      expect(json['enforceLocks'], isTrue);
      expect(json['nodes'], hasLength(2));
      expect(json['edges'], [
        {'fromNodeId': 'root', 'toNodeId': 'n1'},
      ]);
    });
  });
}
