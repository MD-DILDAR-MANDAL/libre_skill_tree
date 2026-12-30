// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_tree_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSkillTreeModelCollection on Isar {
  IsarCollection<SkillTreeModel> get skillTreeModels => this.collection();
}

const SkillTreeModelSchema = CollectionSchema(
  name: r'SkillTreeModel',
  id: 8840990309132602816,
  properties: {
    r'currentStreak': PropertySchema(
      id: 0,
      name: r'currentStreak',
      type: IsarType.long,
    ),
    r'edges': PropertySchema(
      id: 1,
      name: r'edges',
      type: IsarType.objectList,

      target: r'SkillEdgeModel',
    ),
    r'enforceLocks': PropertySchema(
      id: 2,
      name: r'enforceLocks',
      type: IsarType.bool,
    ),
    r'lastPracticeDate': PropertySchema(
      id: 3,
      name: r'lastPracticeDate',
      type: IsarType.string,
    ),
    r'longestStreak': PropertySchema(
      id: 4,
      name: r'longestStreak',
      type: IsarType.long,
    ),
    r'name': PropertySchema(id: 5, name: r'name', type: IsarType.string),
    r'nodes': PropertySchema(
      id: 6,
      name: r'nodes',
      type: IsarType.objectList,

      target: r'SkillNodeModel',
    ),
    r'practiceDates': PropertySchema(
      id: 7,
      name: r'practiceDates',
      type: IsarType.stringList,
    ),
    r'practiceLog': PropertySchema(
      id: 8,
      name: r'practiceLog',
      type: IsarType.stringList,
    ),
    r'updatedAtIso': PropertySchema(
      id: 9,
      name: r'updatedAtIso',
      type: IsarType.string,
    ),
  },

  estimateSize: _skillTreeModelEstimateSize,
  serialize: _skillTreeModelSerialize,
  deserialize: _skillTreeModelDeserialize,
  deserializeProp: _skillTreeModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {
    r'SkillNodeModel': SkillNodeModelSchema,
    r'SkillChecklistItem': SkillChecklistItemSchema,
    r'SkillEdgeModel': SkillEdgeModelSchema,
  },

  getId: _skillTreeModelGetId,
  getLinks: _skillTreeModelGetLinks,
  attach: _skillTreeModelAttach,
  version: '3.3.0',
);

