import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';
import '../services/preferences_service.dart';
import 'webview_screen.dart';

class NmmsAttendanceScreen extends StatefulWidget {
  const NmmsAttendanceScreen({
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
  State<NmmsAttendanceScreen> createState() => _NmmsAttendanceScreenState();
}

class _NmmsAttendanceScreenState extends State<NmmsAttendanceScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _noteController = TextEditingController();
  List<LocalPhotoRecord> _records = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    final loaded = await widget.prefsService.loadAttendanceRecords();
    if (!mounted) return;
    setState(() => _records = loaded);
  }

  Future<void> _captureAndSave(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null) return;

      setState(() => _saving = true);
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/attendance_photos');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final destPath = '${dir.path}/nmms_$timestamp.jpg';
      await File(picked.path).copy(destPath);

      final note = _noteController.text.trim();
      final record = LocalPhotoRecord(
        id: timestamp.toString(),
        name: note.isEmpty ? 'NMMS Attendance' : note,
        dateIso: DateTime.now().toIso8601String(),
        imagePath: destPath,
        mandal: widget.selectedMandal ?? '',
        panchayat: widget.selectedPanchayat ?? '',
      );

      final updated = [record, ..._records];
      await widget.prefsService.saveAttendanceRecords(updated);
      _noteController.clear();
      if (!mounted) return;
      setState(() {
        _records = updated;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.photoSavedMsg)),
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
    await widget.prefsService.saveAttendanceRecords(updated);
    if (!mounted) return;
    setState(() => _records = updated);
  }

  void _openNmmsWebView() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WebViewScreen(
          title: widget.strings.card4Title,
          url: PortalUrls.nmmsUrl,
          strings: widget.strings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.card4Title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _openNmmsWebView,
              icon: const Icon(Icons.open_in_browser_rounded),
              label: Text(
                s.openNmmsPortal,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.add_a_photo_rounded,
                        color: Color(AppColors.accentOrangeValue),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.saveAttendancePhoto,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(AppColors.softOrangeBgValue),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.attendanceLocalNote,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    decoration: InputDecoration(
                      labelText: s.attendanceNoteHint,
                      prefixIcon: const Icon(Icons.notes_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(AppColors.accentOrangeValue),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: _saving ? null : () => _captureAndSave(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: Text(
                            s.captureCamera,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: _saving ? null : () => _captureAndSave(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded),
                          label: Text(
                            s.pickGallery,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${s.savedAttendanceHeading} (${_records.length})',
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
              child: Column(
                children: [
                  Icon(Icons.photo_camera_back_rounded, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    s.noAttendancePhotos,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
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
                      width: 100,
                      height: 100,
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
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatDateDMY(dt),
                              style: const TextStyle(
                                color: Color(AppColors.primaryGreenValue),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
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
                          icon: const Icon(Icons.share_rounded, color: Color(AppColors.primaryGreenValue)),
                          onPressed: () async {
                            if (await file.exists()) {
                              await Share.shareXFiles(
                                [XFile(file.path)],
                                text: '${record.name} - ${formatDateDMY(dt)}',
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
