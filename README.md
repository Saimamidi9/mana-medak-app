# Mana Medak - Gramina Upadhi (మన మెదక్ - గ్రామీణ ఉపాధి)

Private, ad-free Flutter helper app for **Medak District, Telangana** displaying exact public **VB-G RAM G (FY 2026-27)** data extracted from `GP_wise_Persondays_generated_in_VB-G_RAM_G_FY_2026-27.pdf`.

> **Disclaimer:** This is NOT an official Government App. This is a private app made by a Gram Panchayat Secretary. It only shows public data already published by Govt of India on `vbgramg.dord.gov.in`. It does not create or change any government records. We do not collect Aadhaar, Bank details, OTP. All saved data stays on your phone.

## Verified Exact Data Summary (FY 2026-27)
- **District:** Medak, Telangana
- **Mandals:** 21
- **Gram Panchayats:** 492
- **Total Job Cards:** 1,66,856
- **Total Reported JCs:** 61,634
- **Total Persondays:** 15,77,398 (15.77 Lakh)

*(Note: PDF mandal labels `SHANKARAMPET(R)` and `SHANKARAMPET(A)` are keyed as `SHANKARAMPET-R` and `SHANKARAMPET-A`.)*

## Folder Structure
- `lib/main.dart` — App entry, Green `#0B7A43` & Orange `#FF7A00` Material 3 theme, default Telugu language & toggle
- `lib/data/medak_data.dart` — All 492 Gram Panchayats across 21 Mandals
- `lib/data/app_constants.dart` — Portal URLs, PDF asset list, Indian number formatting
- `lib/l10n/app_strings.dart` — Complete Telugu & English strings + exact Privacy Policy text
- `lib/services/preferences_service.dart` — `shared_preferences` storage for language, GP selection, local photos & profile
- `lib/services/auth_service.dart` — Google Sign-In only (no password)
- `lib/screens/` — Home, WebView, NMMS Attendance, Pani Demand, Photo tho Kuli, 375 Works, PDF Forms, Help, About/Privacy
- `lib/widgets/` — Searchable Gram Panchayat picker sheet & Google Sign-In sheet
- `assets/data/works_375.json` — 375 rural works grouped by Water, Road, Pond, Plantation (Telugu & English)
- `assets/pdfs/` — 4 downloadable & WhatsApp-shareable PDFs
- `assets/images/` — App logo & 3 illustrated Help step graphics
- `test/medak_data_test.dart` — Unit test verifying exact PDF totals

## Build Release APK Steps

1. **Generate the Android platform wrapper** (run once inside `Mana-Medak-App`):
   ```bash
   flutter create --org in.manamedak --platforms=android .
   ```
   *(This keeps your `lib/`, `assets/`, and `pubspec.yaml` intact.)*

2. **Add Android permissions** in `android/app/src/main/AndroidManifest.xml` (above `<application`):
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.CAMERA" />
   <uses-feature android:name="android.hardware.camera" android:required="false" />
   ```
   Also update `android:label="Mana Medak"` inside `<application`.

3. **Set `minSdk`** in `android/app/build.gradle` (or `build.gradle.kts`) to at least `21` (required by `webview_flutter` and `google_sign_in`).

4. **(Optional) Configure Google Sign-In OAuth**:
   Register your app package name (`in.manamedak.mana_medak_gramina_upadhi`) and debug/release SHA-1 fingerprints in Google Cloud Console / Firebase Console so Google Sign-In completes cleanly. All public district & GP features work immediately without signing in.

5. **Fetch packages, run tests, and build release APK**:
   ```bash
   flutter pub get
   flutter test
   flutter build apk --release
   ```

6. **Locate the built APK**:
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```