int _skillTreeModelEstimateSize(
  SkillTreeModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.edges.length * 3;
  {
    final offsets = allOffsets[SkillEdgeModel]!;
    for (var i = 0; i < object.edges.length; i++) {
      final value = object.edges[i];
      bytesCount += SkillEdgeModelSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  {
    final value = object.lastPracticeDate;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.nodes.length * 3;
  {
    final offsets = allOffsets[SkillNodeModel]!;
    for (var i = 0; i < object.nodes.length; i++) {
      final value = object.nodes[i];
      bytesCount += SkillNodeModelSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  bytesCount += 3 + object.practiceDates.length * 3;
  {
    for (var i = 0; i < object.practiceDates.length; i++) {
      final value = object.practiceDates[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.practiceLog.length * 3;
  {
    for (var i = 0; i < object.practiceLog.length; i++) {
      final value = object.practiceLog[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.updatedAtIso;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _skillTreeModelSerialize(
  SkillTreeModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.currentStreak);
  writer.writeObjectList<SkillEdgeModel>(
    offsets[1],
    allOffsets,
    SkillEdgeModelSchema.serialize,
    object.edges,
  );
  writer.writeBool(offsets[2], object.enforceLocks);
  writer.writeString(offsets[3], object.lastPracticeDate);
  writer.writeLong(offsets[4], object.longestStreak);
  writer.writeString(offsets[5], object.name);
  writer.writeObjectList<SkillNodeModel>(
    offsets[6],
    allOffsets,
    SkillNodeModelSchema.serialize,
    object.nodes,
  );
  writer.writeStringList(offsets[7], object.practiceDates);
  writer.writeStringList(offsets[8], object.practiceLog);
  writer.writeString(offsets[9], object.updatedAtIso);
}

SkillTreeModel _skillTreeModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillTreeModel(
    currentStreak: reader.readLongOrNull(offsets[0]) ?? 0,
    edges:
        reader.readObjectList<SkillEdgeModel>(
          offsets[1],
          SkillEdgeModelSchema.deserialize,
          allOffsets,
          SkillEdgeModel(),
        ) ??
        [],
    enforceLocks: reader.readBoolOrNull(offsets[2]) ?? false,
    lastPracticeDate: reader.readStringOrNull(offsets[3]),
    longestStreak: reader.readLongOrNull(offsets[4]) ?? 0,
    name: reader.readString(offsets[5]),
    nodes:
        reader.readObjectList<SkillNodeModel>(
          offsets[6],
          SkillNodeModelSchema.deserialize,
          allOffsets,
          SkillNodeModel(),
        ) ??
        [],
    practiceDates: reader.readStringList(offsets[7]) ?? const <String>[],
    practiceLog: reader.readStringList(offsets[8]) ?? const <String>[],
    updatedAtIso: reader.readStringOrNull(offsets[9]),
  );
  object.id = id;
  return object;
}

P _skillTreeModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readObjectList<SkillEdgeModel>(
                offset,
                SkillEdgeModelSchema.deserialize,
                allOffsets,
                SkillEdgeModel(),
              ) ??
              [])
          as P;
    case 2:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readObjectList<SkillNodeModel>(
                offset,
                SkillNodeModelSchema.deserialize,
                allOffsets,
                SkillNodeModel(),
              ) ??
              [])
          as P;
    case 7:
      return (reader.readStringList(offset) ?? const <String>[]) as P;
    case 8:
      return (reader.readStringList(offset) ?? const <String>[]) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _skillTreeModelGetId(SkillTreeModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _skillTreeModelGetLinks(SkillTreeModel object) {
  return [];
}

void _skillTreeModelAttach(
  IsarCollection<dynamic> col,
  Id id,
  SkillTreeModel object,
) {
  object.id = id;
}

extension SkillTreeModelQueryWhereSort
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QWhere> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SkillTreeModelQueryWhere
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QWhereClause> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SkillTreeModelQueryFilter
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QFilterCondition> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  currentStreakEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'currentStreak', value: value),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  currentStreakGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'currentStreak',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  currentStreakLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'currentStreak',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  currentStreakBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'currentStreak',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'edges', length, true, length, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'edges', 0, true, 0, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'edges', 0, false, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'edges', 0, true, length, include);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'edges', length, include, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'edges',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  enforceLocksEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'enforceLocks', value: value),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastPracticeDate'),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPracticeDate'),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lastPracticeDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPracticeDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPracticeDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPracticeDate',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lastPracticeDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lastPracticeDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lastPracticeDate',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lastPracticeDate',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPracticeDate', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  lastPracticeDateIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lastPracticeDate', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  longestStreakEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'longestStreak', value: value),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  longestStreakGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'longestStreak',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  longestStreakLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'longestStreak',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  longestStreakBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'longestStreak',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'name',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'nodes', length, true, length, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'nodes', 0, true, 0, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'nodes', 0, false, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'nodes', 0, true, length, include);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'nodes', length, include, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'practiceDates',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'practiceDates',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'practiceDates',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'practiceDates',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'practiceDates',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'practiceDates',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'practiceDates',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'practiceDates',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'practiceDates', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'practiceDates', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceDates', length, true, length, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceDates', 0, true, 0, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceDates', 0, false, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceDates', 0, true, length, include);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceDates', length, include, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceDatesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'practiceDates',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'practiceLog',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'practiceLog',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'practiceLog',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'practiceLog',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'practiceLog',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'practiceLog',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'practiceLog',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'practiceLog',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'practiceLog', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'practiceLog', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceLog', length, true, length, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceLog', 0, true, 0, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceLog', 0, false, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceLog', 0, true, length, include);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'practiceLog', length, include, 999999, true);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  practiceLogLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'practiceLog',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'updatedAtIso'),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'updatedAtIso'),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'updatedAtIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'updatedAtIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'updatedAtIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'updatedAtIso',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'updatedAtIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'updatedAtIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'updatedAtIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'updatedAtIso',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'updatedAtIso', value: ''),
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  updatedAtIsoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'updatedAtIso', value: ''),
      );
    });
  }
}

