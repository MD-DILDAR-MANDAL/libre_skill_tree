import 'package:flutter/material.dart';
import 'package:libre_skill_tree/features/skill_tree/repository/skill_tree_repository.dart';
import 'package:libre_skill_tree/features/skill_tree/services/home_widget_service.dart';
import 'package:libre_skill_tree/features/skill_tree/services/reminder_service.dart';
import 'package:libre_skill_tree/my_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = SkillTreeRepository();
  await repository.init();
  await ReminderService.instance.init();
  await HomeWidgetService.instance.init();

  runApp(MyApp(repository: repository));
}
