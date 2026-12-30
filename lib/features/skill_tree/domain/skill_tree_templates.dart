import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_graph.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';

class SkillTreeTemplateInfo {
  const SkillTreeTemplateInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.build,
  });

  final String id;
  final String title;
  final String subtitle;
  final SkillTreeModel Function() build;
}

const List<SkillTreeTemplateInfo> skillTreeTemplates = [
  SkillTreeTemplateInfo(
    id: 'flutter',
    title: 'Flutter Developer',
    subtitle: 'Dart → UI → State Mgmt & Testing → Ship App (DAG)',
    build: _buildFlutterTemplate,
  ),
  SkillTreeTemplateInfo(
    id: 'fitness',
    title: 'Fitness Roadmap',
    subtitle: 'Mobility, strength, cardio & balanced athlete',
    build: _buildFitnessTemplate,
  ),
  SkillTreeTemplateInfo(
    id: 'guitar',
    title: 'Guitar Foundations',
    subtitle: 'Chords, rhythm, barre chords & songs',
    build: _buildGuitarTemplate,
  ),
  SkillTreeTemplateInfo(
    id: 'english',
    title: 'English Fluency',
    subtitle: 'Vocab, grammar, listening, speaking & writing',
    build: _buildEnglishTemplate,
  ),
];

SkillTreeModel _finalizeTemplate(SkillTreeModel tree) {
  recomputeLocks(tree);
  layoutSkillTree(tree.nodes, tree.edges);
  tree.updatedAtIso = DateTime.now().toIso8601String();
  return tree;
}

SkillTreeModel _buildFlutterTemplate() {
  return _finalizeTemplate(
    SkillTreeModel(
      name: 'Flutter Developer',
      enforceLocks: true,
      nodes: [
        SkillNodeModel(
          id: 'root',
          title: 'Dart Basics',
          level: 1,
          locked: false,
          notes: 'Master null safety, async/await, and collections.',
          links: ['https://dart.dev/language'],
          checklist: [
            SkillChecklistItem(id: 'f1', text: 'Null safety & types', done: true),
            SkillChecklistItem(id: 'f2', text: 'Futures & Streams', done: false),
            SkillChecklistItem(id: 'f3', text: 'Classes & mixins', done: false),
          ],
        ),
        SkillNodeModel(
          id: 'ui',
          title: 'Flutter UI',
          level: 0,
          notes: 'Build responsive layouts using Row, Column, Stack, and themes.',
          links: ['https://docs.flutter.dev/ui'],
          checklist: [
            SkillChecklistItem(id: 'f4', text: 'Build 3 custom screens'),
            SkillChecklistItem(id: 'f5', text: 'Responsive LayoutBuilder'),
          ],
        ),
        SkillNodeModel(
          id: 'state',
          title: 'State Mgmt',
          level: 0,
          notes: 'Practice BLoC/Cubit or Riverpod for scalable app state.',
          links: ['https://bloclibrary.dev'],
          checklist: [
            SkillChecklistItem(id: 'f6', text: 'Separate events & states'),
            SkillChecklistItem(id: 'f7', text: 'Persist data locally'),
          ],
        ),
        SkillNodeModel(
          id: 'testing',
          title: 'Testing & CI',
          level: 0,
          notes: 'Write unit & widget tests and run them in GitHub Actions.',
          checklist: [
            SkillChecklistItem(id: 'f8', text: 'Unit tests for logic'),
            SkillChecklistItem(id: 'f9', text: 'CI workflow passing'),
          ],
        ),
        SkillNodeModel(
          id: 'ship',
          title: 'Ship App',
          level: 0,
          minParentLevel: 2,
          notes: 'DAG milestone requiring both State Mgmt and Testing at Veteran+.',
          checklist: [
            SkillChecklistItem(id: 'f10', text: 'Release build signed'),
            SkillChecklistItem(id: 'f11', text: 'Publish to store / GitHub'),
          ],
        ),
      ],
      edges: [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'ui'),
        SkillEdgeModel(fromNodeId: 'ui', toNodeId: 'state'),
        SkillEdgeModel(fromNodeId: 'ui', toNodeId: 'testing'),
        SkillEdgeModel(fromNodeId: 'state', toNodeId: 'ship'),
        SkillEdgeModel(fromNodeId: 'testing', toNodeId: 'ship'),
      ],
    ),
  );
}