extension SkillTreeModelQueryObject
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QFilterCondition> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  edgesElement(FilterQuery<SkillEdgeModel> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'edges');
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterFilterCondition>
  nodesElement(FilterQuery<SkillNodeModel> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'nodes');
    });
  }
}

extension SkillTreeModelQueryLinks
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QFilterCondition> {}

extension SkillTreeModelQuerySortBy
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QSortBy> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByCurrentStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentStreak', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByCurrentStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentStreak', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByEnforceLocks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enforceLocks', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByEnforceLocksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enforceLocks', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByLastPracticeDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPracticeDate', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByLastPracticeDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPracticeDate', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByLongestStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'longestStreak', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByLongestStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'longestStreak', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByUpdatedAtIso() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtIso', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  sortByUpdatedAtIsoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtIso', Sort.desc);
    });
  }
}

extension SkillTreeModelQuerySortThenBy
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QSortThenBy> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByCurrentStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentStreak', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByCurrentStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentStreak', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByEnforceLocks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enforceLocks', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByEnforceLocksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'enforceLocks', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByLastPracticeDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPracticeDate', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByLastPracticeDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastPracticeDate', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByLongestStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'longestStreak', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByLongestStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'longestStreak', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByUpdatedAtIso() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtIso', Sort.asc);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QAfterSortBy>
  thenByUpdatedAtIsoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAtIso', Sort.desc);
    });
  }
}

extension SkillTreeModelQueryWhereDistinct
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct> {
  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByCurrentStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currentStreak');
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByEnforceLocks() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'enforceLocks');
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByLastPracticeDate({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'lastPracticeDate',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByLongestStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'longestStreak');
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct> distinctByName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByPracticeDates() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'practiceDates');
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByPracticeLog() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'practiceLog');
    });
  }

  QueryBuilder<SkillTreeModel, SkillTreeModel, QDistinct>
  distinctByUpdatedAtIso({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAtIso', caseSensitive: caseSensitive);
    });
  }
}

extension SkillTreeModelQueryProperty
    on QueryBuilder<SkillTreeModel, SkillTreeModel, QQueryProperty> {
  QueryBuilder<SkillTreeModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SkillTreeModel, int, QQueryOperations> currentStreakProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currentStreak');
    });
  }

  QueryBuilder<SkillTreeModel, List<SkillEdgeModel>, QQueryOperations>
  edgesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'edges');
    });
  }

  QueryBuilder<SkillTreeModel, bool, QQueryOperations> enforceLocksProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'enforceLocks');
    });
  }

  QueryBuilder<SkillTreeModel, String?, QQueryOperations>
  lastPracticeDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPracticeDate');
    });
  }

  QueryBuilder<SkillTreeModel, int, QQueryOperations> longestStreakProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'longestStreak');
    });
  }

  QueryBuilder<SkillTreeModel, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<SkillTreeModel, List<SkillNodeModel>, QQueryOperations>
  nodesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nodes');
    });
  }

  QueryBuilder<SkillTreeModel, List<String>, QQueryOperations>
  practiceDatesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'practiceDates');
    });
  }

  QueryBuilder<SkillTreeModel, List<String>, QQueryOperations>
  practiceLogProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'practiceLog');
    });
  }

  QueryBuilder<SkillTreeModel, String?, QQueryOperations>
  updatedAtIsoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAtIso');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const SkillChecklistItemSchema = Schema(
  name: r'SkillChecklistItem',
  id: -6592819263074378531,
  properties: {
    r'done': PropertySchema(id: 0, name: r'done', type: IsarType.bool),
    r'id': PropertySchema(id: 1, name: r'id', type: IsarType.string),
    r'text': PropertySchema(id: 2, name: r'text', type: IsarType.string),
  },

  estimateSize: _skillChecklistItemEstimateSize,
  serialize: _skillChecklistItemSerialize,
  deserialize: _skillChecklistItemDeserialize,
  deserializeProp: _skillChecklistItemDeserializeProp,
);

