import 'dart:convert';
import 'dart:io';

import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';

const String kCommunityRoadmapsBaseUrl =
    'https://raw.githubusercontent.com/MD-DILDAR-MANDAL/libre_skill_tree/main/roadmaps';

class CommunityRoadmapEntry {
  const CommunityRoadmapEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.author,
    required this.file,
    required this.nodeCount,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String author;
  final String file;
  final int nodeCount;

  factory CommunityRoadmapEntry.fromJson(Map<String, dynamic> json) {
    final file = json['file'];
    if (file is! String || file.trim().isEmpty) {
      throw const FormatException('Roadmap entry missing "file" field.');
    }
    return CommunityRoadmapEntry(
      id: json['id'] is String ? json['id'] as String : file.trim(),
      name: json['name'] is String && (json['name'] as String).trim().isNotEmpty
          ? (json['name'] as String).trim()
          : 'Untitled Roadmap',
      category: json['category'] is String &&
              (json['category'] as String).trim().isNotEmpty
          ? (json['category'] as String).trim()
          : 'General',
      description:
          json['description'] is String ? json['description'] as String : '',
      author: json['author'] is String &&
              (json['author'] as String).trim().isNotEmpty
          ? (json['author'] as String).trim()
          : 'Community',
      file: file.trim(),
      nodeCount: json['nodeCount'] is num
          ? (json['nodeCount'] as num).round()
          : 0,
    );
  }
}

List<CommunityRoadmapEntry> parseRoadmapIndex(String rawJson) {
  final dynamic decoded = jsonDecode(rawJson);
  if (decoded is! Map || decoded['roadmaps'] is! List) {
    throw const FormatException(
      'Roadmap index must be a JSON object with a "roadmaps" list.',
    );
  }
  final list = decoded['roadmaps'] as List<dynamic>;
  final entries = <CommunityRoadmapEntry>[];
  for (final item in list) {
    if (item is Map) {
      entries.add(
        CommunityRoadmapEntry.fromJson(Map<String, dynamic>.from(item)),
      );
    }
  }
  return entries;
}

class CommunityRoadmapService {
  CommunityRoadmapService({this.baseUrl = kCommunityRoadmapsBaseUrl});

  final String baseUrl;

  Future<String> _fetchText(String url) async {
    final uri = Uri.parse(url);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(
        const Duration(seconds: 12),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'HTTP ${response.statusCode} while fetching roadmap data.',
          uri: uri,
        );
      }
      return await response.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }

  Future<List<CommunityRoadmapEntry>> fetchIndex() async {
    final raw = await _fetchText('$baseUrl/index.json');
    return parseRoadmapIndex(raw);
  }

  Future<String> fetchRoadmapJson(String fileOrUrl) async {
    final url = fileOrUrl.startsWith('http://') ||
            fileOrUrl.startsWith('https://')
        ? fileOrUrl
        : '$baseUrl/$fileOrUrl';
    final raw = await _fetchText(url);
    // Validate JSON schema before returning.
    decodeTreeJson(raw);
    return raw;
  }
}
