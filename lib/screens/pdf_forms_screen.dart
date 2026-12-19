import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';

class PdfFormsScreen extends StatefulWidget {
  const PdfFormsScreen({
    super.key,
    required this.strings,
  });

  final AppStrings strings;

  @override
  State<PdfFormsScreen> createState() => _PdfFormsScreenState();
}

class _PdfFormsScreenState extends State<PdfFormsScreen> {
  String? _busyId;

  Future<File> _extractAssetToDevice(PdfAssetItem item) async {
    final byteData = await rootBundle.load(item.assetPath);
    final bytes = byteData.buffer.asUint8List();

    // Save inside app-accessible external directory on Android when available,
    // falling back to application documents directory.
    Directory baseDir;
    try {
      baseDir = (await getExternalStorageDirectory()) ??
          await getApplicationDocumentsDirectory();
    } catch (_) {
      baseDir = await getApplicationDocumentsDirectory();
    }

    final folder = Directory('${baseDir.path}/ManaMedakPDFs');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final outFile = File('${folder.path}/${item.fileName}');
    await outFile.writeAsBytes(bytes, flush: true);
    return outFile;
  }

  Future<void> _downloadPdf(PdfAssetItem item) async {
    setState(() => _busyId = item.id);
    try {
      final file = await _extractAssetToDevice(item);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(widget.strings.pdfDownloadedMsg(file.path)),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.pdfOpenError)),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _shareToWhatsApp(PdfAssetItem item) async {
    setState(() => _busyId = item.id);
    try {
      final file = await _extractAssetToDevice(item);
      final title = widget.strings.isTelugu ? item.titleTe : item.titleEn;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        text: '$title - Mana Medak (VB-G RAM G)',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.pdfOpenError)),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.card8Title),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: kPdfAssetItems.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = kPdfAssetItems[index];
          final busy = _busyId == item.id;
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          color: Colors.red.shade700,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.isTelugu ? item.titleTe : item.titleEn,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.isTelugu ? item.descTe : item.descEn,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Colors.grey.shade700,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                          ),
                          onPressed: busy ? null : () => _downloadPdf(item),
                          icon: const Icon(Icons.download_rounded),
                          label: Text(
                            s.downloadBtn,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF1F8E4E),
                            minimumSize: const Size.fromHeight(44),
                          ),
                          onPressed: busy ? null : () => _shareToWhatsApp(item),
                          icon: const Icon(Icons.share_rounded),
                          label: Text(
                            s.shareWhatsappBtn,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