int _skillChecklistItemEstimateSize(
  SkillChecklistItem object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.id.length * 3;
  bytesCount += 3 + object.text.length * 3;
  return bytesCount;
}

void _skillChecklistItemSerialize(
  SkillChecklistItem object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.done);
  writer.writeString(offsets[1], object.id);
  writer.writeString(offsets[2], object.text);
}

SkillChecklistItem _skillChecklistItemDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillChecklistItem(
    done: reader.readBoolOrNull(offsets[0]) ?? false,
    id: reader.readStringOrNull(offsets[1]) ?? '',
    text: reader.readStringOrNull(offsets[2]) ?? '',
  );
  return object;
}

P _skillChecklistItemDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension SkillChecklistItemQueryFilter
    on QueryBuilder<SkillChecklistItem, SkillChecklistItem, QFilterCondition> {
  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  doneEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'done', value: value),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'id',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'text',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'text',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'text',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'text', value: ''),
      );
    });
  }

  QueryBuilder<SkillChecklistItem, SkillChecklistItem, QAfterFilterCondition>
  textIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'text', value: ''),
      );
    });
  }
}

extension SkillChecklistItemQueryObject
    on QueryBuilder<SkillChecklistItem, SkillChecklistItem, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const SkillNodeModelSchema = Schema(
  name: r'SkillNodeModel',
  id: 6212713728648618293,
  properties: {
    r'checklist': PropertySchema(
      id: 0,
      name: r'checklist',
      type: IsarType.objectList,

      target: r'SkillChecklistItem',
    ),
    r'iconKey': PropertySchema(id: 1, name: r'iconKey', type: IsarType.string),
    r'id': PropertySchema(id: 2, name: r'id', type: IsarType.string),
    r'lastPracticedIso': PropertySchema(
      id: 3,
      name: r'lastPracticedIso',
      type: IsarType.string,
    ),
    r'level': PropertySchema(id: 4, name: r'level', type: IsarType.long),
    r'links': PropertySchema(id: 5, name: r'links', type: IsarType.stringList),
    r'locked': PropertySchema(id: 6, name: r'locked', type: IsarType.bool),
    r'maxLevel': PropertySchema(id: 7, name: r'maxLevel', type: IsarType.long),
    r'minParentLevel': PropertySchema(
      id: 8,
      name: r'minParentLevel',
      type: IsarType.long,
    ),
    r'notes': PropertySchema(id: 9, name: r'notes', type: IsarType.string),
    r'practiceMinutes': PropertySchema(
      id: 10,
      name: r'practiceMinutes',
      type: IsarType.long,
    ),
    r'title': PropertySchema(id: 11, name: r'title', type: IsarType.string),
    r'x': PropertySchema(id: 12, name: r'x', type: IsarType.double),
    r'y': PropertySchema(id: 13, name: r'y', type: IsarType.double),
  },

  estimateSize: _skillNodeModelEstimateSize,
  serialize: _skillNodeModelSerialize,
  deserialize: _skillNodeModelDeserialize,
  deserializeProp: _skillNodeModelDeserializeProp,
);

