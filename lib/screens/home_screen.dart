import 'package:flutter/material.dart';

import '../data/app_constants.dart';
import '../data/medak_data.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../services/preferences_service.dart';
import '../widgets/google_account_sheet.dart';
import '../widgets/panchayat_picker_sheet.dart';
import 'about_privacy_screen.dart';
import 'help_screen.dart';
import 'nmms_attendance_screen.dart';
import 'pani_demand_screen.dart';
import 'pdf_forms_screen.dart';
import 'photo_kuli_screen.dart';
import 'webview_screen.dart';
import 'works_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.isTelugu,
    required this.onToggleLanguage,
    required this.prefsService,
    required this.authService,
  });

  final bool isTelugu;
  final VoidCallback onToggleLanguage;
  final PreferencesService prefsService;
  final AuthService authService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedMandal;
  String? _selectedPanchayat;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _restoreSelection();
  }

  Future<void> _restoreSelection() async {
    final mandal = await widget.prefsService.loadSelectedMandal();
    final gp = await widget.prefsService.loadSelectedPanchayat();
    if (!mounted) return;
    setState(() {
      _selectedMandal =
          (mandal != null && medakGPs.containsKey(mandal)) ? mandal : null;
      _selectedPanchayat = (_selectedMandal != null && gp != null) ? gp : null;
      _loaded = true;
    });
  }

  Future<void> _onMandalChanged(String? mandal) async {
    setState(() {
      _selectedMandal = mandal;
      _selectedPanchayat = null;
    });
    await widget.prefsService.saveSelection(mandal: mandal, panchayat: null);
  }

  Future<void> _openPanchayatPicker(AppStrings s) async {
    final mandal = _selectedMandal;
    if (mandal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.selectMandalHint)),
      );
      return;
    }

    final list = medakGPs[mandal] ?? const [];
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PanchayatPickerSheet(
        mandal: mandal,
        panchayats: list,
        selectedName: _selectedPanchayat,
        strings: s,
      ),
    );

    if (picked != null && picked.trim().isNotEmpty && mounted) {
      final clean = picked.trim();
      setState(() => _selectedPanchayat = clean);
      await widget.prefsService.saveSelection(mandal: mandal, panchayat: clean);
    }
  }

  void _openWebView(AppStrings s, String title, String url) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WebViewScreen(
          title: title,
          url: url,
          strings: s,
        ),
      ),
    );
  }

  void _openGoogleSheet(AppStrings s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => GoogleAccountSheet(
        authService: widget.authService,
        strings: s,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isTelugu: widget.isTelugu);
    final selectedGpData =
        (_selectedMandal != null && _selectedPanchayat != null)
            ? findPanchayat(_selectedMandal!, _selectedPanchayat!)
            : null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 34,
                height: 34,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.appShortTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    s.schemeSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onToggleLanguage,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(AppColors.accentOrangeValue),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  s.langToggleLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: widget.authService,
            builder: (context, _) {
              return IconButton(
                tooltip: s.googleSignInTitle,
                onPressed: () => _openGoogleSheet(s),
                icon: Icon(
                  widget.authService.isSignedIn
                      ? Icons.verified_user_rounded
                      : Icons.account_circle_rounded,
                ),
              );
            },
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
              children: [
                // Top 3 District Dashboard Stat Cards
                _buildDistrictStats(s),
                const SizedBox(height: 14),

                // Selection Flow Card (State -> District -> Mandal -> GP)
                _buildSelectionCard(s),

                // Mee Panchayat Banner & Details Card
                if (_selectedPanchayat != null && _selectedMandal != null) ...[
                  const SizedBox(height: 14),
                  _buildMeePanchayatCard(s, _selectedMandal!, _selectedPanchayat!, selectedGpData),
                ],

                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        color: Color(AppColors.primaryGreenValue),
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.servicesHeading,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(AppColors.darkGreenValue),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 8 Big Cards Grid (2 columns)
                _buildServicesGrid(s),

                const SizedBox(height: 18),
                // Help + About/Privacy quick action row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HelpScreen(strings: s),
                            ),
                          );
                        },
                        icon: const Icon(Icons.help_outline_rounded),
                        label: Text(
                          s.helpTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AboutPrivacyScreen(
                                strings: s,
                                authService: widget.authService,
                                prefsService: widget.prefsService,
                                onLocalDataCleared: () async {
                                  if (!mounted) return;
                                  setState(() {
                                    _selectedMandal = null;
                                    _selectedPanchayat = null;
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.privacy_tip_outlined),
                        label: Text(
                          s.t('గోప్యత / గురించి', 'About / Privacy'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(AppColors.softOrangeBgValue),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(AppColors.accentOrangeValue).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: Color(AppColors.accentOrangeValue),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.privateAppBadge,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7A3B00),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDistrictStats(AppStrings s) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: formatIndianNumber(kTotalGramPanchayats),
            label: s.statPanchayats,
            icon: Icons.holiday_village_rounded,
            accentColor: const Color(AppColors.primaryGreenValue),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            value: formatIndianNumber(kTotalJobCards),
            label: s.statJobCards,
            icon: Icons.badge_rounded,
            accentColor: const Color(AppColors.accentOrangeValue),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            value: formatLakhs(kTotalPersondays),
            label: s.statPersondays,
            icon: Icons.trending_up_rounded,
            accentColor: const Color(AppColors.darkGreenValue),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionCard(AppStrings s) {
    final mandalCount =
        _selectedMandal != null ? (medakGPs[_selectedMandal]?.length ?? 0) : 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Color(AppColors.primaryGreenValue),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.selectYourPanchayat,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Color(AppColors.darkGreenValue),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Fixed State -> District pills
            Row(
              children: [
                Expanded(
                  child: _FixedLocationPill(
                    label: s.stateLabel,
                    value: s.stateValue,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.grey),
                ),
                Expanded(
                  child: _FixedLocationPill(
                    label: s.districtLabel,
                    value: s.districtValue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Mandal Dropdown (21 Mandals)
            DropdownButtonFormField<String>(
              value: _selectedMandal,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: s.mandalLabel,
                prefixIcon: const Icon(Icons.map_rounded),
                filled: true,
                fillColor: const Color(AppColors.softGreenBgValue),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              hint: Text(s.selectMandalHint),
              items: medakMandals
                  .map(
                    (m) => DropdownMenuItem<String>(
                      value: m,
                      child: Text(
                        '$m (${medakGPs[m]?.length ?? 0})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _onMandalChanged,
            ),
            const SizedBox(height: 12),
            // Searchable Gram Panchayat Picker
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openPanchayatPicker(s),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: _selectedMandal != null
                      ? '${s.gpLabel} ($mandalCount)'
                      : s.gpLabel,
                  prefixIcon: const Icon(Icons.location_city_rounded),
                  suffixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: _selectedMandal != null
                      ? const Color(AppColors.softOrangeBgValue)
                      : Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                child: Text(
                  _selectedPanchayat ?? s.selectGpHint,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: _selectedPanchayat != null
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: _selectedPanchayat != null
                        ? Colors.black87
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeePanchayatCard(
    AppStrings s,
    String mandal,
    String gpName,
    Map<String, dynamic>? gpData,
  ) {
    final totalJC = gpData?['totalJC'] as int? ?? 0;
    final reported = gpData?['reported'] as int? ?? 0;
    final persondays = gpData?['persondays'] as int? ?? 0;
    final ratio = totalJC > 0 ? (reported / totalJC).clamp(0.0, 1.0) : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(AppColors.primaryGreenValue),
            Color(AppColors.darkGreenValue),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(AppColors.primaryGreenValue).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(AppColors.accentOrangeValue),
                child: Icon(Icons.home_work_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.meePanchayatBanner(gpName),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$mandal • ${s.districtValue}, ${s.stateValue}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                ),
                onPressed: () => _openPanchayatPicker(s),
                child: Text(s.changeLabel),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (gpData == null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                s.gpDataNotInPdfNote,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            )
          else ...[
            Text(
              s.gpDetailsHeading,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MiniWhiteMetric(
                    label: s.statJobCards,
                    value: formatIndianNumber(totalJC),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniWhiteMetric(
                    label: s.statReportedJCs,
                    value: formatIndianNumber(reported),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniWhiteMetric(
                    label: s.statTotalPersondays,
                    value: formatIndianNumber(persondays),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.activeReportingRate,
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                Text(
                  '${(ratio * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: Colors.white24,
                color: const Color(AppColors.accentOrangeValue),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServicesGrid(AppStrings s) {
    final cards = [
      _ServiceCardItem(
        title: s.card1Title,
        subtitle: s.card1Sub,
        icon: Icons.badge_rounded,
        color: const Color(AppColors.primaryGreenValue),
        onTap: () => _openWebView(s, s.card1Title, PortalUrls.jobCardUrl),
      ),
      _ServiceCardItem(
        title: s.card2Title,
        subtitle: s.card2Sub,
        icon: Icons.fingerprint_rounded,
        color: const Color(AppColors.accentOrangeValue),
        onTap: () => _openWebView(s, s.card2Title, PortalUrls.ekycUrl),
      ),
      _ServiceCardItem(
        title: s.card3Title,
        subtitle: s.card3Sub,
        icon: Icons.currency_rupee_rounded,
        color: const Color(0xFF1565C0),
        onTap: () => _openWebView(s, s.card3Title, PortalUrls.wagePaymentUrl),
      ),
      _ServiceCardItem(
        title: s.card4Title,
        subtitle: s.card4Sub,
        icon: Icons.calendar_month_rounded,
        color: const Color(0xFF6A1B9A),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NmmsAttendanceScreen(
                strings: s,
                prefsService: widget.prefsService,
                selectedMandal: _selectedMandal,
                selectedPanchayat: _selectedPanchayat,
              ),
            ),
          );
        },
      ),
      _ServiceCardItem(
        title: s.card5Title,
        subtitle: s.card5Sub,
        icon: Icons.pan_tool_rounded,
        color: const Color(0xFFD84315),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PaniDemandScreen(strings: s),
            ),
          );
        },
      ),
      _ServiceCardItem(
        title: s.card6Title,
        subtitle: s.card6Sub,
        icon: Icons.camera_alt_rounded,
        color: const Color(0xFF00838F),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PhotoKuliScreen(
                strings: s,
                prefsService: widget.prefsService,
                selectedMandal: _selectedMandal,
                selectedPanchayat: _selectedPanchayat,
              ),
            ),
          );
        },
      ),
      _ServiceCardItem(
        title: s.card7Title,
        subtitle: s.card7Sub,
        icon: Icons.engineering_rounded,
        color: const Color(0xFF2E7D32),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WorksListScreen(strings: s),
            ),
          );
        },
      ),
      _ServiceCardItem(
        title: s.card8Title,
        subtitle: s.card8Sub,
        icon: Icons.picture_as_pdf_rounded,
        color: const Color(0xFFC62828),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PdfFormsScreen(strings: s),
            ),
          );
        },
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.02,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final item = cards[index];
        return Material(
          color: Colors.white,
          elevation: 2,
          shadowColor: item.color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: item.onTap,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: item.color.withValues(alpha: 0.22),
                  width: 1.3,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.icon,
                      size: 31,
                      color: item.color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: Color(0xFF1A2820),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.accentColor,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: accentColor, size: 22),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: accentColor,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _FixedLocationPill extends StatelessWidget {
  const _FixedLocationPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(AppColors.softGreenBgValue),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(AppColors.primaryGreenValue).withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(AppColors.darkGreenValue),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniWhiteMetric extends StatelessWidget {
  const _MiniWhiteMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCardItem {
  const _ServiceCardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
