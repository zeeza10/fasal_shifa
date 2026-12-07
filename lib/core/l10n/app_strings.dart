/// Bilingual string catalog for Urdu (`ur`) and English (`en`).
class AppStrings {
  final bool isUrdu;

  const AppStrings({required this.isUrdu});

  String t(String ur, String en) => isUrdu ? ur : en;

  String get appName => t('فصل شفا', 'FasalShifa');
  String get appTagline => t(
        'آف لائن اے آئی فصل علاج و مشاورتی نظام',
        'Offline AI Crop Doctor & Treatment Advisory',
      );

  // Navigation
  String get navHome => t('ہوم', 'Home');
  String get navScan => t('پتہ اسکین', 'Scan Leaf');
  String get navHistory => t('ریکارڈ', 'History');
  String get navLibrary => t('رہنمائی', 'Library');
  String get navProfile => t('پروفائل', 'Profile');

  // Status pills
  String get offlineReady => t('آف لائن فعال', 'Offline Ready');
  String get onlineSynced => t('آن لائن منسلک', 'Online Mode');
  String get switchLanguage => t('English', 'اردو');

  // Auth / Onboarding
  String get welcomeTitle => t('کسان بھائی، خوش آمدید!', 'Welcome, Farmer!');
  String get welcomeSubtitle => t(
        'انٹرنیٹ کے بغیر اپنی فصلوں کی بیماری پہچانیں اور ماہرین سے تصدیق شدہ اردو علاج حاصل کریں۔',
        'Detect crop leaf diseases without internet and get expert-verified Urdu treatment advice.',
      );
  String get phoneLabel => t('موبائل نمبر', 'Phone Number');
  String get nameLabel => t('کسان کا نام', 'Farmer Name');
  String get districtLabel => t('ضلع / شہر (مثلاً ملتان، ساہیوال)', 'District / City (e.g., Multan)');
  String get loginBtn => t('اکاؤنٹ میں داخل ہوں', 'Sign In');
  String get registerBtn => t('نیا اکاؤنٹ بنائیں', 'Create Account');
  String get continueGuestBtn => t('بغیر اکاؤنٹ آف لائن شروع کریں', 'Continue Offline as Guest');

  // Home screen
  String get dailyStreakTitle => t('آج کا فصل صحت مشن', 'Daily Crop Health Streak');
  String get dailyCheckInBtn => t('آج کا معائنہ مکمل کریں', 'Complete Daily Check-In');
  String get dailyCheckInDone => t('آج کا معائنہ مکمل!', 'Checked In Today!');
  String get scanHeroTitle => t('پتے کی تصویر لیں اور بیماری جانچیں', 'Snap a Leaf & Detect Disease');
  String get scanHeroSubtitle => t(
        'کپاس، گندم، گنا اور مکئی کی فوری تشخیص — انٹرنیٹ کے بغیر',
        'Instant on-device AI check for Cotton, Wheat, Sugarcane & Maize',
      );
  String get scanNowBtn => t('ابھی اسکین کریں', 'Scan Leaf Now');
  String get selectCropTitle => t('اپنی فصل منتخب کریں', 'Select Your Crop');
  String get recentScansTitle => t('حالیہ جانچ', 'Recent Scans');
  String get viewAll => t('سب دیکھیں', 'View All');
  String get noScansYet => t(
        'ابھی تک کوئی پتہ اسکین نہیں کیا گیا۔ پہلا اسکین شروع کریں!',
        'No leaf scans yet. Tap Scan Leaf Now to inspect your first crop!',
      );

