/// Bilingual string catalog for Urdu (`ur`) and English (`en`).
class AppStrings {
  final bool isUrdu;

  const AppStrings({required this.isUrdu});

  String t(String ur, String en) => isUrdu ? ur : en;

  String get appName => t('فصل شفا', 'FasalShifa');
  String get appTagline => t(
        'آف لائن فصل معلومات اور زرعی مشورہ',
        'Offline Crop Information & Advisory',
      );
  String get loadingMessage =>
      t('آپ کا فصل معاون تیار ہو رہا ہے', 'Preparing your crop assistant');

  // Navigation
  String get navHome => t('ہوم', 'Home');
  String get navScan => t('پتہ اسکین', 'Scan Leaf');
  String get navHistory => t('ریکارڈ', 'History');
  String get navLibrary => t('رہنمائی', 'Library');
  String get navProfile => t('پروفائل', 'Profile');

  // Status pills
  String get offlineReady =>
      t('آف لائن معلومات دستیاب', 'Offline Crop Library Available');
  String get onlineSynced => t('آن لائن منسلک', 'Online Mode');
  String get switchLanguage => t('English', 'اردو');

  // Auth / Onboarding
  String get welcomeTitle => t('کسان بھائی، خوش آمدید!', 'Welcome, Farmer!');
  String get welcomeSubtitle => t(
        'فصلوں کی معلومات اور اردو زرعی رہنمائی آف لائن دیکھیں۔ تصویر سے بیماری کی اے آئی تشخیص فی الحال دستیاب نہیں۔',
        'Browse offline crop information and Urdu care guidance. AI disease diagnosis from photos is not currently available.',
      );
  String get phoneLabel => t('موبائل نمبر', 'Phone Number');
  String get nameLabel => t('کسان کا نام', 'Farmer Name');
  String get districtLabel =>
      t('ضلع / شہر (مثلاً ملتان، ساہیوال)', 'District / City (e.g., Multan)');
  String get loginBtn => t('اکاؤنٹ میں داخل ہوں', 'Sign In');
  String get registerBtn => t('نیا اکاؤنٹ بنائیں', 'Create Account');
  String get continueGuestBtn =>
      t('بغیر اکاؤنٹ آف لائن شروع کریں', 'Continue Offline as Guest');

  // Home screen
  String get dailyStreakTitle =>
      t('آج کا فصل صحت مشن', 'Daily Crop Health Streak');
  String get dailyCheckInBtn =>
      t('آج کا معائنہ مکمل کریں', 'Complete Daily Check-In');
  String get dailyCheckInDone => t('آج کا معائنہ مکمل!', 'Checked In Today!');
  String get scanHeroTitle =>
      t('فصل کے پتے کی تصویر جانچیں', 'Check a Crop Leaf Photo');
  String get scanHeroSubtitle => t(
        'تصویر کی بنیادی جانچ دستیاب ہے؛ بیماری کی اے آئی تشخیص ابھی تیار نہیں۔',
        'Basic photo checks are available; AI disease diagnosis is not ready yet.',
      );
  String get scanNowBtn => t('ابھی اسکین کریں', 'Scan Leaf Now');
  String get selectCropTitle => t('اپنی فصل منتخب کریں', 'Select Your Crop');
  String get recentScansTitle => t('حالیہ جانچ', 'Recent Scans');
  String get viewAll => t('سب دیکھیں', 'View All');
  String get noScansYet => t(
        'ابھی تک کوئی تصدیق شدہ تشخیص محفوظ نہیں۔ تصویر کی بیماری تشخیص فی الحال بند ہے۔',
        'No verified diagnoses are saved. Photo disease diagnosis is currently disabled.',
      );
  String get unverifiedHistoryTitle =>
      t('پرانا غیر تصدیق شدہ ریکارڈ', 'Legacy unverified record');
  String get unverifiedHistoryMessage => t(
        'یہ پرانا ریکارڈ ماڈل سے تصدیق شدہ نہیں؛ اسے تشخیص یا علاج نہ سمجھیں۔',
        'This legacy record was not verified by a model. Do not treat it as a diagnosis or treatment recommendation.',
      );
  String get unverifiedDiagnosisNotice => t(
        'یہ محفوظ شدہ ریکارڈ تصدیق شدہ تشخیص نہیں ہے۔ اس لیے بیماری، اعتماد یا علاج نہیں دکھایا جائے گا۔',
        'This saved record is not a validated diagnosis. Disease, confidence, and treatment details are hidden.',
      );