SkillTreeModel _buildFitnessTemplate() {
  return _finalizeTemplate(
    SkillTreeModel(
      name: 'Fitness Roadmap',
      enforceLocks: true,
      nodes: [
        SkillNodeModel(
          id: 'root',
          title: 'Consistency',
          level: 1,
          locked: false,
          notes: 'Build the habit of showing up 3–4 times per week.',
          checklist: [
            SkillChecklistItem(id: 'g1', text: 'Track 4 workouts', done: true),
            SkillChecklistItem(id: 'g2', text: 'Sleep 7+ hours'),
          ],
        ),
        SkillNodeModel(
          id: 'strength',
          title: 'Strength',
          notes: 'Progressive overload on compound movements.',
          checklist: [
            SkillChecklistItem(id: 'g3', text: '20 clean push-ups'),
            SkillChecklistItem(id: 'g4', text: '50 bodyweight squats'),
          ],
        ),
        SkillNodeModel(
          id: 'cardio',
          title: 'Cardio',
          notes: 'Zone 2 endurance and occasional intervals.',
          checklist: [
            SkillChecklistItem(id: 'g5', text: 'Run 3 km non-stop'),
            SkillChecklistItem(id: 'g6', text: 'Run 5 km under 30 min'),
          ],
        ),
        SkillNodeModel(
          id: 'mobility',
          title: 'Mobility',
          notes: 'Keep shoulders, hips, and ankles healthy.',
          checklist: [
            SkillChecklistItem(id: 'g7', text: '10 min daily stretch'),
          ],
        ),
        SkillNodeModel(
          id: 'athlete',
          title: 'Hybrid Athlete',
          minParentLevel: 2,
          notes: 'Combine strength and cardio capacity.',
        ),
      ],
      edges: [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'strength'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'cardio'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'mobility'),
        SkillEdgeModel(fromNodeId: 'strength', toNodeId: 'athlete'),
        SkillEdgeModel(fromNodeId: 'cardio', toNodeId: 'athlete'),
      ],
    ),
  );
}

SkillTreeModel _buildGuitarTemplate() {
  return _finalizeTemplate(
    SkillTreeModel(
      name: 'Guitar Foundations',
      enforceLocks: true,
      nodes: [
        SkillNodeModel(
          id: 'root',
          title: 'Open Chords',
          level: 0,
          locked: false,
          notes: 'Clean ringing Em, Am, C, G, D transitions.',
          checklist: [
            SkillChecklistItem(id: 'm1', text: '60 chord changes / min'),
            SkillChecklistItem(id: 'm2', text: 'Tune guitar by ear'),
          ],
        ),
        SkillNodeModel(
          id: 'rhythm',
          title: 'Rhythm',
          notes: 'Practice with a metronome every session.',
          checklist: [
            SkillChecklistItem(id: 'm3', text: 'Play steady 8th notes'),
          ],
        ),
        SkillNodeModel(
          id: 'barre',
          title: 'Barre Chords',
          notes: 'Build F and Bm shapes without buzzing.',
        ),
        SkillNodeModel(
          id: 'songs',
          title: 'Play Full Songs',
          minParentLevel: 2,
          notes: 'Perform 3 full songs from start to finish.',
        ),
      ],
      edges: [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'rhythm'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'barre'),
        SkillEdgeModel(fromNodeId: 'rhythm', toNodeId: 'songs'),
        SkillEdgeModel(fromNodeId: 'barre', toNodeId: 'songs'),
      ],
    ),
  );
}

SkillTreeModel _buildEnglishTemplate() {
  return _finalizeTemplate(
    SkillTreeModel(
      name: 'English Fluency',
      enforceLocks: false,
      nodes: [
        SkillNodeModel(
          id: 'root',
          title: 'Core Vocab',
          level: 0,
          locked: false,
          notes: 'Learn high-frequency words and phrases in context.',
        ),
        SkillNodeModel(
          id: 'listening',
          title: 'Listening',
          notes: 'Podcasts and videos without native subtitles.',
        ),
        SkillNodeModel(
          id: 'speaking',
          title: 'Speaking',
          notes: 'Shadowing practice and daily 5-minute monologues.',
        ),
        SkillNodeModel(
          id: 'writing',
          title: 'Writing',
          notes: 'Write short summaries and clear emails.',
        ),
        SkillNodeModel(
          id: 'fluency',
          title: 'Confident Talk',
          minParentLevel: 2,
          notes: 'Hold natural 15-minute conversations comfortably.',
        ),
      ],
      edges: [
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'listening'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'speaking'),
        SkillEdgeModel(fromNodeId: 'root', toNodeId: 'writing'),
        SkillEdgeModel(fromNodeId: 'listening', toNodeId: 'fluency'),
        SkillEdgeModel(fromNodeId: 'speaking', toNodeId: 'fluency'),
      ],
    ),
  );
}
