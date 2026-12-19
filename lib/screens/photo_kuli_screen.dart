import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';
import '../services/preferences_service.dart';

class PhotoKuliScreen extends StatefulWidget {
  const PhotoKuliScreen({
    super.key,
    required this.strings,
    required this.prefsService,
    required this.selectedMandal,
    required this.selectedPanchayat,
  });

  final AppStrings strings;
  final PreferencesService prefsService;
  final String? selectedMandal;
  final String? selectedPanchayat;

  @override
  State<PhotoKuliScreen> createState() => _PhotoKuliScreenState();
}

class _PhotoKuliScreenState extends State<PhotoKuliScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  File? _pendingImage;
  bool _saving = false;
  List<LocalPhotoRecord> _records = const [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final loaded = await widget.prefsService.loadKuliRecords();
    if (!mounted) return;
    setState(() => _records = loaded);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null || !mounted) return;
      setState(() => _pendingImage = File(picked.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: $e')),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveRecord() async {
    final s = widget.strings;
    if (_pendingImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.capturePhotoFirstError)),
      );
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterNameError)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/photo_kuli');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final destPath = '${dir.path}/kuli_$timestamp.jpg';
      await _pendingImage!.copy(destPath);

      final record = LocalPhotoRecord(
        id: timestamp.toString(),
        name: name,
        dateIso: _selectedDate.toIso8601String(),
        imagePath: destPath,
        mandal: widget.selectedMandal ?? '',
        panchayat: widget.selectedPanchayat ?? '',
      );

      final updated = [record, ..._records];
      await widget.prefsService.saveKuliRecords(updated);
      _nameController.clear();
      if (!mounted) return;
      setState(() {
        _records = updated;
        _pendingImage = null;
        _selectedDate = DateTime.now();
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.photoSavedMsg)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteRecord(LocalPhotoRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(widget.strings.deleteTitle),
        content: Text(widget.strings.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(widget.strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(widget.strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final f = File(record.imagePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}

    final updated = _records.where((r) => r.id != record.id).toList();
    await widget.prefsService.saveKuliRecords(updated);
    if (!mounted) return;
    setState(() => _records = updated);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.card6Title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(AppColors.softGreenBgValue),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(AppColors.primaryGreenValue).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, color: Color(AppColors.primaryGreenValue)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.kuliLocalWarning,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_pendingImage != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            _pendingImage!,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filled(
                            style: IconButton.styleFrom(backgroundColor: Colors.black54),
                            onPressed: () => setState(() => _pendingImage = null),
                            icon: const Icon(Icons.close_rounded, color: Colors.white),
                          ),
                        ),
                      ],
                    )
                  else
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: const Color(AppColors.softOrangeBgValue),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(AppColors.accentOrangeValue).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.camera_alt_rounded,
                            size: 46,
                            color: Color(AppColors.accentOrangeValue),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s.addPhotoKuli,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(AppColors.accentOrangeValue),
                            minimumSize: const Size.fromHeight(46),
                          ),
                          onPressed: () => _pickPhoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: Text(s.captureCamera),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                          ),
                          onPressed: () => _pickPhoto(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded),
                          label: Text(s.pickGallery),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: s.workerNameLabel,
                      hintText: s.workerNameHint,
                      prefixIcon: const Icon(Icons.person_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: s.dateLabel,
                        prefixIcon: const Icon(Icons.calendar_today_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatDateDMY(_selectedDate),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          const Icon(Icons.edit_calendar_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _saveRecord,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save_rounded),
                      label: Text(
                        s.saveLocallyBtn,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${s.savedKuliRecords} (${_records.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (_records.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                s.noKuliRecords,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14.5),
              ),
            )
          else
            ..._records.map((record) {
              final dt = DateTime.tryParse(record.dateIso) ?? DateTime.now();
              final file = File(record.imagePath);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 104,
                      child: file.existsSync()
                          ? Image.file(file, fit: BoxFit.cover)
                          : Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.broken_image_rounded),
                            ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatDateDMY(dt),
                              style: const TextStyle(
                                color: Color(AppColors.primaryGreenValue),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (record.panchayat.isNotEmpty)
                              Text(
                                '${record.mandal} • ${record.panchayat}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: s.share,
                          icon: const Icon(
                            Icons.share_rounded,
                            color: Color(AppColors.primaryGreenValue),
                          ),
                          onPressed: () async {
                            if (await file.exists()) {
                              await Share.shareXFiles(
                                [XFile(file.path)],
                                text: '${record.name} | ${formatDateDMY(dt)}',
                              );
                            }
                          },
                        ),
                        IconButton(
                          tooltip: s.delete,
                          icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600),
                          onPressed: () => _deleteRecord(record),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
