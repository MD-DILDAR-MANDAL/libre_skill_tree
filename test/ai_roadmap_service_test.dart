import 'package:flutter_test/flutter_test.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/services/ai_roadmap_service.dart';

void main() {
  group('AI roadmap prompt & sanitizer', () {
    test('builds prompt containing goal, size, and valid icon keys', () {
      final prompt = buildRoadmapPrompt(
        goal: 'Learn Rust',
        size: AiRoadmapSize.quick,
        difficulty: 'Beginner',
      );

      expect(prompt, contains('Learn Rust'));
      expect(prompt, contains('exactly 5'));
      expect(prompt, contains('code'));
      expect(prompt, contains('trophy'));
    });

    test('extracts JSON object from markdown fences and surrounding prose', () {
      const wrapped = '''
Sure! Here is your roadmap:
```json
{"name": "Rust", "nodes": [{"id": "root", "title": "Ownership"}], "edges": []}
```
Hope that helps!
''';

      final extracted = extractJsonObject(wrapped);
      expect(extracted, startsWith('{'));
      expect(extracted, endsWith('}'));
      expect(extracted, contains('"Rust"'));
    });

    test('sanitizes invalid icons and strips cyclic edges', () {
      const aiOutput = '''
```json
{
  "name": "AI Test",
  "enforceLocks": true,
  "nodes": [
    {"id": "root", "title": "Step 1", "iconKey": "unknown_icon"},
    {"id": "b", "title": "Step 2", "iconKey": "code"}
  ],
  "edges": [
    {"fromNodeId": "root", "toNodeId": "b"},
    {"fromNodeId": "b", "toNodeId": "root"}
  ]
}
```
''';

      final sanitized = sanitizeAndValidateAiTree(aiOutput);
      expect(sanitized.droppedCyclicEdges, 1);
      expect(sanitized.tree.edges, hasLength(1));
      expect(
        sanitized.tree.nodes.firstWhere((n) => n.id == 'root').iconKey,
        '',
      );
      expect(
        sanitized.tree.nodes.firstWhere((n) => n.id == 'b').iconKey,
        'code',
      );
      expect(
        wouldCreateCycle(sanitized.tree.edges, 'root', 'b'),
        isFalse,
      );
    });

    test('rejects empty or non-JSON responses', () {
      expect(() => extractJsonObject(''), throwsFormatException);
      expect(() => extractJsonObject('no json here'), throwsFormatException);
    });
  });
}
