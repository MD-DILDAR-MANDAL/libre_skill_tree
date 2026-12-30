import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_icons.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_json.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_templates.dart';
import 'package:libre_skill_tree/features/skill_tree/models/skill_tree_model.dart';
import 'package:libre_skill_tree/features/skill_tree/services/community_roadmap_service.dart';

Future<void> showCommunityGallerySheet(BuildContext context) async {
  final oledMode = context.read<SkillTreeBloc>().state.oledMode;
  final palette = AppPalette.of(oledMode: oledMode);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: palette.navBar,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _CommunityGallerySheet(palette: palette),
  );
}

class _CommunityGallerySheet extends StatefulWidget {
  const _CommunityGallerySheet({required this.palette});
  final AppPalette palette;

  @override
  State<_CommunityGallerySheet> createState() => _CommunityGallerySheetState();
}

class _CommunityGallerySheetState extends State<_CommunityGallerySheet> {
  final CommunityRoadmapService _service = CommunityRoadmapService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();

  List<CommunityRoadmapEntry> _entries = const [];
  bool _loading = true;
  String? _installingId;
  String? _previewingId;
  String? _error;
  String _selectedCategory = 'All';

  // Loaded full roadmap detail preview state
  CommunityRoadmapEntry? _detailEntry;
  SkillTreeModel? _detailTree;
  String? _detailRawJson;

  AppPalette get palette => widget.palette;

