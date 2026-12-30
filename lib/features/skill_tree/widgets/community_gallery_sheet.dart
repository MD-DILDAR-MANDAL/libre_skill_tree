import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:libre_skill_tree/core/constants/app_colors.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_bloc.dart';
import 'package:libre_skill_tree/features/skill_tree/bloc/skill_tree_event.dart';
import 'package:libre_skill_tree/features/skill_tree/domain/skill_tree_templates.dart';
import 'package:libre_skill_tree/features/skill_tree/services/community_roadmap_service.dart';

Future<void> showCommunityGallerySheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => const _CommunityGallerySheet(),
  );
}

class _CommunityGallerySheet extends StatefulWidget {
  const _CommunityGallerySheet();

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
  String? _error;
  String _selectedCategory = 'All';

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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'Could not load GitHub roadmaps right now (check internet or push the roadmaps/ folder).';
        _loading = false;
      });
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
          14,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.84,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Community Roadmaps',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Oxanium',
                          ),
                        ),
                        Text(
                          'Open-source skill trees from GitHub',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh from GitHub',
                    onPressed: _loading ? null : _loadIndex,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  hintText: 'Search roadmaps...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: AppColors.surfaceCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (categories.length > 1) ...[
                const SizedBox(height: 8),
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
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        selectedColor: AppColors.accentOrange,
                        backgroundColor: AppColors.surfaceCard,
                        labelStyle: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Flexible(
                child: _loading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : _error != null
                    ? SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.accentAmber.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.cloud_off,
                                    color: AppColors.accentAmber,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Offline Built-in Templates',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            for (final template in skillTreeTemplates)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  title: Text(
                                    template.title,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    template.subtitle,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  trailing: ElevatedButton(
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
                                ),
                              ),
                          ],
                        ),
                      )
                    : filtered.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No matching roadmaps found.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          final isInstalling = _installingId == entry.id;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: ListTile(
                              title: Text(
                                entry.name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${entry.description}\n${entry.category} • ${entry.nodeCount} skills • by ${entry.author}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              isThreeLine: true,
                              trailing: isInstalling
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.accentOrange,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: _installingId != null
                                          ? null
                                          : () => _installEntry(entry),
                                      child: const Text('Install'),
                                    ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              const Divider(color: Colors.white12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _urlController,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Or paste raw GitHub .json URL...',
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
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surfaceElevated,
                      foregroundColor: Colors.white,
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
}