  // Scan screen
  String get step1SelectCrop => t('1. فصل منتخب کریں', '1. Choose Crop');
  String get step2CaptureLeaf =>
      t('2. پتے کی تصویر منتخب کریں', '2. Capture or Pick Leaf Photo');
  String get cameraBtn => t('کیمرہ کھولیں', 'Open Camera');
  String get cameraChoiceTitle => t('کیمرہ منتخب کریں', 'Choose camera');
  String get frontCameraLabel => t('فرنٹ کیمرہ', 'Front camera');
  String get rearCameraLabel => t('بیک کیمرہ', 'Back camera');
  String get galleryBtn => t('گیلری سے لیں', 'From Gallery');
  String get capturePhotoPrompt => t(
        'کیمرہ یا گیلری سے صاف پتے کی تصویر منتخب کریں',
        'Capture or choose a clear crop-leaf photo',
      );
  String get diagnosisUnavailableLabel =>
      t('اے آئی تشخیص دستیاب نہیں', 'AI Diagnosis Unavailable');
  String get diagnosisActionLabel =>
      t('بیماری کی تشخیص کریں', 'Diagnose Disease');
  String get diagnosisInProgressMessage =>
      t('اے آئی جانچ جاری ہے...', 'AI diagnosis in progress...');
  String get imageValidationInProgress =>
      t('تصویر کی جانچ جاری ہے...', 'Validating selected image...');
  String get noImageSelected =>
      t('ابھی کوئی تصویر منتخب نہیں۔', 'No image selected.');
  String get faceRejectedMessage => t(
        'تصویر میں انسانی چہرہ موجود ہے۔ براہِ کرم پودے یا پتے کی تصویر منتخب کریں۔',
        'A human face was detected. Please upload a plant or leaf photograph.',
      );
  String get faceValidationUnavailableMessage => t(
        'چہرے کی حفاظتی جانچ دستیاب نہیں؛ تصویر قبول نہیں کی گئی۔',
        'Face-safety validation is unavailable; the image was not accepted.',
      );
  String get plantValidationUnavailableMessage => t(
        'چہرہ نہیں ملا، لیکن پودے کی توثیق کا تربیت یافتہ ماڈل دستیاب نہیں۔ اس تصویر میں پودا ثابت نہیں ہوا اور بیماری کی تشخیص بند ہے۔',
        'No face was detected, but the trained plant-validation model is unavailable. This image has not been confirmed as a plant, so disease diagnosis is disabled.',
      );
  String get validPlantImageMessage => t(
        'پودے کی تصویر کی توثیق ہوئی؛ بیماری کی تشخیص کا ماڈل موجود نہیں، اس لیے تشخیص بند ہے۔',
        'The plant image passed validation, but the disease model is missing; diagnosis remains disabled.',
      );
  String get uncertainDiagnosisMessage => t(
        'نتیجہ غیر یقینی ہے؛ کوئی بیماری ظاہر نہیں کی گئی۔',
        'The result is uncertain; no disease was reported.',
      );
  String get modelUnavailableMessage => t(
        'اس ایپ میں پودا، پتہ، فصل یا بیماری پہچاننے کے تربیت یافتہ ماڈل موجود نہیں۔ تصویر کی تشخیص بند ہے؛ کوئی بیماری یا علاج تجویز نہیں کیا جائے گا۔',
        'Plant, leaf, crop, and disease models are not installed. Photo diagnosis is disabled; no disease or treatment will be reported.',
      );
  String get scanCapabilityNotice => t(
        'چہرے کی جانچ صرف معلوم چہروں کو مسترد کرتی ہے؛ یہ پودا ثابت نہیں کرتی۔ تربیت یافتہ پودا/فصل/بیماری ماڈلز موجود نہیں، اس لیے اے آئی تشخیص بند ہے۔',
        'Face detection can reject detected faces but cannot prove an image contains a plant. Trained plant, crop, and disease models are missing, so AI diagnosis is disabled.',
      );
  String get modelVersionMismatchMessage => t(
        'ماڈل کا ورژن منظور شدہ ورژن سے مختلف ہے؛ نتیجہ نہیں دیا گیا۔',
        'The model version does not match the approved version; no result was produced.',
      );
  String get imagePickerUnavailableMessage => t(
        'کیمرہ یا گیلری نہیں کھل سکی۔ اجازتیں دیکھ کر دوبارہ کوشش کریں۔',
        'Could not open the camera or gallery. Check permissions and try again.',
      );
  String get imageReadFailedMessage => t(
        'تصویر پڑھی نہیں جا سکی۔ دوسری تصویر منتخب کر کے دوبارہ کوشش کریں۔',
        'The selected image could not be read. Choose another image and try again.',
      );
  String get detectionFailedMessage => t(
        'تصویر کی تشخیص مکمل نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
        'Photo diagnosis failed. Please try again.',
      );
  String get photoTipsTitle =>
      t('صاف تصویر کے لیے ہدایات', 'Tips for a Clear Photo');
  String get photoTipsBody => t(
        '• ایک پتے کو قدرتی روشنی میں واضح رکھیں\n• تصویر لیتے وقت کیمرہ ساکن رکھیں\n• دھندلی، بہت تاریک یا بہت روشن تصویر سے گریز کریں\n• تصویر کا معیار بیماری کی تشخیص نہیں ہے',
        '• Keep one leaf clearly visible in natural light\n• Hold the camera steady\n• Avoid blurry, very dark, or overexposed photos\n• Photo quality checks are not a disease diagnosis',
      );

