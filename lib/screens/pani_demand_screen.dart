import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';
import 'pdf_forms_screen.dart';
import 'webview_screen.dart';

class PaniDemandScreen extends StatelessWidget {
  const PaniDemandScreen({
    super.key,
    required this.strings,
  });

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final steps = [
      (icon: Icons.badge_rounded, title: s.demandStep1Title, desc: s.demandStep1Desc),
      (icon: Icons.how_to_reg_rounded, title: s.demandStep2Title, desc: s.demandStep2Desc),
      (icon: Icons.receipt_long_rounded, title: s.demandStep3Title, desc: s.demandStep3Desc),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.card5Title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => WebViewScreen(
                      title: s.card5Title,
                      url: PortalUrls.paniDemandUrl,
                      strings: s,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.open_in_browser_rounded),
              label: Text(
                s.openDemandPortal,
                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            s.demandStepsHeading,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(AppColors.darkGreenValue),
            ),
          ),
          const SizedBox(height: 12),
          ...steps.map((step) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(AppColors.softOrangeBgValue),
                      child: Icon(
                        step.icon,
                        color: const Color(AppColors.accentOrangeValue),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.title,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            step.desc,
                            style: const TextStyle(fontSize: 14.5, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PdfFormsScreen(strings: s),
                ),
              );
            },
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: Text(
              s.openFormsCta,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
