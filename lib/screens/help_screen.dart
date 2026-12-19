import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({
    super.key,
    required this.strings,
  });

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final steps = [
      (
        image: 'assets/images/help_step1.png',
        title: s.helpStep1Title,
        desc: s.helpStep1Desc,
      ),
      (
        image: 'assets/images/help_step2.png',
        title: s.helpStep2Title,
        desc: s.helpStep2Desc,
      ),
      (
        image: 'assets/images/help_step3.png',
        title: s.helpStep3Title,
        desc: s.helpStep3Desc,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.helpTitle),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: steps.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final step = steps[index];
          return Card(
            elevation: 2,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  step.image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(AppColors.darkGreenValue),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.desc,
                        style: const TextStyle(fontSize: 15, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
