class AppStrings {
  const AppStrings({required this.isTelugu});

  final bool isTelugu;

  String t(String te, String en) => isTelugu ? te : en;

  String get appTitle => t('మన మెదక్ - గ్రామీణ ఉపాధి', 'Mana Medak - Gramina Upadhi');
  String get appShortTitle => t('మన మెదక్', 'Mana Medak');
  String get schemeSubtitle => t(
        'VB-G RAM G • మెదక్ జిల్లా • FY 2026-27',
        'VB-G RAM G • Medak District • FY 2026-27',
      );
  String get langToggleLabel => isTelugu ? 'EN' : 'తెలుగు';

  // Top stats
  String get statPanchayats => t('పంచాయతీలు', 'Panchayats');
  String get statJobCards => t('జాబ్ కార్డులు', 'Job Cards');
  String get statPersondays => t('లక్షల పనిదినాలు', 'Lakh Persondays');
  String get statReportedJCs => t('రిపోర్ట్ అయిన JCs', 'Reported JCs');
  String get statTotalPersondays => t('మొత్తం పనిదినాలు', 'Total Persondays');

  // Selection flow
  String get selectYourPanchayat => t('మీ గ్రామ పంచాయతీని ఎంచుకోండి', 'Select Your Gram Panchayat');
  String get stateLabel => t('రాష్ట్రం', 'State');
  String get districtLabel => t('జిల్లా', 'District');
  String get stateValue => t('తెలంగాణ', 'Telangana');
  String get districtValue => t('మెదక్', 'Medak');
  String get mandalLabel => t('మండలం (21 మండలాలు)', 'Mandal (21 Mandals)');
  String get selectMandalHint => t('మండలాన్ని ఎంచుకోండి', 'Choose Mandal');
  String get gpLabel => t('గ్రామ పంచాయతీ', 'Gram Panchayat');
  String get selectGpHint => t('పంచాయతీని ఎంచుకోండి', 'Choose Gram Panchayat');
  String get searchGpHint => t('పంచాయతీ పేరు వెతకండి...', 'Search Panchayat name...');
  String get customGpFallback => t(
        'జాబితాలో లేకపోతే పేరు టైప్ చేసి ఎంచుకోండి',
        'If not in list, type name & use it',
      );
  String get useTypedName => t('ఈ పేరును ఉపయోగించు', 'Use Typed Name');
  String get noMatchingGp => t('సరిపోయే పంచాయతీ కనబడలేదు.', 'No matching Panchayat found.');
  String meePanchayatBanner(String name) =>
      t('మీ పంచాయతీ: $name', 'Mee Panchayat: $name');
  String get gpDataNotInPdfNote => t(
        'ఈ పేరు PDF జాబితాలో లేదు. దయచేసి జాబితా నుండి పంచాయతీని ఎంచుకుని ఖచ్చితమైన గణాంకాలు చూడండి.',
        'This custom name is not in the PDF table. Select a listed GP for exact FY 2026-27 figures.',
      );
  String get gpDetailsHeading => t('పంచాయతీ వివరాలు (FY 2026-27)', 'Panchayat Details (FY 2026-27)');
  String get activeReportingRate => t('రిపోర్టింగ్ శాతం', 'Reporting Rate');
  String get changeLabel => t('మార్చండి', 'Change');

  // 8 Main Grid Cards
  String get servicesHeading => t('ప్రధాన సేవలు', 'Quick Services');
  String get card1Title => t('జాబ్ కార్డు వివరాలు', 'Job Card Vivaramu');
  String get card1Sub => t('అధికారిక పోర్టల్', 'Official WebView');
  String get card2Title => t('e-KYC స్థితి', 'e-KYC Status');
  String get card2Sub => t('ధృవీకరణ తనిఖీ', 'Verify on Portal');
  String get card3Title => t('కూలీ డబ్బు స్థితి', 'Kulie Dabbu Status');
  String get card3Sub => t('వేతన చెల్లింపులు', 'Wage Payments');
  String get card4Title => t('రోజు హాజరు NMMS', 'Roju Hajuru NMMS');
  String get card4Sub => t('హాజరు & ఫోటో సేవ్', 'Portal + Save Photo');
  String get card5Title => t('పని డిమాండ్', 'Pani Demand');
  String get card5Sub => t('3 దశలలో దరఖాస్తు', 'Apply in 3 Steps');
  String get card6Title => t('ఫోటోతో కూలీ', 'Photo tho Kuli');
  String get card6Sub => t('ఫోన్‌లోనే సేవ్', 'Save Locally Only');
  String get card7Title => t('375 రకాల పనులు', '375 Rakala Panulu');
  String get card7Sub => t('నీరు, రోడ్డు, చెరువు, మొక్కలు', 'Water, Road, Pond, Trees');
  String get card8Title => t('ఫారమ్‌లు / PDF లు', 'Formlu / PDF lu');
  String get card8Sub => t('డౌన్‌లోడ్ & వాట్సాప్ షేర్', 'Download & WhatsApp');

