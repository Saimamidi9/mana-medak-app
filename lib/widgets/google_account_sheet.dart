import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';

class GoogleAccountSheet extends StatelessWidget {
  const GoogleAccountSheet({
    super.key,
    required this.authService,
    required this.strings,
  });

  final AuthService authService;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return ListenableBuilder(
      listenable: authService,
      builder: (context, _) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(AppColors.softGreenBgValue),
                      child: Icon(
                        authService.isSignedIn ? Icons.verified_user_rounded : Icons.person_outline_rounded,
                        color: const Color(AppColors.primaryGreenValue),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.googleSignInTitle,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            authService.isSignedIn
                                ? '${s.signedInAs}: ${authService.displayName ?? ''}'
                                : s.notSignedIn,
                            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
                          ),
                          if (authService.isSignedIn && authService.email != null)
                            Text(
                              authService.email!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(AppColors.primaryGreenValue),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(AppColors.softOrangeBgValue),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(AppColors.accentOrangeValue).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: Color(AppColors.accentOrangeValue),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.googleOnlyNote,
                          style: const TextStyle(fontSize: 13, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                if (authService.lastError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    authService.lastError!,
                    style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: authService.isSignedIn
                      ? OutlinedButton.icon(
                          onPressed: authService.isBusy ? null : () => authService.signOut(),
                          icon: const Icon(Icons.logout_rounded),
                          label: Text(
                            s.signOut,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        )
                      : FilledButton.icon(
                          onPressed: authService.isBusy
                              ? null
                              : () async {
                                  final ok = await authService.signInWithGoogle();
                                  if (ok && context.mounted) {
                                    Navigator.of(context).pop();
                                  }
                                },
                          icon: authService.isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.login_rounded),
                          label: Text(
                            s.signInWithGoogle,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
