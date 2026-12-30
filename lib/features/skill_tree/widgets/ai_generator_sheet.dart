import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_icons.dart';
import 'package:libre_skill_tree/features/skill_tree/services/ai_roadmap_service.dart';

Future<void> showAiGeneratorSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => const _AiGeneratorSheet(),
  );
}

class _AiGeneratorSheet extends StatefulWidget {
  const _AiGeneratorSheet();

  @override
  State<_AiGeneratorSheet> createState() => _AiGeneratorSheetState();
}

class _AiGeneratorSheetState extends State<_AiGeneratorSheet> {
  final TextEditingController _goalController = TextEditingController();
  final TextEditingController _pasteController = TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _baseUrlController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  bool _useByok = false;
  AiProvider _provider = AiProvider.gemini;
  AiRoadmapSize _size = AiRoadmapSize.standard;
  String _difficulty = 'Beginner';
  bool _loading = false;
  bool _obscureKey = true;
  String? _error;
  SanitizedAiRoadmap? _preview;

  @override
  void initState() {
    super.initState();
    _loadSavedConfig();
  }

  @override
  void dispose() {
    _goalController.dispose();
    _pasteController.dispose();
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedConfig() async {
    final config = await AiRoadmapService.instance.loadConfig();
    if (!mounted) return;
    setState(() {
      _provider = config.provider;
      _apiKeyController.text = config.apiKey;
      _baseUrlController.text = config.baseUrl;
      _modelController.text = config.model;
    });
  }

  AiRoadmapConfig get _currentConfig => AiRoadmapConfig(
    provider: _provider,
    apiKey: _apiKeyController.text.trim(),
    baseUrl: _baseUrlController.text.trim(),
    model: _modelController.text.trim(),
  );

  Future<void> _copyPrompt() async {
    final goal = _goalController.text.trim();
    if (goal.isEmpty) {
      setState(() => _error = 'Enter a learning goal first.');
      return;
    }
    final prompt = buildRoadmapPrompt(
      goal: goal,
      size: _size,
      difficulty: _difficulty,
    );
    await Clipboard.setData(ClipboardData(text: prompt));
    if (!mounted) return;
    setState(() => _error = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Prompt copied! Paste it into any AI, then paste JSON below.'),
      ),
    );
  }

  void _previewPastedJson() {
    try {
      final result = sanitizeAndValidateAiTree(_pasteController.text);
      setState(() {
        _preview = result;
        _error = null;
      });
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Invalid roadmap JSON: $e');
    }
  }