  String detectionReasonMessage(String reason) {
    switch (reason) {
      case 'noImage':
        return t('پہلے تصویر منتخب کریں۔', 'Choose a photo first.');
      case 'invalidImage':
        return t('یہ تصویر پڑھی نہیں جا سکی۔ دوسری تصویر آزمائیں۔',
            'This image could not be decoded. Try another photo.');
      case 'insufficientResolution':
        return t('تصویر بہت چھوٹی ہے۔ زیادہ واضح/بڑی تصویر لیں۔',
            'The image is too small. Choose a higher-resolution photo.');
      case 'tooDark':
        return t('تصویر بہت تاریک ہے۔ بہتر روشنی میں دوبارہ لیں۔',
            'The photo is too dark. Retake it in better light.');
      case 'overexposed':
        return t('تصویر بہت زیادہ روشن ہے۔ روشنی کم کر کے دوبارہ لیں۔',
            'The photo is overexposed. Retake it with less glare.');
      case 'blurry':
        return t('تصویر دھندلی ہے۔ کیمرہ ساکن رکھ کر دوبارہ لیں۔',
            'The photo is blurry. Hold the camera steady and retake it.');
      case 'faceDetected':
        return faceRejectedMessage;
      case 'faceDetectorUnavailable':
        return faceValidationUnavailableMessage;
      case 'plantClassifierUnavailable':
        return plantValidationUnavailableMessage;
      case 'leafDetectorUnavailable':
        return t('پتے کی جگہ پہچاننے کا ماڈل موجود نہیں؛ تشخیص بند ہے۔',
            'Leaf localization model is missing; diagnosis is disabled.');
      case 'cropIdentifierUnavailable':
        return t('فصل پہچاننے کا ماڈل موجود نہیں؛ تشخیص بند ہے۔',
            'Crop identification model is missing; diagnosis is disabled.');
      case 'diseaseClassifierUnavailable':
        return t('بیماری پہچاننے کا ماڈل موجود نہیں؛ تشخیص بند ہے۔',
            'Disease classification model is missing; diagnosis is disabled.');
      case 'nonPlantImage':
        return t('تصویر میں پودا تصدیق نہیں ہو سکا؛ بیماری نہیں بتائی جائے گی۔',
            'A plant was not verified; no disease will be reported.');
      case 'leafNotFound':
        return t('تصویر میں واضح پتہ نہیں ملا۔ دوبارہ تصویر لیں۔',
            'A clear leaf was not found. Retake the photo.');
      case 'unsupportedCrop':
        return t('یہ فصل معاونت یافتہ نہیں؛ تشخیص نہیں کی گئی۔',
            'This crop is not supported; no diagnosis was made.');
      case 'cropUncertain':
        return t('فصل کی شناخت غیر یقینی ہے؛ تشخیص نہیں کی گئی۔',
            'Crop identification is uncertain; no diagnosis was made.');
      case 'lowConfidence':
        return t('نتیجہ غیر یقینی ہے؛ بیماری کی تشخیص نہیں کی گئی۔',
            'The result is uncertain; no disease diagnosis was made.');
      case 'unknownDisease':
        return t('بیماری کی شناخت معاونت یافتہ نہیں؛ تشخیص نہیں کی گئی۔',
            'The predicted disease is not supported; no diagnosis was made.');
      case 'modelVersionMismatch':
        return modelVersionMismatchMessage;
      default:
        return modelUnavailableMessage;
    }
  }

