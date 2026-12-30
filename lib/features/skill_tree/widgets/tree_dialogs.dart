import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_templates.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/ai_generator_sheet.dart';
import 'package:libre_skill_tree/features/skill_tree/widgets/community_gallery_sheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<void> showCreateTreeDialog(BuildContext context) async {
  final nameController = TextEditingController();
  SkillTreeTemplateInfo? selectedTemplate;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: AppColors.surfaceCard,
            title: const Text(
              'Create Skill Tree',
              style: TextStyle(color: AppColors.textPrimary),
            ),
            content: SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Tree Name',
                        labelStyle: TextStyle(color: AppColors.textSecondary),
                        hintText: 'e.g. Backend Engineering',
                        hintStyle: TextStyle(color: Colors.white38),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Start from template',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _TemplateOptionTile(
                      title: 'Generate with AI',
                      subtitle: 'Free Prompt Builder or BYOK (Gemini / OpenAI / Ollama)',
                      selected: false,
                      onTap: () {
                        Navigator.pop(dialogContext);
                        showAiGeneratorSheet(context);
                      },
                    ),
                    const SizedBox(height: 6),
                    _TemplateOptionTile(
                      title: 'Browse Community Gallery',
                      subtitle: 'Download open-source roadmaps from GitHub',
                      selected: false,
                      onTap: () {
                        Navigator.pop(dialogContext);
                        showCommunityGallerySheet(context);
                      },
                    ),
                    const SizedBox(height: 6),
                    _TemplateOptionTile(
                      title: 'Blank Tree',
                      subtitle: 'Start with a single root goal',
                      selected: selectedTemplate == null,
                      onTap: () => setState(() => selectedTemplate = null),
                    ),
                    for (final template in skillTreeTemplates)
                      _TemplateOptionTile(
                        title: template.title,
                        subtitle: template.subtitle,
                        selected: selectedTemplate?.id == template.id,
                        onTap: () {
                          setState(() {
                            selectedTemplate = template;
                            if (nameController.text.trim().isEmpty) {
                              nameController.text = template.title;
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  showImportJsonDialog(context);
                },
                child: const Text('Import JSON'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final rawName = nameController.text.trim();
                  final template = selectedTemplate?.build();
                  final finalName = rawName.isNotEmpty
                      ? rawName
                      : (template?.name ?? 'New Skill Tree');
                  context.read<SkillTreeBloc>().add(
                    CreateNewTree(name: finalName, template: template),
                  );
                  Navigator.pop(dialogContext);
                },
                child: const Text('Create'),
              ),
            ],
          );
        },
      );
    },
  );
  nameController.dispose();
}

class _TemplateOptionTile extends StatelessWidget {
  const _TemplateOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.surfaceElevated : AppColors.backgroundDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? AppColors.accentAmber : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        dense: true,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: selected
            ? const Icon(Icons.check_circle, color: AppColors.accentAmber)
            : null,
        onTap: onTap,
      ),
    );
  }
}

Future<void> showRenameTreeDialog(
  BuildContext context,
  SkillTreeModel tree,
) async {
  final controller = TextEditingController(text: tree.name);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      title: const Text(
        'Rename Skill Tree',
        style: TextStyle(color: AppColors.textPrimary),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: const InputDecoration(
          hintText: 'Enter tree name',
          hintStyle: TextStyle(color: Colors.white38),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentOrange,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) {
              context.read<SkillTreeBloc>().add(RenameTree(tree.id, name));
            }
            Navigator.pop(dialogContext);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
  controller.dispose();
}

Future<void> showImportJsonDialog(BuildContext context) async {
  final controller = TextEditingController();
  String? errorText;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: AppColors.surfaceCard,
            title: const Text(
              'Import Skill Tree JSON',
              style: TextStyle(color: AppColors.textPrimary),
            ),
            content: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    maxLines: 8,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                    decoration: InputDecoration(
                      hintText: 'Paste exported skill tree JSON here...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      errorText: errorText,
                      filled: true,
                      fillColor: AppColors.backgroundDark,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          try {
                            final picked = await FilePicker.pickFiles(
                              dialogTitle: 'Select Skill Tree JSON',
                              type: FileType.custom,
                              allowedExtensions: const ['json'],
                              withData: true,
                            );
                            if (picked == null || picked.files.isEmpty) return;
                            final file = picked.files.single;
                            String content;
                            if (file.bytes != null) {
                              content = utf8.decode(file.bytes!);
                            } else if (file.path != null) {
                              content = await File(file.path!).readAsString();
                            } else {
                              setState(
                                () => errorText = 'Could not read selected file.',
                              );
                              return;
                            }
                            decodeTreeJson(content);
                            if (dialogContext.mounted) {
                              dialogContext.read<SkillTreeBloc>().add(
                                ImportTreeJson(content),
                              );
                              Navigator.pop(dialogContext);
                            }
                          } on FormatException catch (e) {
                            setState(() => errorText = e.message);
                          } catch (e) {
                            setState(
                              () => errorText = 'Could not open file: $e',
                            );
                          }
                        },
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Pick .json file'),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final data = await Clipboard.getData(
                            Clipboard.kTextPlain,
                          );
                          if (data?.text != null) {
                            controller.text = data!.text!;
                            setState(() => errorText = null);
                          }
                        },
                        icon: const Icon(Icons.paste, size: 18),
                        label: const Text('Paste'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  try {
                    decodeTreeJson(controller.text);
                    context.read<SkillTreeBloc>().add(
                      ImportTreeJson(controller.text),
                    );
                    Navigator.pop(dialogContext);
                  } on FormatException catch (e) {
                    setState(() => errorText = e.message);
                  }
                },
                child: const Text('Import'),
              ),
            ],
          );
        },
      );
    },
  );
  controller.dispose();
}

Future<void> showExportTreeDialog(
  BuildContext context,
  SkillTreeModel tree,
) async {
  final jsonStr = encodeTreePretty(tree);
  final safeName = tree.name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final fileName = '${safeName.isEmpty ? 'skill_tree' : safeName}.json';

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Export "${tree.name}"',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.copy, color: AppColors.accentAmber),
                title: const Text(
                  'Copy JSON to Clipboard',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: jsonStr));
                  if (sheetContext.mounted) {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tree JSON copied to clipboard'),
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: AppColors.rookieAccent),
                title: const Text(
                  'Share JSON File',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  fileName,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  try {
                    final dir = await getTemporaryDirectory();
                    final file = File('${dir.path}/$fileName');
                    await file.writeAsString(jsonStr);
                    await SharePlus.instance.share(
                      ShareParams(
                        files: [XFile(file.path)],
                        text: 'Skill tree roadmap: ${tree.name}',
                      ),
                    );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share JSON: $e')),
                      );
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.file_upload, color: AppColors.veteranRing),
                title: const Text(
                  'Import Another Tree (JSON)',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showImportJsonDialog(context);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool> showDeleteConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
      content: Text(
        message,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