int _skillNodeModelEstimateSize(
  SkillNodeModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.checklist.length * 3;
  {
    final offsets = allOffsets[SkillChecklistItem]!;
    for (var i = 0; i < object.checklist.length; i++) {
      final value = object.checklist[i];
      bytesCount += SkillChecklistItemSchema.estimateSize(
        value,
        offsets,
        allOffsets,
      );
    }
  }
  bytesCount += 3 + object.iconKey.length * 3;
  bytesCount += 3 + object.id.length * 3;
  {
    final value = object.lastPracticedIso;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.links.length * 3;
  {
    for (var i = 0; i < object.links.length; i++) {
      final value = object.links[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.notes.length * 3;
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _skillNodeModelSerialize(
  SkillNodeModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObjectList<SkillChecklistItem>(
    offsets[0],
    allOffsets,
    SkillChecklistItemSchema.serialize,
    object.checklist,
  );
  writer.writeString(offsets[1], object.iconKey);
  writer.writeString(offsets[2], object.id);
  writer.writeString(offsets[3], object.lastPracticedIso);
  writer.writeLong(offsets[4], object.level);
  writer.writeStringList(offsets[5], object.links);
  writer.writeBool(offsets[6], object.locked);
  writer.writeLong(offsets[7], object.maxLevel);
  writer.writeLong(offsets[8], object.minParentLevel);
  writer.writeString(offsets[9], object.notes);
  writer.writeLong(offsets[10], object.practiceMinutes);
  writer.writeString(offsets[11], object.title);
  writer.writeDouble(offsets[12], object.x);
  writer.writeDouble(offsets[13], object.y);
}

SkillNodeModel _skillNodeModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillNodeModel(
    checklist:
        reader.readObjectList<SkillChecklistItem>(
          offsets[0],
          SkillChecklistItemSchema.deserialize,
          allOffsets,
          SkillChecklistItem(),
        ) ??
        const <SkillChecklistItem>[],
    iconKey: reader.readStringOrNull(offsets[1]) ?? '',
    id: reader.readStringOrNull(offsets[2]) ?? '',
    lastPracticedIso: reader.readStringOrNull(offsets[3]),
    level: reader.readLongOrNull(offsets[4]) ?? 0,
    links: reader.readStringList(offsets[5]) ?? const <String>[],
    locked: reader.readBoolOrNull(offsets[6]) ?? true,
    maxLevel: reader.readLongOrNull(offsets[7]) ?? 3,
    minParentLevel: reader.readLongOrNull(offsets[8]) ?? 1,
    notes: reader.readStringOrNull(offsets[9]) ?? '',
    practiceMinutes: reader.readLongOrNull(offsets[10]) ?? 0,
    title: reader.readStringOrNull(offsets[11]) ?? '',
    x: reader.readDoubleOrNull(offsets[12]) ?? 0,
    y: reader.readDoubleOrNull(offsets[13]) ?? 0,
  );
  return object;
}

P _skillNodeModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectList<SkillChecklistItem>(
                offset,
                SkillChecklistItemSchema.deserialize,
                allOffsets,
                SkillChecklistItem(),
              ) ??
              const <SkillChecklistItem>[])
          as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 5:
      return (reader.readStringList(offset) ?? const <String>[]) as P;
    case 6:
      return (reader.readBoolOrNull(offset) ?? true) as P;
    case 7:
      return (reader.readLongOrNull(offset) ?? 3) as P;
    case 8:
      return (reader.readLongOrNull(offset) ?? 1) as P;
    case 9:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 10:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 11:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 12:
      return (reader.readDoubleOrNull(offset) ?? 0) as P;
    case 13:
      return (reader.readDoubleOrNull(offset) ?? 0) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension SkillNodeModelQueryFilter
    on QueryBuilder<SkillNodeModel, SkillNodeModel, QFilterCondition> {
  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'checklist', length, true, length, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'checklist', 0, true, 0, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'checklist', 0, false, 999999, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'checklist', 0, true, length, include);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'checklist', length, include, 999999, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'checklist',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'iconKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'iconKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'iconKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'iconKey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'iconKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'iconKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'iconKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'iconKey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'iconKey', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  iconKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'iconKey', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> idEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'id',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> idMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'id',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'id', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastPracticedIso'),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPracticedIso'),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lastPracticedIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastPracticedIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastPracticedIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPracticedIso',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lastPracticedIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lastPracticedIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lastPracticedIso',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lastPracticedIso',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPracticedIso', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lastPracticedIsoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lastPracticedIso', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  levelEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'level', value: value),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  levelGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'level',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  levelLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'level',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  levelBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'level',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'links',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'links',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'links',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'links',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'links',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'links',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'links',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'links',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'links', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'links', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'links', length, true, length, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'links', 0, true, 0, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'links', 0, false, 999999, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'links', 0, true, length, include);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'links', length, include, 999999, true);
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  linksLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'links',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  lockedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'locked', value: value),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  maxLevelEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'maxLevel', value: value),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  maxLevelGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'maxLevel',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  maxLevelLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'maxLevel',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  maxLevelBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'maxLevel',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  minParentLevelEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'minParentLevel', value: value),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  minParentLevelGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'minParentLevel',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  minParentLevelLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'minParentLevel',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  minParentLevelBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'minParentLevel',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'notes',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'notes',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'notes',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'notes',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'notes',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'notes',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'notes',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'notes',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'notes', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'notes', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  practiceMinutesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'practiceMinutes', value: value),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  practiceMinutesGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'practiceMinutes',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  practiceMinutesLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'practiceMinutes',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  practiceMinutesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'practiceMinutes',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'title',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'title',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'title',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'title', value: ''),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> xEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'x', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  xGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'x',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> xLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'x',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> xBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'x',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> yEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'y', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  yGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'y',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> yLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'y',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition> yBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'y',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }
}

