import 'package:isar_community/isar.dart';

part 'skill_tree_model.g.dart';

@Collection()
class SkillTreeModel {
  Id id = Isar.autoIncrement;

  late String name;
  late List<SkillNodeModel> nodes;
  late List<SkillEdgeModel> edges;
  bool enforceLocks;
  int currentStreak;
  int longestStreak;
  String? lastPracticeDate;
  late List<String> practiceDates;
  late List<String> practiceLog;
  String? updatedAtIso;

  SkillTreeModel({
    required this.name,
    required List<SkillNodeModel> nodes,
    required List<SkillEdgeModel> edges,
    this.enforceLocks = false,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastPracticeDate,
    List<String> practiceDates = const <String>[],
    List<String> practiceLog = const <String>[],
    this.updatedAtIso,
  }) : nodes = List<SkillNodeModel>.from(nodes),
       edges = List<SkillEdgeModel>.from(edges),
       practiceDates = List<String>.from(practiceDates),
       practiceLog = List<String>.from(practiceLog);

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'enforceLocks': enforceLocks,
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
    'lastPracticeDate': lastPracticeDate,
    'practiceDates': practiceDates,
    'practiceLog': practiceLog,
    'updatedAtIso': updatedAtIso,
    'nodes': nodes.map((e) => e.toJson()).toList(),
    'edges': edges.map((e) => e.toJson()).toList(),
  };

  factory SkillTreeModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'];
    final name = rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : 'Imported Skill Tree';

    final rawNodes = json['nodes'];
    if (rawNodes is! List || rawNodes.isEmpty) {
      throw const FormatException('JSON must contain a non-empty "nodes" list.');
    }

    final nodes = <SkillNodeModel>[];
    for (final item in rawNodes) {
      if (item is! Map) {
        throw const FormatException('Each node must be a JSON object.');
      }
      nodes.add(SkillNodeModel.fromJson(Map<String, dynamic>.from(item)));
    }

    final rawEdges = json['edges'];
    final edges = <SkillEdgeModel>[];
    if (rawEdges is List) {
      for (final item in rawEdges) {
        if (item is! Map) {
          throw const FormatException('Each edge must be a JSON object.');
        }
        edges.add(SkillEdgeModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    final rawPracticeDates = json['practiceDates'];
    final practiceDates = rawPracticeDates is List
        ? rawPracticeDates.whereType<String>().toList()
        : <String>[];

    final rawPracticeLog = json['practiceLog'];
    final practiceLog = rawPracticeLog is List
        ? rawPracticeLog.whereType<String>().toList()
        : <String>[];

    return SkillTreeModel(
      name: name,
      nodes: nodes,
      edges: edges,
      enforceLocks: json['enforceLocks'] is bool
          ? json['enforceLocks'] as bool
          : false,
      currentStreak: _readInt(json['currentStreak']),
      longestStreak: _readInt(json['longestStreak']),
      lastPracticeDate: json['lastPracticeDate'] is String
          ? json['lastPracticeDate'] as String
          : null,
      practiceDates: practiceDates,
      practiceLog: practiceLog,
      updatedAtIso: json['updatedAtIso'] is String
          ? json['updatedAtIso'] as String
          : null,
    );
  }
}

@embedded
class SkillChecklistItem {
  late String id;
  late String text;
  late bool done;

  SkillChecklistItem({this.id = '', this.text = '', this.done = false});

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'text': text,
    'done': done,
  };

  factory SkillChecklistItem.fromJson(Map<String, dynamic> json) {
    return SkillChecklistItem(
      id: json['id'] is String ? json['id'] as String : '',
      text: json['text'] is String ? json['text'] as String : '',
      done: json['done'] is bool ? json['done'] as bool : false,
    );
  }
}

@embedded
class SkillNodeModel {
  late String id;
  late String title;
  late double x;
  late double y;
  late int level;
  late int maxLevel;
  late bool locked;
  late String notes;
  late List<String> links;
  late List<SkillChecklistItem> checklist;
  late int minParentLevel;
  String? lastPracticedIso;
  late int practiceMinutes;
  late String iconKey;