  Future<void> _generateWithByok() async {
    final config = _currentConfig;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AiRoadmapService.instance.saveConfig(config);
      final result = await AiRoadmapService.instance.generateRoadmap(
        goal: _goalController.text,
        size: _size,
        difficulty: _difficulty,
        config: config,
      );
      if (!mounted) return;
      setState(() {
        _preview = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('FormatException: ', '');
        _loading = false;
      });
    }
  }

  void _importPreview() {
    final preview = _preview;
    if (preview == null) return;
    context.read<SkillTreeBloc>().add(ImportTreeJson(preview.normalizedJson));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          child: SingleChildScrollView(
            child: _preview != null ? _buildPreview() : _buildForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final preview = _preview!;
    final tree = preview.tree;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.accentAmber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tree.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Oxanium',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${tree.nodes.length} skills • ${tree.edges.length} prerequisite links',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        if (preview.droppedCyclicEdges > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.accentAmber),
            ),
            child: Text(
              'Cleaned up ${preview.droppedCyclicEdges} cyclic edge(s) so the roadmap is a valid DAG.',
              style: const TextStyle(color: AppColors.accentAmber, fontSize: 12),
            ),
          ),
        ],
        const SizedBox(height: 12),
        for (final node in tree.nodes)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              dense: true,
              leading: Icon(
                iconDataForKey(node.iconKey) ?? Icons.circle_outlined,
                color: AppColors.rookieAccent,
                size: 20,
              ),
              title: Text(
                node.title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                node.checklist.isNotEmpty
                    ? '${node.checklist.length} tasks • ${node.notes}'
                    : node.notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: Colors.white24),
                ),
                onPressed: () => setState(() => _preview = null),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: _importPreview,
                icon: const Icon(Icons.check),
                label: const Text('Import Tree'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.accentAmber),
            SizedBox(width: 8),
            Text(
              'Generate with AI',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Oxanium',
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Use the free Prompt Builder or connect your own API key / local Ollama.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 12),

        // Mode selector
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Prompt Builder (Free)')),
                selected: !_useByok,
                selectedColor: AppColors.accentOrange,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() {
                  _useByok = false;
                  _error = null;
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Direct API (BYOK)')),
                selected: _useByok,
                selectedColor: AppColors.accentOrange,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() {
                  _useByok = true;
                  _error = null;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Goal input
        TextField(
          controller: _goalController,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: 'What do you want to learn or achieve?',
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            hintText: 'e.g. Learn Rust in 3 months',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: AppColors.surfaceCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Size & difficulty chips
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final size in AiRoadmapSize.values)
              ChoiceChip(
                label: Text(size.label),
                selected: _size == size,
                selectedColor: AppColors.surfaceElevated,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _size = size),
              ),
            for (final level in const ['Beginner', 'Intermediate', 'Full Path'])
              ChoiceChip(
                label: Text(level),
                selected: _difficulty == level,
                selectedColor: AppColors.surfaceElevated,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _difficulty = level),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (!_useByok) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceElevated,
                foregroundColor: Colors.white,
              ),
              onPressed: _copyPrompt,
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('1. Copy Tuned AI Prompt'),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _pasteController,
            maxLines: 6,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontFamily: 'monospace',
            ),
            decoration: InputDecoration(
              hintText: '2. Paste the JSON returned by Gemini / ChatGPT / Claude...',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AppColors.surfaceCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              TextButton.icon(
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text != null) {
                    _pasteController.text = data!.text!;
                    setState(() => _error = null);
                  }
                },
                icon: const Icon(Icons.paste, size: 18),
                label: const Text('Paste'),
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: _previewPastedJson,
                icon: const Icon(Icons.visibility, size: 18),
                label: const Text('Preview & Validate'),
              ),
            ],
          ),
        ] else ...[
          Wrap(
            spacing: 6,
            children: [
              ChoiceChip(
                label: const Text('Gemini'),
                selected: _provider == AiProvider.gemini,
                selectedColor: AppColors.surfaceElevated,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(color: AppColors.textPrimary),
                onSelected: (_) => setState(() => _provider = AiProvider.gemini),
              ),
              ChoiceChip(
                label: const Text('OpenAI / OpenRouter'),
                selected: _provider == AiProvider.openAiCompatible,
                selectedColor: AppColors.surfaceElevated,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(color: AppColors.textPrimary),
                onSelected: (_) =>
                    setState(() => _provider = AiProvider.openAiCompatible),
              ),
              ChoiceChip(
                label: const Text('Ollama (Local)'),
                selected: _provider == AiProvider.ollama,
                selectedColor: AppColors.surfaceElevated,
                backgroundColor: AppColors.surfaceCard,
                labelStyle: const TextStyle(color: AppColors.textPrimary),
                onSelected: (_) => setState(() => _provider = AiProvider.ollama),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_provider != AiProvider.ollama)
            TextField(
              controller: _apiKeyController,
              obscureText: _obscureKey,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                labelText: 'API Key (stored encrypted on device)',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surfaceCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        _obscureKey ? Icons.visibility : Icons.visibility_off,
                        size: 18,
                      ),
                      onPressed: () =>
                          setState(() => _obscureKey = !_obscureKey),
                    ),
                    if (_apiKeyController.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear saved key',
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () async {
                          await AiRoadmapService.instance.clearApiKey();
                          if (!mounted) return;
                          _apiKeyController.clear();
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _modelController,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Model',
                    hintText: _currentConfig.effectiveModel,
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _baseUrlController,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
            decoration: InputDecoration(
              isDense: true,
              labelText: 'Base URL (optional override)',
              hintText: _currentConfig.effectiveBaseUrl,
              labelStyle: const TextStyle(color: AppColors.textSecondary),
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AppColors.surfaceCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: _loading ? null : _generateWithByok,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(_loading ? 'Generating...' : 'Generate Roadmap'),
            ),
          ),
        ],

        if (_error != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.redAccent),
            ),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }
}