  // Footer & Navigation
  String get helpTitle => t('సహాయం (3 దశలు)', 'Help (3 Steps)');
  String get aboutTitle => t('గురించి / గోప్యతా విధానం', 'About / Privacy Policy');
  String get privateAppBadge => t(
        'ఇది అధికారిక ప్రభుత్వ యాప్ కాదు • ప్రైవేట్ సహాయక యాప్',
        'NOT an Official Govt App • Private Helper App',
      );
  String get noAdsBadge => t('ప్రకటనలు లేవు • సురక్షితం', 'No Ads • Safe & Private');

  // WebView
  String get webViewOfficialNote => t(
        'అధికారిక ప్రభుత్వ సైట్ తెరవబడుతోంది (డేటా సేకరణ / Captcha బైపాస్ లేదు).',
        'Viewing official govt site directly (no scraping / no captcha bypass).',
      );
  String get webViewErrorTitle => t('పేజీ లోడ్ కాలేదు', 'Could not load page');
  String get webViewErrorSub => t(
        'మీ ఇంటర్నెట్ కనెక్షన్ తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.',
        'Please check your internet connection and try again.',
      );
  String get retry => t('మళ్లీ ప్రయత్నించండి', 'Retry');
  String get reload => t('రీలోడ్', 'Reload');

  // NMMS
  String get openNmmsPortal => t('NMMS పోర్టల్ తెరవండి', 'Open NMMS Portal');
  String get saveAttendancePhoto => t('హాజరు ఫోటో సేవ్ చేయండి', 'Save Attendance Photo');
  String get attendanceLocalNote => t(
        'ఈ ఫోటో మీ ఫోన్‌లో మాత్రమే సేవ్ అవుతుంది. ఇది ప్రభుత్వ రికార్డును మార్చదు.',
        'Saved strictly on your phone only. It does NOT update any government record.',
      );
  String get savedAttendanceHeading => t('సేవ్ చేసిన హాజరు ఫోటోలు', 'Saved Attendance Photos');
  String get noAttendancePhotos => t(
        'ఇంకా హాజరు ఫోటోలు సేవ్ చేయలేదు.',
        'No attendance photos saved yet.',
      );
  String get captureCamera => t('కెమెరాతో తీయండి', 'Take with Camera');
  String get pickGallery => t('గ్యాలరీ నుండి ఎంచుకోండి', 'Choose from Gallery');
  String get attendanceNoteHint => t('పని స్థలం / గమనిక (ఐచ్ఛికం)', 'Site / Note (Optional)');
  String get photoSavedMsg => t('ఫోటో మీ ఫోన్‌లో సేవ్ అయింది!', 'Photo saved on your phone!');

  // Pani Demand
  String get openDemandPortal => t('పని డిమాండ్ పోర్టల్ తెరవండి', 'Open Demand Portal');
  String get demandStepsHeading => t('పని డిమాండ్ దరఖాస్తు చేసే 3 దశలు', '3 Steps to Apply for Work Demand');
  String get demandStep1Title => t('1. జాబ్ కార్డు వివరాలు సిద్ధం చేయండి', '1. Keep Job Card Details Ready');
  String get demandStep1Desc => t(
        'మీ జాబ్ కార్డు నంబర్, పని కావాల్సిన తేదీలు మరియు కుటుంబ సభ్యుల పేర్లను సిద్ధంగా ఉంచుకోండి.',
        'Keep your Job Card number, preferred work dates, and adult family member names ready.',
      );
  String get demandStep2Title => t('2. ఆన్‌లైన్ లేదా పంచాయతీలో దరఖాస్తు చేయండి', '2. Apply Online or at GP Office');
  String get demandStep2Desc => t(
        'పైన ఉన్న బటన్‌తో అధికారిక vbgramg.dord.gov.in పోర్టల్‌లో లేదా గ్రామ పంచాయతీ కార్యాలయంలో ఫారం ఇవ్వండి.',
        'Use the button above for vbgramg.dord.gov.in OR submit a written form at your Gram Panchayat office.',
      );
  String get demandStep3Title => t('3. రసీదు తప్పక తీసుకోండి', '3. Collect Dated Receipt');
  String get demandStep3Desc => t(
        'మీ దరఖాస్తు సమర్పించిన తేదీ ఉన్న రసీదును తప్పనిసరిగా భద్రపరచుకోండి.',
        'Always collect and keep a dated acknowledgement receipt for your work demand.',
      );
  String get openFormsCta => t('పని డిమాండ్ PDF ఫారం చూడండి', 'Open Work Demand PDF Form');

