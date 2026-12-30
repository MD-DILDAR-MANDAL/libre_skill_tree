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
    });

    test('serializes fields with toJson', () {
      final node = SkillNodeModel(
        id: 'root',
        title: 'Goal',
        x: 10.5,
        y: 20.0,
        level: 2,
        locked: false,
      );

      expect(node.toJson(), {
        'id': 'root',
        'title': 'Goal',
        'x': 10.5,
        'y': 20.0,
        'level': 2,
        'locked': false,
      });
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
      expect(json['nodes'], hasLength(2));
      expect(json['edges'], [
        {'fromNodeId': 'root', 'toNodeId': 'n1'},
      ]);
    });
  });
}
