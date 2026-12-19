import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';

class PanchayatPickerSheet extends StatefulWidget {
  const PanchayatPickerSheet({
    super.key,
    required this.mandal,
    required this.panchayats,
    required this.selectedName,
    required this.strings,
  });

  final String mandal;
  final List<Map<String, dynamic>> panchayats;
  final String? selectedName;
  final AppStrings strings;

  @override
  State<PanchayatPickerSheet> createState() => _PanchayatPickerSheetState();
}

class _PanchayatPickerSheetState extends State<PanchayatPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.panchayats;
    return widget.panchayats
        .where((gp) => (gp['name'] as String).toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final items = _filtered;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.78,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                child: Row(
                  children: [
                    Icon(Icons.location_city_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.gpLabel,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${widget.mandal} • ${widget.panchayats.length} GPs',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: s.searchGpHint,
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
                    fillColor: const Color(AppColors.softGreenBgValue),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.noMatchingGp,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                s.customGpFallback,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                              ),
                              if (_query.trim().isNotEmpty) ...[
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: () =>
                                      Navigator.of(context).pop(_query.trim().toUpperCase()),
                                  icon: const Icon(Icons.check_rounded),
                                  label: Text('${s.useTypedName}: "${_query.trim()}"'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final gp = items[index];
                          final name = gp['name'] as String;
                          final totalJC = gp['totalJC'] as int;
                          final reported = gp['reported'] as int;
                          final persondays = gp['persondays'] as int;
                          final isSelected = widget.selectedName != null &&
                              widget.selectedName!.toLowerCase() == name.toLowerCase();

                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            selected: isSelected,
                            selectedTileColor: const Color(AppColors.softGreenBgValue),
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? const Color(AppColors.primaryGreenValue)
                                  : const Color(AppColors.softOrangeBgValue),
                              child: Icon(
                                isSelected ? Icons.check_rounded : Icons.holiday_village_rounded,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(AppColors.accentOrangeValue),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Text(
                              'JC: ${formatIndianNumber(totalJC)} • '
                              'Rep: ${formatIndianNumber(reported)} • '
                              'PD: ${formatIndianNumber(persondays)}',
                              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).pop(name),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
