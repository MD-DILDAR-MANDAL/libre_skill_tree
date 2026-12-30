import 'dart:collection';
import 'dart:math' as math;

import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

int _idCounter = 0;

/// Generates a unique node or checklist item ID without external dependencies.
String generateSkillId([String prefix = 'n']) {
  _idCounter += 1;
  return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
}

/// Formats a [DateTime] as `YYYY-MM-DD` (local calendar date).
String formatIsoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime? parseIsoDate(String? value) {
  if (value == null || value.isEmpty) return null;
  final parts = value.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

List<String> getParentIds(List<SkillEdgeModel> edges, String nodeId) {
  return edges
      .where((edge) => edge.toNodeId == nodeId)
      .map((edge) => edge.fromNodeId)
      .toSet()
      .toList();
}

List<String> getChildIds(List<SkillEdgeModel> edges, String nodeId) {
  return edges
      .where((edge) => edge.fromNodeId == nodeId)
      .map((edge) => edge.toNodeId)
      .toSet()
      .toList();
}

/// Returns true if adding edge `fromNodeId -> toNodeId` creates a cycle.
bool wouldCreateCycle(
  List<SkillEdgeModel> edges,
  String fromNodeId,
  String toNodeId,
) {
  if (fromNodeId == toNodeId) return true;

  // Check if `fromNodeId` is reachable starting from `toNodeId`.
  final visited = <String>{};
  final queue = Queue<String>()..add(toNodeId);

  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    if (current == fromNodeId) return true;
    if (!visited.add(current)) continue;
    for (final childId in getChildIds(edges, current)) {
      if (!visited.contains(childId)) {
        queue.add(childId);
      }
    }
  }
  return false;
}

/// Returns IDs of nodes to remove when deleting [targetNodeId] in a DAG.
/// Descendants that still have another surviving parent path from a root are preserved.
Set<String> getIdsToRemoveOnDelete(
  List<SkillNodeModel> nodes,
  List<SkillEdgeModel> edges,
  String targetNodeId,
) {
  final allIds = nodes.map((n) => n.id).toSet();
  if (!allIds.contains(targetNodeId)) return <String>{};

  final rootIds = nodes
      .where((n) => n.id == 'root' || getParentIds(edges, n.id).isEmpty)
      .map((n) => n.id)
      .toSet();

  // Edges remaining after removing targetNodeId
  final survivingEdges = edges
      .where((e) => e.fromNodeId != targetNodeId && e.toNodeId != targetNodeId)
      .toList();

  final reachable = <String>{};
  final queue = Queue<String>();
  for (final rootId in rootIds) {
    if (rootId != targetNodeId) {
      queue.add(rootId);
    }
  }

  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    if (!reachable.add(current)) continue;
    for (final childId in getChildIds(survivingEdges, current)) {
      if (allIds.contains(childId) && !reachable.contains(childId)) {
        queue.add(childId);
      }
    }
  }

  final removed = <String>{targetNodeId};
  for (final id in allIds) {
    if (!reachable.contains(id)) {
      removed.add(id);
    }
  }
  return removed;
}

/// Computes a DAG-aware layered layout with barycenter ordering to reduce edge crossings.
void layoutSkillTree(
  List<SkillNodeModel> nodes,
  List<SkillEdgeModel> edges, {
  double horizontalGap = 155,
  double verticalGap = 175,
}) {
  if (nodes.isEmpty) return;

  final nodeMap = <String, SkillNodeModel>{
    for (final node in nodes) node.id: node,
  };

  final validEdges = edges
      .where(
        (e) =>
            nodeMap.containsKey(e.fromNodeId) &&
            nodeMap.containsKey(e.toNodeId) &&
            e.fromNodeId != e.toNodeId,
      )
      .toList();

  final inDegree = <String, int>{for (final node in nodes) node.id: 0};
  final childrenMap = <String, List<String>>{
    for (final node in nodes) node.id: <String>[],
  };
  final parentsMap = <String, List<String>>{
    for (final node in nodes) node.id: <String>[],
  };

  for (final edge in validEdges) {
    if (!childrenMap[edge.fromNodeId]!.contains(edge.toNodeId)) {
      childrenMap[edge.fromNodeId]!.add(edge.toNodeId);
      parentsMap[edge.toNodeId]!.add(edge.fromNodeId);
      inDegree[edge.toNodeId] = (inDegree[edge.toNodeId] ?? 0) + 1;
    }
  }

  // Kahn's algorithm for longest-path layering
  final depth = <String, int>{for (final node in nodes) node.id: 0};
  final queue = Queue<String>();
  for (final node in nodes) {
    if ((inDegree[node.id] ?? 0) == 0) {
      queue.add(node.id);
    }
  }

  int processed = 0;
  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    processed += 1;
    final currentDepth = depth[current] ?? 0;
    for (final childId in childrenMap[current] ?? const <String>[]) {
      final nextDepth = currentDepth + 1;
      if (nextDepth > (depth[childId] ?? 0)) {
        depth[childId] = nextDepth;
      }
      inDegree[childId] = (inDegree[childId] ?? 1) - 1;
      if (inDegree[childId] == 0) {
        queue.add(childId);
      }
    }
  }

  // Keep any node that might be part of an imported cycle safely placed.
  if (processed < nodes.length) {
    final maxDepth = depth.values.fold<int>(0, math.max);
    for (final node in nodes) {
      if ((inDegree[node.id] ?? 0) > 0) {
        depth[node.id] = maxDepth + 1;
      }
    }
  }

  final layers = <int, List<SkillNodeModel>>{};
  for (final node in nodes) {
    final d = depth[node.id] ?? 0;
    layers.putIfAbsent(d, () => <SkillNodeModel>[]).add(node);
  }

  final sortedLayerKeys = layers.keys.toList()..sort();
  final xOrderIndex = <String, double>{};

  for (final layerKey in sortedLayerKeys) {
    final layerNodes = layers[layerKey]!;
    if (layerKey == 0) {
      layerNodes.sort((a, b) {
        if (a.id == 'root') return -1;
        if (b.id == 'root') return 1;
        return a.title.compareTo(b.title);
      });
    } else {
      layerNodes.sort((a, b) {
        final avgA = _barycenter(parentsMap[a.id] ?? const <String>[], xOrderIndex);
        final avgB = _barycenter(parentsMap[b.id] ?? const <String>[], xOrderIndex);
        final cmp = avgA.compareTo(avgB);
        if (cmp != 0) return cmp;
        return a.title.compareTo(b.title);
      });
    }

    final width = (layerNodes.length - 1) * horizontalGap;
    final startX = -width / 2;
    for (int i = 0; i < layerNodes.length; i++) {
      final node = layerNodes[i];
      node.x = startX + (i * horizontalGap);
      node.y = layerKey * verticalGap;
      xOrderIndex[node.id] = i.toDouble();
    }
  }
}

