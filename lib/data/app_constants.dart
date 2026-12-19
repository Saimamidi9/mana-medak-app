class AppColors {
  static const int primaryGreenValue = 0xFF0B7A43;
  static const int darkGreenValue = 0xFF07572F;
  static const int accentOrangeValue = 0xFFFF7A00;
  static const int softGreenBgValue = 0xFFF2F9F5;
  static const int softOrangeBgValue = 0xFFFFF4E8;
}

class PortalUrls {
  // Official VB-G RAM G portal base URL.
  // All govt services open directly in WebView so citizens interact with the
  // official portal natively (no scraping, no captcha bypass).
  static const String baseUrl = 'https://vbgramg.dord.gov.in';
  static const String jobCardUrl = 'https://vbgramg.dord.gov.in';
  static const String ekycUrl = 'https://vbgramg.dord.gov.in';
  static const String wagePaymentUrl = 'https://vbgramg.dord.gov.in';
  static const String nmmsUrl = 'https://vbgramg.dord.gov.in';
  static const String paniDemandUrl = 'https://vbgramg.dord.gov.in';
}

class PdfAssetItem {
  const PdfAssetItem({
    required this.id,
    required this.assetPath,
    required this.fileName,
    required this.titleTe,
    required this.titleEn,
    required this.descTe,
    required this.descEn,
  });

  final String id;
  final String assetPath;
  final String fileName;
  final String titleTe;
  final String titleEn;
  final String descTe;
  final String descEn;
}

const List<PdfAssetItem> kPdfAssetItems = [
  PdfAssetItem(
    id: 'job_card_form',
    assetPath: 'assets/pdfs/job_card_application_form.pdf',
    fileName: 'job_card_application_form.pdf',
    titleTe: 'జాబ్ కార్డు దరఖాస్తు ఫారం',
    titleEn: 'Job Card Application Form',
    descTe: 'గ్రామ పంచాయతీలో కొత్త జాబ్ కార్డు కోసం దరఖాస్తు నమూనా.',
    descEn: 'Draft template for requesting a new Job Card at the GP office.',
  ),
  PdfAssetItem(
    id: 'work_demand_form',
    assetPath: 'assets/pdfs/work_demand_application_form.pdf',
    fileName: 'work_demand_application_form.pdf',
    titleTe: 'పని డిమాండ్ దరఖాస్తు ఫారం',
    titleEn: 'Work Demand Application Form',
    descTe: 'పని కోరుకునే జాబ్ కార్డు దారుల కోసం లిఖితపూర్వక ఫారం.',
    descEn: 'Written request template for employment (Pani Demand).',
  ),
  PdfAssetItem(
    id: 'ekyc_checklist',
    assetPath: 'assets/pdfs/ekyc_guidance_checklist.pdf',
    fileName: 'ekyc_guidance_checklist.pdf',
    titleTe: 'e-KYC మార్గదర్శక జాబితా',
    titleEn: 'e-KYC Guidance Checklist',
    descTe: 'e-KYC పూర్తి చేయడానికి ముందు తీసుకెళ్లాల్సిన వివరాల జాబితా.',
    descEn: 'Checklist to prepare before visiting GP office or portal.',
  ),
  PdfAssetItem(
    id: 'medak_summary',
    assetPath: 'assets/pdfs/medak_vbgramg_summary_fy2026_27.pdf',
    fileName: 'medak_vbgramg_summary_fy2026_27.pdf',
    titleTe: 'మెదక్ జిల్లా సారాంశ నివేదిక (FY 2026-27)',
    titleEn: 'Medak District Summary (FY 2026-27)',
    descTe: '21 మండలాలు, 492 పంచాయతీల పనిదినాల పూర్తి సారాంశం.',
    descEn: 'Exact summary of 21 Mandals, 492 GPs, JCs & Persondays.',
  ),
];

/// Formats integers in Indian numbering format (e.g., 166856 -> 1,66,856).
String formatIndianNumber(int number) {
  final isNegative = number < 0;
  final s = number.abs().toString();
  if (s.length <= 3) {
    return isNegative ? '-$s' : s;
  }
  final lastThree = s.substring(s.length - 3);
  final rest = s.substring(0, s.length - 3);
  final buffer = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    final posFromRight = rest.length - i;
    buffer.write(rest[i]);
    if (posFromRight > 1 && posFromRight % 2 == 1) {
      buffer.write(',');
    }
  }
  final formatted = '${buffer.toString()},$lastThree';
  return isNegative ? '-$formatted' : formatted;
}

/// Formats persondays to Lakh label (e.g., 1577398 -> 15.77).
String formatLakhs(int number) {
  return (number / 100000.0).toStringAsFixed(2);
}

/// Formats DateTime as DD-MM-YYYY.
String formatDateDMY(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d-$m-${date.year}';
}