  @override
  void initState() {
    super.initState();
    _loadIndex();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _loadIndex() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final entries = await _service.fetchIndex();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'Could not reach GitHub right now. Check your connection or try one of the offline starter templates below.';
        _loading = false;
      });
    }
  }

  Future<void> _openPreview(CommunityRoadmapEntry entry) async {
    setState(() => _previewingId = entry.id);
    try {
      final rawJson = await _service.fetchRoadmapJson(entry.file);
      final tree = decodeTreeJson(rawJson);
      if (!mounted) return;
      setState(() {
        _previewingId = null;
        _detailEntry = entry;
        _detailTree = tree;
        _detailRawJson = rawJson;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _previewingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load preview: $e')),
      );
    }
  }

  Future<void> _installEntry(CommunityRoadmapEntry entry) async {
    setState(() => _installingId = entry.id);
    try {
      final rawJson = await _service.fetchRoadmapJson(entry.file);
      if (!mounted) return;
      context.read<SkillTreeBloc>().add(ImportTreeJson(rawJson));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _installingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to install "${entry.name}": $e')),
      );
    }
  }

  Future<void> _installFromCustomUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    setState(() => _installingId = '__url__');
    try {
      final rawJson = await _service.fetchRoadmapJson(url);
      if (!mounted) return;
      context.read<SkillTreeBloc>().add(ImportTreeJson(rawJson));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _installingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not import from URL: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_detailEntry != null && _detailTree != null && _detailRawJson != null) {
      return _buildDetailView(_detailEntry!, _detailTree!, _detailRawJson!);
    }

    final categories = <String>{
      'All',
      ..._entries.map((e) => e.category),
    }.toList();

    final query = _searchController.text.trim().toLowerCase();
    final filtered = _entries.where((entry) {
      if (_selectedCategory != 'All' && entry.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return entry.name.toLowerCase().contains(query) ||
          entry.description.toLowerCase().contains(query) ||
          entry.category.toLowerCase().contains(query);
    }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.86,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Community Roadmaps',
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Oxanium',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _entries.isEmpty
                              ? 'Open-source skill trees from GitHub'
                              : '${_entries.length} open-source roadmaps • tap any card to preview',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh from GitHub',
                    onPressed: _loading ? null : _loadIndex,
                    icon: Icon(Icons.refresh, color: palette.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                style: TextStyle(color: palette.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: Icon(
                    Icons.search,
                    color: palette.textSecondary,
                  ),
                  hintText: 'Search roadmaps or categories...',
                  hintStyle: TextStyle(color: palette.textMuted),
                  filled: true,
                  fillColor: palette.surface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: palette.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.accentOrange),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (categories.length > 1) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final selected = cat == _selectedCategory;
                      final catColor = cat == 'All'
                          ? AppColors.accentOrange
                          : AppColors.categoryColor(cat);
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        selectedColor: catColor.withValues(alpha: 0.25),
                        backgroundColor: palette.surface,
                        labelStyle: TextStyle(
                          color: selected ? catColor : palette.textSecondary,
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: selected ? catColor : palette.border,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? _buildOfflineFallback()
                    : filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No matching roadmaps found.',
                          style: TextStyle(color: palette.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          return _RoadmapCard(
                            entry: entry,
                            palette: palette,
                            isInstalling: _installingId == entry.id,
                            isPreviewing: _previewingId == entry.id,
                            disableActions:
                                _installingId != null || _previewingId != null,
                            onPreview: () => _openPreview(entry),
                            onInstall: () => _installEntry(entry),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              Divider(color: palette.border, height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _urlController,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Paste raw GitHub .json URL...',
                        hintStyle: TextStyle(color: palette.textMuted),
                        filled: true,
                        fillColor: palette.surface,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: palette.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.accentOrange,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.surfaceElevated,
                      foregroundColor: palette.textPrimary,
                      side: BorderSide(color: palette.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed:
                        _installingId != null ? null : _installFromCustomUrl,
                    child: _installingId == '__url__'
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Load'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailView(
    CommunityRoadmapEntry entry,
    SkillTreeModel tree,
    String rawJson,
  ) {
    final accent = AppColors.categoryColor(entry.category);
    final icon = AppColors.categoryIcon(entry.category);
    final totalTasks = tree.nodes.fold<int>(
      0,
      (sum, n) => sum + n.checklist.length,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.86,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      _detailEntry = null;
                      _detailTree = null;
                      _detailRawJson = null;
                    }),
                    icon: Icon(Icons.arrow_back, color: palette.textPrimary),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.name,
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Oxanium',
                          ),
                        ),
                        Text(
                          '${entry.category} • by ${entry.author}',
                          style: TextStyle(
                            color: accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.description,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaChip(
                    icon: Icons.account_tree_outlined,
                    label: '${tree.nodes.length} skills',
                    color: accent,
                    bgColor: palette.surface,
                  ),
                  _MetaChip(
                    icon: Icons.link,
                    label: '${tree.edges.length} links',
                    color: palette.textSecondary,
                    bgColor: palette.surface,
                  ),
                  if (totalTasks > 0)
                    _MetaChip(
                      icon: Icons.check_box_outlined,
                      label: '$totalTasks milestones',
                      color: AppColors.veteranAccent,
                      bgColor: palette.surface,
                    ),
                  _MetaChip(
                    icon: tree.enforceLocks ? Icons.lock : Icons.lock_open,
                    label: tree.enforceLocks ? 'Unlock order ON' : 'Open order',
                    color: AppColors.accentAmber,
                    bgColor: palette.surface,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Included Skills',
                style: TextStyle(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: tree.nodes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final node = tree.nodes[index];
                    final nodeIcon =
                        iconDataForKey(node.iconKey) ?? Icons.circle_outlined;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(nodeIcon, color: accent, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        node.title,
                                        style: TextStyle(
                                          color: palette.textPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    if (node.checklist.isNotEmpty)
                                      Text(
                                        '${node.checklist.length} tasks',
                                        style: const TextStyle(
                                          color: AppColors.veteranAccent,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                                if (node.notes.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    node.notes,
                                    style: TextStyle(
                                      color: palette.textSecondary,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    context.read<SkillTreeBloc>().add(ImportTreeJson(rawJson));
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.download_rounded),
                  label: Text(
                    'Install "${entry.name}"',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineFallback() {
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.accentAmber.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.cloud_off, color: AppColors.accentAmber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _error!,
                  style: TextStyle(color: palette.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Offline Starter Templates',
          style: TextStyle(
            color: palette.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        for (final template in skillTreeTemplates)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.title,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        template.subtitle,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    context.read<SkillTreeBloc>().add(
                      CreateNewTree(
                        name: template.title,
                        template: template.build(),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Use'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RoadmapCard extends StatelessWidget {
  const _RoadmapCard({
    required this.entry,
    required this.palette,
    required this.isInstalling,
    required this.isPreviewing,
    required this.disableActions,
    required this.onPreview,
    required this.onInstall,
  });

  final CommunityRoadmapEntry entry;
  final AppPalette palette;
  final bool isInstalling;
  final bool isPreviewing;
  final bool disableActions;
  final VoidCallback onPreview;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.categoryColor(entry.category);
    final icon = AppColors.categoryIcon(entry.category);

    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: disableActions ? null : onPreview,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: Category Icon + Title + Category badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.name,
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Oxanium',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'by ${entry.author}',
                          style: TextStyle(
                            color: palette.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: accent.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      entry.category,
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Full-width description
              Text(
                entry.description,
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),

              // Footer: skill count + Preview + Install
              Row(
                children: [
                  _MetaChip(
                    icon: Icons.account_tree_outlined,
                    label: '${entry.nodeCount} skills',
                    color: palette.textSecondary,
                    bgColor: palette.surfaceElevated,
                  ),
                  const Spacer(),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 34),
                    ),
                    onPressed: disableActions ? null : onPreview,
                    child: isPreviewing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Details'),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentOrange,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: disableActions ? null : onInstall,
                    child: isInstalling
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Install',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