extension SkillNodeModelQueryObject
    on QueryBuilder<SkillNodeModel, SkillNodeModel, QFilterCondition> {
  QueryBuilder<SkillNodeModel, SkillNodeModel, QAfterFilterCondition>
  checklistElement(FilterQuery<SkillChecklistItem> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'checklist');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const SkillEdgeModelSchema = Schema(
  name: r'SkillEdgeModel',
  id: 4650924440982329313,
  properties: {
    r'fromNodeId': PropertySchema(
      id: 0,
      name: r'fromNodeId',
      type: IsarType.string,
    ),
    r'toNodeId': PropertySchema(
      id: 1,
      name: r'toNodeId',
      type: IsarType.string,
    ),
  },

  estimateSize: _skillEdgeModelEstimateSize,
  serialize: _skillEdgeModelSerialize,
  deserialize: _skillEdgeModelDeserialize,
  deserializeProp: _skillEdgeModelDeserializeProp,
);

int _skillEdgeModelEstimateSize(
  SkillEdgeModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.fromNodeId.length * 3;
  bytesCount += 3 + object.toNodeId.length * 3;
  return bytesCount;
}

void _skillEdgeModelSerialize(
  SkillEdgeModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.fromNodeId);
  writer.writeString(offsets[1], object.toNodeId);
}

SkillEdgeModel _skillEdgeModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillEdgeModel(
    fromNodeId: reader.readStringOrNull(offsets[0]) ?? '',
    toNodeId: reader.readStringOrNull(offsets[1]) ?? '',
  );
  return object;
}

P _skillEdgeModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension SkillEdgeModelQueryFilter
    on QueryBuilder<SkillEdgeModel, SkillEdgeModel, QFilterCondition> {
  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'fromNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'fromNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'fromNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fromNodeId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'fromNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'fromNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'fromNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'fromNodeId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fromNodeId', value: ''),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  fromNodeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'fromNodeId', value: ''),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'toNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'toNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'toNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'toNodeId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'toNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'toNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'toNodeId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'toNodeId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'toNodeId', value: ''),
      );
    });
  }

  QueryBuilder<SkillEdgeModel, SkillEdgeModel, QAfterFilterCondition>
  toNodeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'toNodeId', value: ''),
      );
    });
  }
}

extension SkillEdgeModelQueryObject
    on QueryBuilder<SkillEdgeModel, SkillEdgeModel, QFilterCondition> {}
