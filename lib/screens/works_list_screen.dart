import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';

class WorksListScreen extends StatefulWidget {
  const WorksListScreen({
    super.key,
    required this.strings,
  });

  final AppStrings strings;

  @override
  State<WorksListScreen> createState() => _WorksListScreenState();
}

class _WorksListScreenState extends State<WorksListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _allWorks = const [];
  String _selectedCategory = 'All';
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWorks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWorks() async {
    try {
      final raw = await rootBundle.loadString('assets/data/works_375.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = (decoded['works'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      if (!mounted) return;
      setState(() {
        _allWorks = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Water':
        return Icons.water_drop_rounded;
      case 'Road':
        return Icons.add_road_rounded;
      case 'Pond':
        return Icons.pool_rounded;
      case 'Plantation':
        return Icons.park_rounded;
      default:
        return Icons.engineering_rounded;
    }
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Water':
        return const Color(0xFF0277BD);
      case 'Road':
        return const Color(0xFF5D4037);
      case 'Pond':
        return const Color(0xFF00838F);
      case 'Plantation':
        return const Color(AppColors.primaryGreenValue);
      default:
        return const Color(AppColors.accentOrangeValue);
    }
  }

  int _countFor(String category) {
    if (category == 'All') return _allWorks.length;
    return _allWorks.where((w) => w['category'] == category).length;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final categories = ['All', 'Water', 'Road', 'Pond', 'Plantation'];
    final q = _query.trim().toLowerCase();

    final filtered = _allWorks.where((w) {
      if (_selectedCategory != 'All' && w['category'] != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      final en = (w['nameEn'] as String).toLowerCase();
      final te = (w['nameTe'] as String).toLowerCase();
      final code = (w['code'] as String).toLowerCase();
      return en.contains(q) || te.contains(q) || code.contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.card7Title} (${_allWorks.length})'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: s.worksSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear_rounded),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final selected = _selectedCategory == cat;
                      final label = cat == 'All' ? s.allCategories : s.categoryLabel(cat);
                      return ChoiceChip(
                        selected: selected,
                        label: Text('$label (${_countFor(cat)})'),
                        selectedColor: const Color(AppColors.primaryGreenValue),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final cat = item['category'] as String;
                      final color = _categoryColor(cat);
                      final primary = s.isTelugu
                          ? item['nameTe'] as String
                          : item['nameEn'] as String;
                      final secondary = s.isTelugu
                          ? item['nameEn'] as String
                          : item['nameTe'] as String;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.14),
                            child: Icon(_categoryIcon(cat), color: color),
                          ),
                          title: Text(
                            primary,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            '$secondary\n${item['code']} • ${s.categoryLabel(cat)}',
                            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