double _barycenter(List<String> parents, Map<String, double> orderIndex) {
  double total = 0;
  int count = 0;
  for (final parentId in parents) {
    final idx = orderIndex[parentId];
    if (idx != null) {
      total += idx;
      count += 1;
    }
  }
  return count == 0 ? 0 : total / count;
}

/// Recomputes `locked` state for every node based on `tree.enforceLocks`.
void recomputeLocks(SkillTreeModel tree) {
  if (!tree.enforceLocks) {
    for (final node in tree.nodes) {
      node.locked = false;
    }
    return;
  }

  final nodeMap = <String, SkillNodeModel>{
    for (final node in tree.nodes) node.id: node,
  };

  final parentsMap = <String, List<String>>{
    for (final node in tree.nodes) node.id: <String>[],
  };

  for (final edge in tree.edges) {
    if (nodeMap.containsKey(edge.fromNodeId) &&
        nodeMap.containsKey(edge.toNodeId)) {
      if (!parentsMap[edge.toNodeId]!.contains(edge.fromNodeId)) {
        parentsMap[edge.toNodeId]!.add(edge.fromNodeId);
      }
    }
  }

  final lockState = <String, bool>{};
  final visiting = <String>{};

  bool isLocked(String nodeId) {
    if (lockState.containsKey(nodeId)) return lockState[nodeId]!;
    if (!visiting.add(nodeId)) return false;

    final node = nodeMap[nodeId];
    if (node == null) {
      visiting.remove(nodeId);
      return false;
    }

    final parents = parentsMap[nodeId] ?? const <String>[];
    if (parents.isEmpty || nodeId == 'root') {
      lockState[nodeId] = false;
      visiting.remove(nodeId);
      return false;
    }

    bool locked = false;
    for (final parentId in parents) {
      final parent = nodeMap[parentId];
      if (parent == null) continue;
      if (isLocked(parentId) || parent.level < node.minParentLevel) {
        locked = true;
        break;
      }
    }

    lockState[nodeId] = locked;
    visiting.remove(nodeId);
    return locked;
  }

  for (final node in tree.nodes) {
    node.locked = isLocked(node.id);
  }
}

class SkillTreeProgress {
  const SkillTreeProgress({
    required this.totalNodes,
    required this.unstartedCount,
    required this.rookieCount,
    required this.veteranCount,
    required this.masteredCount,
    required this.lockedCount,
    required this.completionPercent,
    required this.totalChecklistItems,
    required this.doneChecklistItems,
  });

  final int totalNodes;
  final int unstartedCount;
  final int rookieCount;
  final int veteranCount;
  final int masteredCount;
  final int lockedCount;
  final double completionPercent;
  final int totalChecklistItems;
  final int doneChecklistItems;
}