  // Result screen
  String get resultTitle => t('محفوظ شدہ اسکین ریکارڈ', 'Saved Scan Record');
  String get confidenceLabel => t('اے آئی اعتماد', 'Model Confidence');
  String get topPredictions =>
      t('دیگر ممکنہ امکانات', 'Top Class Probabilities');
  String get viewTreatmentBtn =>
      t('مکمل اردو علاج اور احتیاط دیکھیں', 'View Full Treatment Advisory');
  String get scanAnotherBtn => t('دوسرا پتہ اسکین کریں', 'Scan Another Leaf');
  String get savedOfflineNote => t(
        'ریکارڈ فون میں محفوظ کر لیا گیا ہے (انٹرنیٹ پر خودکار سنک ہو گا)',
        'Saved locally on device (queued for FastAPI sync when online)',
      );
  String get pdfReportBtn => t('PDF رپورٹ بنائیں', 'Generate PDF report');
  String get pdfPreparingMessage =>
      t('رپورٹ تیار کی جا رہی ہے...', 'Preparing your report...');
  String get pdfShareCancelled =>
      t('PDF شیئرنگ منسوخ کر دی گئی', 'PDF sharing was cancelled');
  String get pdfGenerationFailed => t(
        'PDF تیار نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
        'Could not create the PDF. Please try again.',
      );
  String get reportTitle => t('فصل کی تشخیصی رپورٹ', 'Crop Diagnosis Report');
  String get reportIdLabel => t('رپورٹ نمبر', 'Report ID');
  String get reportDateLabel => t('تاریخ', 'Date');
  String get cropLabel => t('فصل', 'Crop');
  String get diseaseLabel => t('تشخیص', 'Diagnosis');
  String get severityLabel => t('شدت', 'Severity');
  String get farmerLabel => t('کسان', 'Farmer');
  String get prescriptionHeading =>
      t('نسخہ / علاج کی ہدایات', 'Field care plan');
  String get analysisModeLabel => t('تشخیص کا طریقہ', 'Analysis mode');
  String get inferenceTimeLabel => t('تجزیے کا وقت', 'Analysis time');
  String get reportSourceLabel => t('ماہرین کی رہنمائی', 'Advisory source');
  String get imageSourceLabel => t('تصویر کا ماخذ', 'Image source');
  String get reportDisclaimer => t(
        'یہ ایپ فی الحال اے آئی بیماری کی تشخیص نہیں کرتی۔ علاج سے پہلے مقامی زرعی ماہر سے تصدیق کریں۔ کسی بھی زرعی دوا کو صرف اس کے رجسٹرڈ لیبل اور حفاظتی ہدایات کے مطابق استعمال کریں۔',
        'This app does not currently diagnose disease with AI. Consult a local agricultural professional before treatment. Use any registered crop-protection product strictly according to its label and safety instructions.',
      );

  // Advisory screen
  String get advisoryTitle => t('علاج اور زرعی مشورہ', 'Treatment Advisory');
  String get expertVerified =>
      t('زرعی ماہر سے تصدیق شدہ', 'Verified by Agricultural Expert');
  String get descriptionHeading => t('بیماری کا تعارف', 'Disease Overview');
  String get symptomsHeading => t('ظاہری علامات', 'Visible Symptoms');
  String get causesHeading => t('ممکنہ وجوہات', 'Possible Causes');
  String get managementHeading =>
      t('تدارک اور عملی اقدامات', 'Recommended Management');
  String get preventionHeading => t('بچاؤ کی تدابیر', 'Preventive Measures');
  String get pesticideHeading => t('ماہرانہ زرعی دوا (پیسٹیسائیڈ) رہنمائی',
      'Expert-Verified Pesticide Guidance');
  String get safetyHeading =>
      t('اہم حفاظتی انتباہ', 'Critical Safety Precautions');

  // History & Sync
  String get historyTitle => t('تشخیصی تاریخ', 'Detection History');
  String get syncNowBtn => t('ریکارڈ سنک کریں', 'Sync Pending Records');
  String get filterAll => t('تمام', 'All');
  String get filterNeedsAction => t('علاج درکار', 'Needs Care');
  String get filterHealthy => t('صحت مند', 'Healthy');
  String get syncedLabel => t('سنک شدہ', 'Synced');
  String get pendingSyncLabel => t('آف لائن محفوظ', 'Pending Sync');

  // Library
  String get libraryTitle =>
      t('آف لائن فصل و بیماری لائبریری', 'Offline Crop Disease Library');
  String get searchHint =>
      t('بیماری یا علامات تلاش کریں...', 'Search disease or symptoms...');

  // Profile / Settings
  String get profileTitle =>
      t('سیٹنگز اور ماڈل معلومات', 'Settings & System Info');
  String get languageLabel => t('ایپ کی زبان', 'App Language');
  String get offlineSimLabel =>
      t('آف لائن موڈ آزمائش', 'Simulate Offline Mode');
  String get offlineSimSub => t(
        'آف لائن رہنمائی آزمائیں؛ تصویر سے بیماری کی تشخیص فی الحال دستیاب نہیں',
        'Test offline guidance; photo-based disease diagnosis is unavailable',
      );
  String get aiEngineInfo => t(
        'اے آئی تشخیص: تربیت یافتہ ماڈلز شامل نہیں؛ فی الحال بند',
        'AI diagnosis: trained models are not installed; currently disabled',
      );
  String get serverUrlLabel =>
      t('محفوظ HTTPS سرور URL', 'Secure HTTPS Backend URL');
  String get serverUrlHttpsRequired => t(
        'صرف درست HTTPS سرور محفوظ کیا جا سکتا ہے',
        'Only a valid HTTPS server URL can be saved',
      );
  String get logoutBtn => t('اکاؤنٹ تبدیل کریں', 'Switch Farmer Account');
}