  // Photo tho Kuli
  String get addPhotoKuli => t('కొత్త ఫోటో తీయండి', 'Take New Photo');
  String get workerNameLabel => t('కూలీ పేరు', 'Worker Name');
  String get workerNameHint => t('ఉదా: రాములు', 'e.g., Ramulu');
  String get dateLabel => t('తేదీ', 'Date');
  String get saveLocallyBtn => t('ఫోన్‌లో మాత్రమే సేవ్ చేయండి', 'Save Locally on Phone');
  String get kuliLocalWarning => t(
        'పేరు, తేదీ మరియు ఫోటో మీ ఫోన్ లోనే సురక్షితంగా ఉంటాయి. ఏ సర్వర్‌కు పంపబడవు.',
        'Name, Date & Photo stay strictly on your phone. Nothing is uploaded to any server.',
      );
  String get savedKuliRecords => t('సేవ్ చేసిన రికార్డులు', 'Saved Records');
  String get noKuliRecords => t(
        'ఇంకా ఫోటో రికార్డులు లేవు. పైన ఉన్న బటన్‌తో కెమెరా తెరవండి.',
        'No photo records yet. Tap the button above to open the camera.',
      );
  String get enterNameError => t('దయచేసి పేరు నమోదు చేయండి.', 'Please enter a name.');
  String get capturePhotoFirstError => t('దయచేసి ముందుగా ఫోటో తీయండి.', 'Please take a photo first.');
  String get deleteTitle => t('తొలగించాలా?', 'Delete Item?');
  String get deleteConfirm => t('ఈ లోకల్ ఫోటో రికార్డును తొలగించాలా?', 'Delete this local photo record?');
  String get cancel => t('రద్దు', 'Cancel');
  String get delete => t('తొలగించు', 'Delete');
  String get share => t('షేర్', 'Share');

  // 375 Works
  String get worksSearchHint => t('పని పేరు లేదా కోడ్ వెతకండి...', 'Search work name or code...');
  String get allCategories => t('అన్నీ', 'All');
  String categoryLabel(String key) {
    switch (key) {
      case 'Water':
        return t('నీరు', 'Water');
      case 'Road':
        return t('రోడ్డు', 'Road');
      case 'Pond':
        return t('చెరువు', 'Pond');
      case 'Plantation':
        return t('మొక్కల పెంపకం', 'Plantation');
      default:
        return key;
    }
  }

  // PDFs
  String get downloadBtn => t('డౌన్‌లోడ్', 'Download');
  String get shareWhatsappBtn => t('వాట్సాప్ షేర్', 'Share WhatsApp');
  String pdfDownloadedMsg(String path) =>
      t('PDF ఫోన్‌లో సేవ్ అయింది:\n$path', 'PDF saved on phone:\n$path');
  String get pdfOpenError => t('PDF సేవ్ చేయడంలో లోపం జరిగింది.', 'Could not save PDF.');

