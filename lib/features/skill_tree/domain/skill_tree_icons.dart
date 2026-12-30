import 'package:flutter/material.dart';

class SkillNodeIconOption {
  const SkillNodeIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

const List<SkillNodeIconOption> skillNodeIcons = [
  SkillNodeIconOption(key: '', label: 'None', icon: Icons.circle_outlined),
  SkillNodeIconOption(key: 'code', label: 'Code', icon: Icons.code),
  SkillNodeIconOption(key: 'fitness', label: 'Fitness', icon: Icons.fitness_center),
  SkillNodeIconOption(key: 'music', label: 'Music', icon: Icons.music_note),
  SkillNodeIconOption(key: 'book', label: 'Study', icon: Icons.menu_book),
  SkillNodeIconOption(key: 'rocket', label: 'Launch', icon: Icons.rocket_launch),
  SkillNodeIconOption(key: 'brush', label: 'Design', icon: Icons.brush),
  SkillNodeIconOption(key: 'brain', label: 'Mind', icon: Icons.psychology),
  SkillNodeIconOption(key: 'trophy', label: 'Goal', icon: Icons.emoji_events),
  SkillNodeIconOption(key: 'bolt', label: 'Energy', icon: Icons.bolt),
  SkillNodeIconOption(key: 'chat', label: 'Speech', icon: Icons.forum),
];

IconData? iconDataForKey(String key) {
  if (key.isEmpty) return null;
  for (final option in skillNodeIcons) {
    if (option.key == key) return option.icon;
  }
  return null;
}
