import 'dart:convert';

import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

String encodeTreePretty(SkillTreeModel tree) {
  return const JsonEncoder.withIndent('  ').convert(tree.toJson());
}

SkillTreeModel decodeTreeJson(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Paste a JSON skill tree before importing.');
  }

  final dynamic decoded = jsonDecode(trimmed);
  if (decoded is! Map) {
    throw const FormatException('Top-level JSON value must be an object.');
  }

  final tree = SkillTreeModel.fromJson(Map<String, dynamic>.from(decoded));

  // Filter out edges pointing to missing nodes and duplicate edges.
  final nodeIds = tree.nodes.map((n) => n.id).toSet();
  final seenEdges = <String>{};
  final cleanEdges = <SkillEdgeModel>[];
  for (final edge in tree.edges) {
    if (!nodeIds.contains(edge.fromNodeId) ||
        !nodeIds.contains(edge.toNodeId) ||
        edge.fromNodeId == edge.toNodeId) {
      continue;
    }
    final key = '${edge.fromNodeId}->${edge.toNodeId}';
    if (seenEdges.add(key)) {
      cleanEdges.add(edge);
    }
  }
  tree.edges = cleanEdges;

  recomputeLocks(tree);
  layoutSkillTree(tree.nodes, tree.edges);
  tree.updatedAtIso = DateTime.now().toIso8601String();
  return tree;
}