SkillTreeProgress computeProgress(SkillTreeModel tree) {
  if (tree.nodes.isEmpty) {
    return const SkillTreeProgress(
      totalNodes: 0,
      unstartedCount: 0,
      rookieCount: 0,
      veteranCount: 0,
      masteredCount: 0,
      lockedCount: 0,
      completionPercent: 0,
      totalChecklistItems: 0,
      doneChecklistItems: 0,
    );
  }

  int unstarted = 0;
  int rookie = 0;
  int veteran = 0;
  int mastered = 0;
  int locked = 0;
  int levelSum = 0;
  int maxLevelSum = 0;
  int checklistTotal = 0;
  int checklistDone = 0;

  for (final node in tree.nodes) {
    if (node.locked) locked += 1;
    switch (node.level) {
      case 1:
        rookie += 1;
        break;
      case 2:
        veteran += 1;
        break;
      case 3:
        mastered += 1;
        break;
      default:
        unstarted += 1;
    }
    levelSum += node.level;
    maxLevelSum += node.maxLevel;
    checklistTotal += node.checklist.length;
    checklistDone += node.checklist.where((item) => item.done).length;
  }

  final percent = maxLevelSum == 0 ? 0.0 : (levelSum / maxLevelSum) * 100.0;

  return SkillTreeProgress(
    totalNodes: tree.nodes.length,
    unstartedCount: unstarted,
    rookieCount: rookie,
    veteranCount: veteran,
    masteredCount: mastered,
    lockedCount: locked,
    completionPercent: percent.clamp(0.0, 100.0),
    totalChecklistItems: checklistTotal,
    doneChecklistItems: checklistDone,
  );
}

/// Suggests a level (0..3) based on checklist completion ratio, or null if no checklist exists.
int? suggestedLevelFromChecklist(SkillNodeModel node) {
  if (node.checklist.isEmpty) return null;
  final done = node.checklist.where((item) => item.done).length;
  final ratio = done / node.checklist.length;
  if (done == 0) return 0;
  if (ratio >= 1.0) return 3;
  if (ratio >= 0.5) return 2;
  return 1;
}

enum SkillTreeFilter { all, inProgress, mastered, locked }

/// Returns nodes matching [query] (title or notes) and [filter].
List<SkillNodeModel> filterNodes(
  List<SkillNodeModel> nodes, {
  String query = '',
  SkillTreeFilter filter = SkillTreeFilter.all,
}) {
  final normalized = query.trim().toLowerCase();
  return nodes.where((node) {
    final matchesFilter = switch (filter) {
      SkillTreeFilter.all => true,
      SkillTreeFilter.locked => node.locked,
      SkillTreeFilter.mastered => node.level >= node.maxLevel,
      SkillTreeFilter.inProgress => !node.locked && node.level < node.maxLevel,
    };
    if (!matchesFilter) return false;
    if (normalized.isEmpty) return true;
    return node.title.toLowerCase().contains(normalized) ||
        node.notes.toLowerCase().contains(normalized);
  }).toList();
}

/// Returns a map of `YYYY-MM-DD -> activity count` combining `practiceDates` and `practiceLog`.
Map<String, int> getPracticeCountMap(SkillTreeModel tree) {
  final counts = <String, int>{};
  for (final date in tree.practiceDates) {
    counts[date] = 1;
  }
  for (final entry in tree.practiceLog) {
    final sep = entry.indexOf(':');
    if (sep <= 0) continue;
    final date = entry.substring(0, sep);
    final value = int.tryParse(entry.substring(sep + 1));
    if (value != null && value > 0) {
      counts[date] = value;
    }
  }
  return counts;
}

/// Records a daily practice check-in on [nodeId], optionally adding [minutes], and updates streaks.
void recordPractice(
  SkillTreeModel tree,
  String nodeId, {
  DateTime? now,
  int minutes = 0,
}) {
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final todayIso = formatIsoDate(todayDate);

  for (final node in tree.nodes) {
    if (node.id == nodeId) {
      node.lastPracticedIso = todayIso;
      if (minutes > 0) {
        node.practiceMinutes += minutes;
      }
      break;
    }
  }

  // Read existing counts before adding todayIso to practiceDates so a new day starts at 1.
  final countMap = getPracticeCountMap(tree);
  countMap[todayIso] = (countMap[todayIso] ?? 0) + 1;
  final logKeys = countMap.keys.toList()..sort();
  final trimmedKeys = logKeys.length > 180
      ? logKeys.sublist(logKeys.length - 180)
      : logKeys;
  tree.practiceLog = [
    for (final key in trimmedKeys) '$key:${countMap[key]}',
  ];

  final dateSet = tree.practiceDates.toSet()..add(todayIso);
  final sortedDates = dateSet.toList()..sort();
  // Keep up to 180 most recent dates.
  tree.practiceDates = sortedDates.length > 180
      ? sortedDates.sublist(sortedDates.length - 180)
      : sortedDates;

  final previousDate = parseIsoDate(tree.lastPracticeDate);
  if (previousDate == null) {
    tree.currentStreak = 1;
  } else {
    final diffDays = todayDate.difference(previousDate).inDays;
    if (diffDays == 0) {
      if (tree.currentStreak < 1) tree.currentStreak = 1;
    } else if (diffDays == 1) {
      tree.currentStreak += 1;
    } else if (diffDays > 1) {
      tree.currentStreak = 1;
    }
  }

  if (tree.currentStreak > tree.longestStreak) {
    tree.longestStreak = tree.currentStreak;
  }
  tree.lastPracticeDate = todayIso;
  tree.updatedAtIso = DateTime.now().toIso8601String();
}
