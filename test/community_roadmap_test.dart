import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/services/community_roadmap_service.dart';

void main() {
  group('Community roadmaps folder', () {
    test('index.json parses and every referenced roadmap JSON is a valid DAG', () {
      final indexFile = File('roadmaps/index.json');
      expect(indexFile.existsSync(), isTrue);

      final entries = parseRoadmapIndex(indexFile.readAsStringSync());
      expect(entries, isNotEmpty);

      for (final entry in entries) {
        final roadmapFile = File('roadmaps/${entry.file}');
        expect(
          roadmapFile.existsSync(),
          isTrue,
          reason: 'Missing roadmap file: ${entry.file}',
        );

        final tree = decodeTreeJson(roadmapFile.readAsStringSync());
        expect(tree.name, isNotEmpty);
        expect(tree.nodes.length, entry.nodeCount);

        final ids = tree.nodes.map((n) => n.id).toSet();
        for (final edge in tree.edges) {
          expect(ids.contains(edge.fromNodeId), isTrue);
          expect(ids.contains(edge.toNodeId), isTrue);
          final withoutEdge = tree.edges.where((e) => e != edge).toList();
          expect(
            wouldCreateCycle(withoutEdge, edge.fromNodeId, edge.toNodeId),
            isFalse,
            reason: 'Cycle detected in ${entry.file}',
          );
        }
      }
    });

    test('rejects invalid index payloads', () {
      expect(() => parseRoadmapIndex('[]'), throwsFormatException);
      expect(() => parseRoadmapIndex('{}'), throwsFormatException);
      expect(
        () => parseRoadmapIndex('{"roadmaps": [{"name": "No File"}]}'),
        throwsFormatException,
      );
    });
  });
}