  // Scan screen
  String get step1SelectCrop => t('1. فصل منتخب کریں', '1. Choose Crop');
  String get step2CaptureLeaf => t('2. پتے کی تصویر منتخب کریں', '2. Capture or Pick Leaf Photo');
  String get cameraBtn => t('کیمرہ کھولیں', 'Open Camera');
  String get galleryBtn => t('گیلری سے لیں', 'From Gallery');
  String get demoSamplesTitle => t('فوری تجربہ (نمونہ پتے)', 'Quick Test Samples (Demo Mode)');
  String get analyzeBtn => t('اے آئی سے تشخیص کریں', 'Run AI Diagnosis');
  String get analyzingMsg => t('آف لائن ٹینسر فلو ماڈل تجزیہ کر رہا ہے...', 'Running offline TFLite analysis...');
  String get photoTipsTitle => t('بہتر نتیجے کے لیے ہدایات', 'Tips for Accurate Detection');
  String get photoTipsBody => t(
        '• متاثرہ پتے کو صاف روشنی میں رکھیں\n• کیمرہ پتے کے قریب اور فوکس میں رکھیں\n• پس منظر میں صرف ایک پتہ واضح ہو',
        '• Hold the leaf in clear natural light\n• Keep the camera steady and close to spots\n• Frame a single leaf cleanly against the background',
      );

  // Result screen
  String get resultTitle => t('تشخیص کا نتیجہ', 'AI Diagnosis Result');
  String get confidenceLabel => t('اے آئی اعتماد', 'Model Confidence');
  String get topPredictions => t('دیگر ممکنہ امکانات', 'Top Class Probabilities');
  String get viewTreatmentBtn => t('مکمل اردو علاج اور احتیاط دیکھیں', 'View Full Treatment Advisory');
  String get scanAnotherBtn => t('دوسرا پتہ اسکین کریں', 'Scan Another Leaf');
  String get savedOfflineNote => t(
        'ریکارڈ فون میں محفوظ کر لیا گیا ہے (انٹرنیٹ پر خودکار سنک ہو گا)',
        'Saved locally on device (queued for FastAPI sync when online)',
      );

  // Advisory screen
  String get advisoryTitle => t('علاج اور زرعی مشورہ', 'Treatment Advisory');
  String get expertVerified => t('زرعی ماہر سے تصدیق شدہ', 'Verified by Agricultural Expert');
  String get descriptionHeading => t('بیماری کا تعارف', 'Disease Overview');
  String get symptomsHeading => t('ظاہری علامات', 'Visible Symptoms');
  String get causesHeading => t('ممکنہ وجوہات', 'Possible Causes');
  String get managementHeading => t('تدارک اور عملی اقدامات', 'Recommended Management');
  String get preventionHeading => t('بچاؤ کی تدابیر', 'Preventive Measures');
  String get pesticideHeading => t('ماہرانہ زرعی دوا (پیسٹیسائیڈ) رہنمائی', 'Expert-Verified Pesticide Guidance');
  String get safetyHeading => t('اہم حفاظتی انتباہ', 'Critical Safety Precautions');

  // History & Sync
  String get historyTitle => t('تشخیصی تاریخ', 'Detection History');
  String get syncNowBtn => t('ریکارڈ سنک کریں', 'Sync Pending Records');
  String get filterAll => t('تمام', 'All');
  String get filterNeedsAction => t('علاج درکار', 'Needs Care');
  String get filterHealthy => t('صحت مند', 'Healthy');
  String get syncedLabel => t('سنک شدہ', 'Synced');
  String get pendingSyncLabel => t('آف لائن محفوظ', 'Pending Sync');

  // Library
  String get libraryTitle => t('آف لائن فصل و بیماری لائبریری', 'Offline Crop Disease Library');
  String get searchHint => t('بیماری یا علامات تلاش کریں...', 'Search disease or symptoms...');

  // Profile / Settings
  String get profileTitle => t('سیٹنگز اور ماڈل معلومات', 'Settings & System Info');
  String get languageLabel => t('ایپ کی زبان', 'App Language');
  String get offlineSimLabel => t('آف لائن موڈ آزمائش', 'Simulate Offline Mode');
  String get offlineSimSub => t(
        'بغیر انٹرنیٹ کام کرنے کی صلاحیت چیک کریں',
        'Test full on-device detection & Urdu advisory without internet',
      );
  String get aiEngineInfo => t('اے آئی انجن: MobileNetV2 / TFLite (آف لائن)', 'AI Engine: MobileNetV2 / TFLite (On-Device)');
  String get serverUrlLabel => t('فاسٹ اے پی آئی سرور', 'FastAPI Backend URL');
  String get logoutBtn => t('اکاؤنٹ تبدیل کریں', 'Switch Farmer Account');
}
