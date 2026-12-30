import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_icons.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

enum AiProvider { gemini, openAiCompatible, ollama }

enum AiRoadmapSize {
  quick(5, 'Quick (5)'),
  standard(8, 'Standard (8)'),
  deep(12, 'Deep (12)');

  const AiRoadmapSize(this.nodeCount, this.label);
  final int nodeCount;
  final String label;
}

class AiRoadmapConfig {
  const AiRoadmapConfig({
    this.provider = AiProvider.gemini,
    this.apiKey = '',
    this.baseUrl = '',
    this.model = '',
  });

  final AiProvider provider;
  final String apiKey;
  final String baseUrl;
  final String model;

  String get effectiveBaseUrl {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isNotEmpty) return trimmed;
    switch (provider) {
      case AiProvider.gemini:
        return 'https://generativelanguage.googleapis.com/v1beta';
      case AiProvider.openAiCompatible:
        return 'https://api.openai.com/v1';
      case AiProvider.ollama:
        return 'http://10.0.2.2:11434/v1';
    }
  }

  String get effectiveModel {
    final trimmed = model.trim();
    if (trimmed.isNotEmpty) return trimmed;
    switch (provider) {
      case AiProvider.gemini:
        return 'gemini-2.5-flash';
      case AiProvider.openAiCompatible:
        return 'gpt-4o-mini';
      case AiProvider.ollama:
        return 'llama3.2';
    }
  }

  bool get requiresApiKey => provider != AiProvider.ollama;
}

class SanitizedAiRoadmap {
  const SanitizedAiRoadmap({
    required this.tree,
    required this.normalizedJson,
    required this.droppedCyclicEdges,
  });

  final SkillTreeModel tree;
  final String normalizedJson;
  final int droppedCyclicEdges;
}

String buildRoadmapPrompt({
  required String goal,
  required AiRoadmapSize size,
  String difficulty = 'Beginner',
}) {
  final validIcons = skillNodeIcons
      .where((i) => i.key.isNotEmpty)
      .map((i) => i.key)
      .join(', ');

  return '''
Create an acyclic skill roadmap DAG in JSON for the goal: "$goal".
Target level: $difficulty.
Number of nodes: exactly ${size.nodeCount} (starting with id "root").

Requirements:
- Return ONLY a valid JSON object (no markdown commentary).
- Root node must have "id": "root".
- Every node should include concrete, actionable checklist items (2-3 items) and short practical notes.
- Include real documentation/learning URLs in "links" only when you are sure they exist; otherwise use [].
- Allowed "iconKey" values: $validIcons (or "" for none).
- Edges must form a DAG (no cycles, no self-loops, every edge ID must exist in "nodes").
- Use "minParentLevel": 1 or 2 for meaningful unlock progression.

Exact JSON schema:
{
  "name": "Short Roadmap Title",
  "enforceLocks": true,
  "nodes": [
    {
      "id": "root",
      "title": "Short Skill Name",
      "level": 0,
      "iconKey": "code",
      "minParentLevel": 1,
      "notes": "Concise practical guidance.",
      "links": [],
      "checklist": [
        { "id": "c1", "text": "Concrete action item", "done": false }
      ]
    }
  ],
  "edges": [
    { "fromNodeId": "root", "toNodeId": "next_skill_id" }
  ]
}
'''.trim();
}

/// Extracts the outermost JSON object from raw model output (strips markdown fences or prose).
String extractJsonObject(String raw) {
  var cleaned = raw.trim();
  if (cleaned.isEmpty) {
    throw const FormatException('Response was empty.');
  }

  final fencedMatch = RegExp(
    r'```(?:json)?\s*([\s\S]*?)\s*```',
    caseSensitive: false,
  ).firstMatch(cleaned);
  if (fencedMatch != null && fencedMatch.group(1) != null) {
    cleaned = fencedMatch.group(1)!.trim();
  }

  final start = cleaned.indexOf('{');
  final end = cleaned.lastIndexOf('}');
  if (start == -1 || end == -1 || end <= start) {
    throw const FormatException('Could not find a JSON object in the response.');
  }
  return cleaned.substring(start, end + 1);
}

/// Validates, sanitizes icon keys, and strips any cyclic edges from AI-generated JSON.
SanitizedAiRoadmap sanitizeAndValidateAiTree(String rawResponse) {
  final jsonObject = extractJsonObject(rawResponse);
  final tree = decodeTreeJson(jsonObject);

  final validIconKeys = skillNodeIcons.map((i) => i.key).toSet();
  for (final node in tree.nodes) {
    if (!validIconKeys.contains(node.iconKey)) {
      node.iconKey = '';
    }
  }

  // Ensure a deterministic acyclic DAG by dropping any edge that introduces a cycle.
  final acyclicEdges = <SkillEdgeModel>[];
  int dropped = 0;
  for (final edge in tree.edges) {
    if (wouldCreateCycle(acyclicEdges, edge.fromNodeId, edge.toNodeId)) {
      dropped += 1;
      continue;
    }
    acyclicEdges.add(edge);
  }
  tree.edges = acyclicEdges;

  recomputeLocks(tree);
  layoutSkillTree(tree.nodes, tree.edges);

  return SanitizedAiRoadmap(
    tree: tree,
    normalizedJson: encodeTreePretty(tree),
    droppedCyclicEdges: dropped,
  );
}

class AiRoadmapService {
  AiRoadmapService._();
  static final AiRoadmapService instance = AiRoadmapService._();

