import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';
import '../widgets/google_account_sheet.dart';

class AboutPrivacyScreen extends StatelessWidget {
  const AboutPrivacyScreen({
    super.key,
    required this.strings,
    required this.authService,
    required this.prefsService,
    required this.onLocalDataCleared,
  });

  final AppStrings strings;
  final AuthService authService;
  final PreferencesService prefsService;
  final Future<void> Function() onLocalDataCleared;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.aboutTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 88,
                height: 88,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.appTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(AppColors.darkGreenValue),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'v1.0.0 • ${s.noAdsBadge}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(AppColors.softOrangeBgValue),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(AppColors.accentOrangeValue),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.privacy_tip_rounded,
                      color: Color(AppColors.accentOrangeValue),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.aboutTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (s.isTelugu) ...[
                  Text(
                    s.privacyPolicyTelugu,
                    style: const TextStyle(fontSize: 15, height: 1.55, fontWeight: FontWeight.w600),
                  ),
                  const Divider(height: 22),
                ],
                const Text(
                  AppStrings.exactPrivacyPolicyEnglish,
                  style: TextStyle(fontSize: 14.5, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.source_rounded,
                        color: Color(AppColors.primaryGreenValue),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.dataSourceHeading,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.dataSourceBody,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: authService,
            builder: (context, _) {
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const CircleAvatar(
                    backgroundColor: Color(AppColors.softGreenBgValue),
                    child: Icon(
                      Icons.account_circle_rounded,
                      color: Color(AppColors.primaryGreenValue),
                    ),
                  ),
                  title: Text(
                    s.googleSignInTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    authService.isSignedIn
                        ? '${authService.displayName ?? ''} (${authService.email ?? ''})'
                        : s.notSignedIn,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                      ),
                      builder: (_) => GoogleAccountSheet(
                        authService: authService,
                        strings: s,
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade300),
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () async {
              await prefsService.clearAllLocalData();
              await authService.signOut();
              await onLocalDataCleared();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.clearLocalDataDone)),
                );
              }
            },
            icon: const Icon(Icons.delete_sweep_rounded),
            label: Text(
              s.clearLocalData,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
