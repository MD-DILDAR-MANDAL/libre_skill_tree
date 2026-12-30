import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libre_skill_tree/features/home/widgets/activity_heatmap.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/node_focus_timer.dart';

void main() {
  testWidgets('ActivityHeatmap renders total check-ins and weeks', (tester) async {
    final tree = SkillTreeModel(
      name: 'Demo',
      nodes: [SkillNodeModel(id: 'root', title: 'Root')],
      edges: const [],
      practiceDates: const ['2026-12-30', '2026-12-31'],
      practiceLog: const ['2026-12-30:2', '2026-12-31:3'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ActivityHeatmap(
            tree: tree,
            weeks: 8,
            today: DateTime(2026, 12, 31),
          ),
        ),
      ),
    );

    expect(find.text('Activity (8 weeks)'), findsOneWidget);
    expect(find.text('5 check-ins'), findsOneWidget);
  });

  testWidgets('NodeFocusTimer displays logged minutes and logs preset', (tester) async {
    int? loggedMinutes;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NodeFocusTimer(
            totalMinutesLogged: 40,
            onLogMinutes: (m) => loggedMinutes = m,
          ),
        ),
      ),
    );

    expect(find.text('40m logged'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.text('Log 25m'));
    await tester.pump();
    expect(loggedMinutes, 25);
  });
}