  SkillNodeModel({
    this.id = '',
    this.title = '',
    this.x = 0,
    this.y = 0,
    this.level = 0,
    this.maxLevel = 3,
    this.locked = true,
    this.notes = '',
    List<String> links = const <String>[],
    List<SkillChecklistItem> checklist = const <SkillChecklistItem>[],
    this.minParentLevel = 1,
    this.lastPracticedIso,
    this.practiceMinutes = 0,
    this.iconKey = '',
  }) : links = List<String>.from(links),
       checklist = List<SkillChecklistItem>.from(checklist);

  SkillNodeModel copy() {
    return SkillNodeModel(
      id: id,
      title: title,
      x: x,
      y: y,
      level: level,
      maxLevel: maxLevel,
      locked: locked,
      notes: notes,
      links: List<String>.from(links),
      checklist: checklist
          .map(
            (item) => SkillChecklistItem(
              id: item.id,
              text: item.text,
              done: item.done,
            ),
          )
          .toList(),
      minParentLevel: minParentLevel,
      lastPracticedIso: lastPracticedIso,
      practiceMinutes: practiceMinutes,
      iconKey: iconKey,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'x': x,
    'y': y,
    'level': level,
    'maxLevel': maxLevel,
    'locked': locked,
    'notes': notes,
    'links': links,
    'checklist': checklist.map((e) => e.toJson()).toList(),
    'minParentLevel': minParentLevel,
    'lastPracticedIso': lastPracticedIso,
    'practiceMinutes': practiceMinutes,
    'iconKey': iconKey,
  };

  factory SkillNodeModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('Each node must have a non-empty "id".');
    }

    final rawLinks = json['links'];
    final links = rawLinks is List
        ? rawLinks.whereType<String>().toList()
        : <String>[];

    final rawChecklist = json['checklist'];
    final checklist = <SkillChecklistItem>[];
    if (rawChecklist is List) {
      for (final item in rawChecklist) {
        if (item is Map) {
          checklist.add(
            SkillChecklistItem.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawLevel = _readInt(json['level']);
    final rawMaxLevel = json['maxLevel'] == null ? 3 : _readInt(json['maxLevel']);
    final maxLevel = rawMaxLevel < 1 ? 3 : rawMaxLevel;

    return SkillNodeModel(
      id: id.trim(),
      title: json['title'] is String ? json['title'] as String : 'Untitled',
      x: _readDouble(json['x']),
      y: _readDouble(json['y']),
      level: rawLevel.clamp(0, maxLevel),
      maxLevel: maxLevel,
      locked: json['locked'] is bool ? json['locked'] as bool : false,
      notes: json['notes'] is String ? json['notes'] as String : '',
      links: links,
      checklist: checklist,
      minParentLevel: json['minParentLevel'] == null
          ? 1
          : _readInt(json['minParentLevel']).clamp(0, 3),
      lastPracticedIso: json['lastPracticedIso'] is String
          ? json['lastPracticedIso'] as String
          : null,
      practiceMinutes: _readInt(json['practiceMinutes']),
      iconKey: json['iconKey'] is String ? json['iconKey'] as String : '',
    );
  }
}

@embedded
class SkillEdgeModel {
  late String fromNodeId;
  late String toNodeId;

  SkillEdgeModel({this.fromNodeId = '', this.toNodeId = ''});

  Map<String, dynamic> toJson() => <String, dynamic>{
    'fromNodeId': fromNodeId,
    'toNodeId': toNodeId,
  };

  factory SkillEdgeModel.fromJson(Map<String, dynamic> json) {
    final fromNodeId = json['fromNodeId'];
    final toNodeId = json['toNodeId'];
    if (fromNodeId is! String ||
        fromNodeId.trim().isEmpty ||
        toNodeId is! String ||
        toNodeId.trim().isEmpty) {
      throw const FormatException(
        'Each edge must have non-empty "fromNodeId" and "toNodeId".',
      );
    }
    return SkillEdgeModel(
      fromNodeId: fromNodeId.trim(),
      toNodeId: toNodeId.trim(),
    );
  }
}

int _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return 0;
}

double _readDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return 0.0;
}