  // Help screen
  String get helpStep1Title => t('దశ 1: యాప్ తెరవండి', 'Step 1: Download & Open App');
  String get helpStep1Desc => t(
        'మన మెదక్ యాప్‌ను తెరవండి. పైన ఉన్న బటన్‌తో తెలుగు లేదా ఇంగ్లీష్ భాషను ఎంచుకోండి.',
        'Download and open the Mana Medak app. Choose Telugu or English at the top.',
      );
  String get helpStep2Title => t('దశ 2: మండలం & పంచాయతీ ఎంచుకోండి', 'Step 2: Select Mandal & GP');
  String get helpStep2Desc => t(
        '21 మండలాలలో మీ మండలాన్ని, ఆపై 492 గ్రామ పంచాయతీలలో మీ పంచాయతీని ఎంచుకోండి. అది ఫోన్‌లో సేవ్ అవుతుంది.',
        'Choose your Mandal from 21 mandals and your Gram Panchayat from 492 GPs. Your choice is saved locally.',
      );
  String get helpStep3Title => t('దశ 3: జాబ్ కార్డు చెక్ చేయండి', 'Step 3: Check Job Card');
  String get helpStep3Desc => t(
        'జాబ్ కార్డు, e-KYC, కూలీ డబ్బు కార్డుపై నొక్కి అధికారిక ప్రభుత్వ పోర్టల్‌లో మీ వివరాలను సురక్షితంగా చూడండి.',
        'Tap Job Card, e-KYC, or Wage Payment cards to check your details safely on the official portal.',
      );

  // Google Sign-In (No password)
  String get googleSignInTitle => t('Google సైన్-ఇన్', 'Google Sign-In');
  String get signInWithGoogle => t('Google తో సైన్-ఇన్ చేయండి', 'Sign in with Google');
  String get signOut => t('సైన్-అవుట్', 'Sign Out');
  String get googleOnlyNote => t(
        'పాస్‌వర్డ్ అవసరం లేదు. కేవలం Google Sign-In మాత్రమే (ఐచ్ఛికం). పబ్లిక్ డేటా చూడటానికి సైన్-ఇన్ తప్పనిసరి కాదు.',
        'No password required. Login is only with Google Sign-In (optional). Public data works without signing in.',
      );
  String get signedInAs => t('సైన్-ఇన్ అయిన ఖాతా', 'Signed in as');
  String get notSignedIn => t('ఇంకా సైన్-ఇన్ చేయలేదు', 'Not signed in');
  String get clearLocalData => t('ఫోన్‌లోని సేవ్ డేటా తొలగించండి', 'Clear Local Saved Data');
  String get clearLocalDataDone => t('లోకల్ డేటా తొలగించబడింది.', 'Local data cleared.');

  // Exact Privacy Policy text requested by user
  static const String exactPrivacyPolicyEnglish =
      'This is NOT an official Government App. This is a private app made by a Gram Panchayat Secretary. '
      'It only shows public data already published by Govt of India on vbgramg.dord.gov.in. '
      'It does not create or change any government records. '
      'We do not collect Aadhaar, Bank details, OTP. '
      'All saved data stays on your phone.';

  String get privacyPolicyTelugu =>
      'ఇది అధికారిక ప్రభుత్వ యాప్ కాదు. ఇది ఒక గ్రామ పంచాయతీ కార్యదర్శి రూపొందించిన ప్రైవేట్ యాప్. '
      'భారత ప్రభుత్వం vbgramg.dord.gov.in లో ఇప్పటికే ప్రచురించిన పబ్లిక్ డేటాను మాత్రమే ఇది చూపిస్తుంది. '
      'ఇది ఏ ప్రభుత్వ రికార్డులను సృష్టించదు లేదా మార్చదు. '
      'మేము ఆధార్, బ్యాంక్ వివరాలు, OTP సేకరించము. '
      'సేవ్ చేసిన అన్ని వివరాలు మీ ఫోన్‌లోనే ఉంటాయి.';

  String get dataSourceHeading => t('డేటా మూలం', 'Data Source');
  String get dataSourceBody => t(
        'PDF: GP_wise_Persondays_generated_in_VB-G_RAM_G_FY_2026-27.pdf\n'
        'జిల్లా: మెదక్, తెలంగాణ • 21 మండలాలు • 492 గ్రామ పంచాయతీలు\n'
        'మొత్తం జాబ్ కార్డులు: 1,66,856 • రిపోర్ట్ అయినవి: 61,634\n'
        'మొత్తం పనిదినాలు: 15,77,398 (15.77 లక్షలు)',
        'PDF: GP_wise_Persondays_generated_in_VB-G_RAM_G_FY_2026-27.pdf\n'
        'District: Medak, Telangana • 21 Mandals • 492 Gram Panchayats\n'
        'Total Job Cards: 1,66,856 • Reported JCs: 61,634\n'
        'Total Persondays: 15,77,398 (15.77 Lakh)',
      );
}