  static const _storage = FlutterSecureStorage();
  static const _keyProvider = 'ai_provider';
  static const _keyBaseUrl = 'ai_base_url';
  static const _keyModel = 'ai_model';
  static const _keyApiKey = 'ai_api_key';

  Future<AiRoadmapConfig> loadConfig() async {
    try {
      final providerName = await _storage.read(key: _keyProvider);
      final provider = AiProvider.values.firstWhere(
        (p) => p.name == providerName,
        orElse: () => AiProvider.gemini,
      );
      final apiKey = await _storage.read(key: _keyApiKey) ?? '';
      final baseUrl = await _storage.read(key: _keyBaseUrl) ?? '';
      final model = await _storage.read(key: _keyModel) ?? '';
      return AiRoadmapConfig(
        provider: provider,
        apiKey: apiKey,
        baseUrl: baseUrl,
        model: model,
      );
    } catch (e) {
      debugPrint('AiRoadmapService loadConfig skipped: $e');
      return const AiRoadmapConfig();
    }
  }

  Future<void> saveConfig(AiRoadmapConfig config) async {
    await _storage.write(key: _keyProvider, value: config.provider.name);
    await _storage.write(key: _keyBaseUrl, value: config.baseUrl.trim());
    await _storage.write(key: _keyModel, value: config.model.trim());
    await _storage.write(key: _keyApiKey, value: config.apiKey.trim());
  }

  Future<void> clearApiKey() async {
    await _storage.delete(key: _keyApiKey);
  }

  Future<SanitizedAiRoadmap> generateRoadmap({
    required String goal,
    required AiRoadmapSize size,
    required String difficulty,
    required AiRoadmapConfig config,
  }) async {
    final trimmedGoal = goal.trim();
    if (trimmedGoal.isEmpty) {
      throw const FormatException('Enter a goal before generating.');
    }
    if (config.requiresApiKey && config.apiKey.trim().isEmpty) {
      throw const FormatException(
        'Enter your API key first, or use the free Prompt Builder tab.',
      );
    }

    final prompt = buildRoadmapPrompt(
      goal: trimmedGoal,
      size: size,
      difficulty: difficulty,
    );

    final rawText = config.provider == AiProvider.gemini
        ? await _callGemini(prompt, config)
        : await _callOpenAiCompatible(prompt, config);

    return sanitizeAndValidateAiTree(rawText);
  }

  Future<String> _callGemini(String prompt, AiRoadmapConfig config) async {
    final uri = Uri.parse(
      '${config.effectiveBaseUrl}/models/${config.effectiveModel}:generateContent',
    );
    final payload = jsonEncode(<String, dynamic>{
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.6,
        'responseMimeType': 'application/json',
      },
    });

    final responseText = await _postJson(
      uri,
      payload,
      headers: <String, String>{
        'x-goog-api-key': config.apiKey.trim(),
      },
    );

    final dynamic decoded = jsonDecode(responseText);
    if (decoded is Map && decoded['candidates'] is List) {
      final candidates = decoded['candidates'] as List<dynamic>;
      if (candidates.isNotEmpty) {
        final first = candidates.first;
        if (first is Map &&
            first['content'] is Map &&
            (first['content'] as Map)['parts'] is List) {
          final parts = (first['content'] as Map)['parts'] as List<dynamic>;
          if (parts.isNotEmpty && parts.first is Map) {
            final text = (parts.first as Map)['text'];
            if (text is String && text.trim().isNotEmpty) return text;
          }
        }
      }
    }
    throw const FormatException('Gemini returned an unexpected response shape.');
  }

  Future<String> _callOpenAiCompatible(
    String prompt,
    AiRoadmapConfig config,
  ) async {
    final uri = Uri.parse('${config.effectiveBaseUrl}/chat/completions');
    final payload = jsonEncode(<String, dynamic>{
      'model': config.effectiveModel,
      'temperature': 0.6,
      'messages': [
        {
          'role': 'system',
          'content':
              'You are a skill roadmap architect. Always respond with valid JSON only.',
        },
        {'role': 'user', 'content': prompt},
      ],
    });

    final headers = <String, String>{};
    if (config.apiKey.trim().isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] =
          'Bearer ${config.apiKey.trim()}';
    }

    final responseText = await _postJson(uri, payload, headers: headers);
    final dynamic decoded = jsonDecode(responseText);
    if (decoded is Map && decoded['choices'] is List) {
      final choices = decoded['choices'] as List<dynamic>;
      if (choices.isNotEmpty && choices.first is Map) {
        final message = (choices.first as Map)['message'];
        if (message is Map && message['content'] is String) {
          return message['content'] as String;
        }
      }
    }
    throw const FormatException(
      'AI endpoint returned an unexpected response shape.',
    );
  }

  Future<String> _postJson(
    Uri uri,
    String body, {
    required Map<String, String> headers,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      headers.forEach(request.headers.set);
      request.add(utf8.encode(body));

      final response = await request.close().timeout(
        const Duration(seconds: 45),
      );
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'HTTP ${response.statusCode}: ${_truncateError(text)}',
          uri: uri,
        );
      }
      return text;
    } finally {
      client.close(force: true);
    }
  }

  String _truncateError(String body) {
    final singleLine = body.replaceAll(RegExp(r'\s+'), ' ').trim();
    return singleLine.length > 180
        ? '${singleLine.substring(0, 180)}...'
        : singleLine;
  }
}
