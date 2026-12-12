import '../models/crop_models.dart';

/// Offline, expert-verified bilingual (Urdu & English) knowledge base
/// covering five target crops and their proposed disease classes.
class DiseaseKnowledgeBase {
  DiseaseKnowledgeBase._();

  static const List<DiseaseAdvisory> allDiseases = [
    // ==================== 1. COTTON (کپاس) ====================
    DiseaseAdvisory(
      id: 'cotton_healthy',
      crop: CropType.cotton,
      severity: DiseaseSeverity.healthy,
      nameEn: 'Healthy Cotton Leaf',
      nameUr: 'صحت مند کپاس کا پتہ',
      descriptionEn:
          'No visible symptoms of leaf curl, bacterial blight, or fungal spotting detected. The crop foliage looks vigorous and healthy.',
      descriptionUr:
          'پتے پر وائرس، بیکٹیریل جھلساؤ یا دھبوں کی کوئی علامت نہیں پائی گئی۔ کپاس کی فصل صحت مند اور تندرست ہے۔',
      symptomsEn: [
        'Uniform deep green leaf blade without curling',
        'No water-soaked lesions or brown necrotic rings',
        'Normal vein thickness on the underside of the leaf',
      ],
      symptomsUr: [
        'پتہ یکساں گہرے سبز رنگ کا اور سیدھا ہے',
        'پتے پر پانی بھرے دھبے یا بھورے نشانات نہیں ہیں',
        'پتے کی نچلی رگیں نارمل ہیں اور مڑی ہوئی نہیں ہیں',
      ],
      causesEn: [
        'Balanced irrigation, timely nutrition, and effective pest monitoring',
      ],
      causesUr: [
        'متوازن آبپاشی، مناسب کھاد اور کیڑوں کی بروقت نگرانی',
      ],
      managementEn: [
        'Continue weekly field scouting for whitefly and sucking pests.',
        'Maintain balanced nitrogen and potash fertilization.',
      ],
      managementUr: [
        'سفید مکھی اور رس چوسنے والے کیڑوں کے لیے ہفتہ وار معائنہ جاری رکھیں۔',
        'نائٹروجن اور پوٹاش کھاد کا متوازن استعمال برقرار رکھیں۔',
      ],
      preventionEn: [
        'Keep field bunds weed-free to prevent whitefly shelter.',
        'Avoid over-irrigation during humid spells.',
      ],
      preventionUr: [
        'کھیت کی منڈیروں سے جڑی بوٹیاں صاف رکھیں تاکہ سفید مکھی پناہ نہ لے۔',
        'نمی والے موسم میں ضرورت سے زیادہ آبپاشی سے گریز کریں۔',
      ],
      pesticideGuidanceEn:
          'No pesticide spray is needed right now. Avoid unnecessary preventive chemical sprays so beneficial insects survive.',
      pesticideGuidanceUr:
          'اس وقت کسی کیڑے مار یا پھپھوندی کش اسپرے کی ضرورت نہیں ہے۔ غیر ضروری اسپرے سے گریز کریں تاکہ دوست کیڑے محفوظ رہیں۔',
      safetyPrecautionsEn:
          'Inspect plants early morning when pests are easier to spot before deciding on any intervention.',
      safetyPrecautionsUr:
          'کسی بھی دوا کے فیصلے سے پہلے صبح سویرے فصل کا بغور معائنہ کریں۔',
    ),
    DiseaseAdvisory(
      id: 'cotton_leaf_curl_disease',
      crop: CropType.cotton,
      severity: DiseaseSeverity.severe,
      nameEn: 'Cotton Leaf Curl Disease (CLCuD)',
      nameUr: 'کپاس کا پتہ مروڑ وائرس (CLCuD)',
      descriptionEn:
          'A severe viral disease transmitted by the cotton whitefly (Bemisia tabaci) in Pakistan, causing upward or downward curling, vein thickening, and stunted growth.',
      descriptionUr:
          'پاکستان میں کپاس کی ایک شدید وائرل بیماری جو سفید مکھی کے ذریعے پھیلتی ہے۔ اس سے پتے مڑ جاتے ہیں، رگیں موٹی ہو جاتی ہیں اور پودے کی بڑھوتری رک جاتی ہے۔',
      symptomsEn: [
        'Upward or downward cupping and curling of young leaves',
        'Darkened, swollen veins visible on the leaf underside',
        'Small leaf-like outgrowths (enations) under severe infection',
        'Stunted plant height and reduced boll formation',
      ],
      symptomsUr: [
        'نئے پتوں کا اوپر یا نیچے کی طرف مڑنا اور پیالہ نما ہونا',
        'پتے کی نچلی جانب رگوں کا موٹا اور گہرا سبز ہونا',
        'شدید حملے میں پتے کے نیچے چھوٹے پتے نما ابھار بننا',
        'پودے کا قد چھوٹا رہ جانا اور ٹینڈوں کی تعداد کم ہونا',
      ],
      causesEn: [
        'Begomovirus complex spread rapidly by whitefly vectors',
        'Susceptible cotton varieties and late sowing',
        'Alternative weed hosts around cotton fields',
      ],
      causesUr: [
        'سفید مکھی کے ذریعے پھیلنے والا بیگومو وائرس',
        'کمزور اقسام کی کاشت اور تاخیر سے بوائی',
        'کھیت کے اطراف موجود جڑی بوٹیاں جو وائرس کا گھر بنتی ہیں',
      ],
      managementEn: [
        'Remove and safely destroy severely stunted early-infected plants to limit spread.',
        'Control whitefly populations at the economic threshold level (ETL).',
        'Apply balanced potash and foliar micronutrients to support plant vigor.',
      ],
      managementUr: [
        'ابتدائی مرحلے میں شدید متاثرہ پودوں کو اکھاڑ کر تلف کریں تاکہ وائرس نہ پھیلے۔',
        'سفید مکھی کو معاشی نقصان کی حد (ETL) سے پہلے کنٹرول کریں۔',
        'پودے کی قوت مدافعت بڑھانے کے لیے پوٹاش اور مائیکرو نیوٹرینٹس استعمال کریں۔',
      ],
      preventionEn: [
        'Sow CLCuD-tolerant cotton varieties recommended by Punjab/Sindh Agriculture Departments.',
        'Complete sowing within the recommended planting window.',
        'Eliminate weeds (e.g., kanghi booti) near field borders.',
      ],
      preventionUr: [
        'محکمہ زراعت کی منظور شدہ وائرس برداشت کرنے والی اقسام کاشت کریں۔',
        'کپاس کی کاشت مقررہ وقت کے اندر مکمل کریں۔',
        'کھیت کے کناروں سے کنگھی بوٹی اور دیگر میزبان جڑی بوٹیاں صاف رکھیں۔',
      ],
      pesticideGuidanceEn:
          'Direct sprays do not cure the virus itself. Manage the whitefly vector using agriculture-department-registered selective insecticides (e.g., pyriproxyfen or spirotetramat) strictly per label dose and ETL.',
      pesticideGuidanceUr:
          'وائرس براہِ راست کسی دوا سے ختم نہیں ہوتا، اس لیے سفید مکھی کے تدارک کے لیے محکمہ زراعت کی تجویز کردہ اور رجسٹرڈ دوائیں (جیسے پائری پروکسی فین یا اسپیروٹیٹرامیٹ) لیبل ہدایات کے مطابق استعمال کریں۔',
      safetyPrecautionsEn:
          'Wear gloves, mask, and protective eyewear while spraying. Do not mix unverified chemicals or exceed label dosage.',
      safetyPrecautionsUr:
          'اسپرے کے دوران دستانے، ماسک اور حفاظتی چشمہ ضرور پہنیں۔ غیر تصدیق شدہ دوائیں آپس میں ہرگز نہ ملائیں اور مقررہ مقدار سے تجاوز نہ کریں۔',
    ),
    DiseaseAdvisory(
      id: 'cotton_bacterial_blight',
      crop: CropType.cotton,
      severity: DiseaseSeverity.moderate,
      nameEn: 'Cotton Bacterial Blight',
      nameUr: 'کپاس کا بیکٹیریل جھلساؤ',
      descriptionEn:
          'Caused by Xanthomonas citri pv. malvacearum, producing angular water-soaked spots bounded by leaf veins that turn dark brown or black.',
      descriptionUr:
          'یہ بیماری ایک بیکٹیریا کی وجہ سے ہوتی ہے جس سے پتوں کی رگوں کے درمیان کونوں والے پانی بھرے دھبے بنتے ہیں جو بعد میں گہرے بھورے یا سیاہ ہو جاتے ہیں۔',
      symptomsEn: [
        'Angular, water-soaked spots on leaves that turn dark brown/black',
        'Blackening along major leaf veins ("black arm" on stems)',
        'Premature defoliation and sunken spots on bolls',
      ],
      symptomsUr: [
        'پتوں پر کونوں والے پانی بھرے دھبے جو بعد میں سیاہ یا گہرے بھورے ہو جائیں',
        'بڑی رگوں اور ٹہنیوں پر سیاہ لکیریں پڑنا',
        'متاثرہ پتوں کا وقت سے پہلے گرنا اور ٹینڈوں پر گہرے داغ',
      ],
      causesEn: [
        'Infected seed or crop debris from the previous season',
        'Rain splashes, wind-driven moisture, and overhead humidity',
      ],
      causesUr: [
        'بیماری زدہ بیج یا پچھلی فصل کی باقیات',
        'بارش کے چھینٹے، تیز ہوا اور زیادہ نمی',
      ],
      managementEn: [
        'Avoid walking or working in the field when leaves are wet to stop bacterial spread.',
        'Remove severely affected lower leaves where practical and improve airflow.',
      ],
      managementUr: [
        'گیلی فصل میں چلنے یا کام کرنے سے گریز کریں تاکہ بیکٹیریا دوسرے پودوں تک نہ پھیلے۔',
        'کھیت میں ہوا کے گزر کو بہتر بنائیں اور شدید متاثرہ نچلے پتے تلف کریں۔',
      ],
      preventionEn: [
        'Use acid-delinted, certified disease-free seed.',
        'Follow crop rotation and plow down old cotton stalks after harvest.',
      ],
      preventionUr: [
        'ہمیشہ تصدیق شدہ اور بیماری سے پاک بیج استعمال کریں۔',
        'فصلوں کا ادل بدل کریں اور کٹائی کے بعد پرانے مڈھ زمین میں دبا دیں۔',
      ],
      pesticideGuidanceEn:
          'Consult a local agricultural officer before applying registered copper-based bactericides (such as copper oxychloride) per registered crop label.',
      pesticideGuidanceUr:
          'کاپر پر مبنی رجسٹرڈ جراثیم کش دوا (مثلاً کاپر آکسی کلورائیڈ) استعمال کرنے سے پہلے مقامی زرعی افسر سے مشورہ کریں اور بوتل پر درج مقدار کی پابندی کریں۔',
      safetyPrecautionsEn:
          'Wash hands and equipment thoroughly after handling infected plants or sprays. Keep children and livestock away from freshly treated plots.',
      safetyPrecautionsUr:
          'متاثرہ پودوں یا دوا کے استعمال کے بعد ہاتھ اور آلات اچھی طرح دھوئیں۔ تازہ اسپرے شدہ کھیت سے بچوں اور مویشیوں کو دور رکھیں۔',
    ),
    DiseaseAdvisory(
      id: 'cotton_alternaria_leaf_spot',
      crop: CropType.cotton,
      severity: DiseaseSeverity.early,
      nameEn: 'Cotton Alternaria Leaf Spot',
      nameUr: 'کپاس کے پتوں کا الٹرنیریا دھبہ',
      descriptionEn:
          'A fungal disease causing circular brown lesions with concentric rings, often appearing on stressed or nutrient-deficient cotton plants.',
      descriptionUr:
          'ایک پھپھوندی کی بیماری جو پتوں پر گول بھورے دھبے بناتی ہے جن کے اندر ہدف نما دائرے ہوتے ہیں۔ یہ عموماً کمزور یا غذائی کمی کے شکار پودوں پر زیادہ حملہ کرتی ہے۔',
      symptomsEn: [
        'Small brown circular spots expanding with concentric target rings',
        'Yellow halo surrounding older lesions',
        'Shot-hole appearance when dry center tissue drops out',
      ],
      symptomsUr: [
        'چھوٹے گول بھورے دھبے جن میں دائرے دار نشانات نظر آتے ہیں',
        'پرانے دھبوں کے گرد ہلکا پیلا ہالہ بننا',
        'دھبے کا درمیانی حصہ سوکھ کر گرنے سے سوراخ بن جانا',
      ],
      causesEn: [
        'Alternaria macrospora / alternata fungus in warm humid weather',
        'Potassium deficiency and moisture stress',
      ],
      causesUr: [
        'گرم اور مرطوب موسم میں الٹرنیریا پھپھوندی کا پھیلاؤ',
        'پوٹاش کی کمی اور پانی کا دباؤ',
      ],
      managementEn: [
        'Correct potassium and nitrogen imbalances immediately.',
        'Avoid water stress and ensure proper drainage after heavy rain.',
      ],
      managementUr: [
        'پوٹاش اور نائٹروجن کی کمی فوری پوری کریں تاکہ پودا مضبوط ہو۔',
        'پانی کی کمی یا کھیت میں پانی کھڑا ہونے سے بچائیں۔',
      ],
      preventionEn: [
        'Destroy infected crop residue after harvest.',
        'Maintain proper plant spacing for canopy ventilation.',
      ],
      preventionUr: [
        'فصل کی کٹائی کے بعد بیمار پودوں کی باقیات تلف کریں۔',
        'پودوں کے درمیان مناسب فاصلہ رکھیں تاکہ ہوا کا گزر رہے۔',
      ],
      pesticideGuidanceEn:
          'If lesion spread threatens upper canopy bolls, use a registered broad-spectrum fungicide (e.g., azoxystrobin or mancozeb) strictly following label rate and pre-harvest interval.',
      pesticideGuidanceUr:
          'اگر دھبے اوپری پتوں تک پھیل رہے ہوں تو زرعی ماہر کے مشورے سے رجسٹرڈ پھپھوندی کش دوا (مثلاً مینکوزیب یا ایزوکسی اسٹروبن) لیبل ہدایات کے مطابق اسپرے کریں۔',
      safetyPrecautionsEn:
          'Avoid spraying during high wind or peak midday heat. Store pesticides locked and away from food and feed.',
      safetyPrecautionsUr:
          'تیز ہوا یا سخت دوپہر کی دھوپ میں اسپرے نہ کریں۔ زرعی ادویات کو خوراک اور چارے سے دور محفوظ جگہ پر بند رکھیں۔',
    ),

    // ==================== 2. WHEAT (گندم) ====================
    DiseaseAdvisory(
      id: 'wheat_healthy',
      crop: CropType.wheat,
      severity: DiseaseSeverity.healthy,
      nameEn: 'Healthy Wheat Leaf',
      nameUr: 'صحت مند گندم کا پتہ',
      descriptionEn:
          'Wheat leaf tissue appears vibrant green with no rust pustules, powdery white patches, or blotch lesions.',
      descriptionUr:
          'گندم کا پتہ تندرست اور سرسبز ہے؛ اس پر کنگی (رسٹ)، سفید سفوف یا جھلساؤ کی کوئی علامت موجود نہیں۔',
      symptomsEn: [
        'Clean green leaf surface with intact tips',
        'No orange/yellow rust stripes or powdery coating',
      ],
      symptomsUr: [
        'پتہ صاف سبز رنگ کا ہے اور نوکیں سلامت ہیں',
        'پتے پر نارنجی، پیلی کنگی یا سفید پاؤڈر جیسا مادہ نہیں ہے',
      ],
      causesEn: [
        'Disease-resistant variety and timely sowing with balanced nutrients',
      ],
      causesUr: [
        'قوتِ مدافعت والی قسم کی کاشت اور متوازن کھاد و آبپاشی',
      ],
      managementEn: [
        'Continue monitoring flag leaves during February–March when rust risk rises.',
      ],
      managementUr: [
        'فروری اور مارچ کے مہینوں میں جھنڈا پتہ (Flag Leaf) کا باقاعدہ معائنہ جاری رکھیں۔',
      ],
      preventionEn: [
        'Follow recommended irrigation intervals at crown root initiation and booting stages.',
      ],
      preventionUr: [
        'پہلی آبپاشی (تاج جڑ بننے) اور گوبھ کے مرحلے پر وقت پر پانی دیں۔',
      ],
      pesticideGuidanceEn:
          'No chemical treatment required. Keep monitoring neighboring fields for rust spores.',
      pesticideGuidanceUr:
          'کسی اسپرے کی ضرورت نہیں ہے۔ صرف قریبی کھیتوں میں کنگی کی علامات پر نظر رکھیں۔',
      safetyPrecautionsEn:
          'Never apply preventive fungicides unnecessarily; rely on weekly scouting.',
      safetyPrecautionsUr:
          'بغیر علامات کے غیر ضروری پھپھوندی کش ادویات کا استعمال ہرگز نہ کریں۔',
    ),
    DiseaseAdvisory(
      id: 'wheat_rust',
      crop: CropType.wheat,
      severity: DiseaseSeverity.severe,
      nameEn: 'Wheat Rust (Yellow / Leaf Rust)',
      nameUr: 'گندم کی کنگی (پیلیا / بھورا رسٹ)',
      descriptionEn:
          'One of Pakistan’s highest-risk wheat diseases, appearing as yellow-orange stripes or orange-brown dusty pustules that quickly reduce grain weight.',
      descriptionUr:
          'پاکستان میں گندم کی سب سے خطرناک بیماریوں میں سے ایک، جس میں پتوں پر پیلے یا نارنجی رنگ کی لکیریں اور زنگ آلود پاؤڈر بنتا ہے اور دانہ کمزور رہ جاتا ہے۔',
      symptomsEn: [
        'Yellow-orange pustules arranged in narrow stripes (yellow rust) or scattered orange dots (leaf rust)',
        'Rusty orange powder rubs off on fingers when touched',
        'Rapid drying of flag leaves during cool, moist weather',
      ],
      symptomsUr: [
        'پتوں پر پیلے یا نارنجی رنگ کے زنگ آلود دانوں کی لمبی قطاریں یا بکھرے ہوئے دھبے',
        'ہاتھ لگانے پر انگلیوں پر نارنجی یا پیلا زنگ لگنا',
        'ٹھنڈے اور مرطوب موسم میں جھنڈے پتے کا تیزی سے سوکھ جانا',
      ],
      causesEn: [
        'Puccinia fungi carried long distances by wind',
        'Cool temperatures (10–20°C) with morning dew or rain',
        'Excessive nitrogen fertilizer creating dense humid foliage',
      ],
      causesUr: [
        'ہوا کے ذریعے دور دور تک پھیلنے والی پکسینیا پھپھوندی',
        'ٹھنڈا موسم، صبح کی شبنم اور بارشیں',
        'نائٹروجن کھاد کا ضرورت سے زیادہ استعمال',
      ],
      managementEn: [
        'Act immediately if rust reaches the flag leaf before grain filling completes.',
        'Treat affected hotspots early to stop wind-borne spread across the field.',
      ],
      managementUr: [
        'اگر کنگی جھنڈے پتے تک پہنچ جائے تو دانہ بننے کے مرحلے کو بچانے کے لیے فوری اقدام کریں۔',
        'متاثرہ حصوں کا ابتدائی علاج کریں تاکہ ہوا سے پورا کھیت متاثر نہ ہو۔',
      ],
      preventionEn: [
        'Plant certified rust-resistant wheat varieties approved for your zone.',
        'Avoid excessive urea application and sow on recommended dates.',
      ],
      preventionUr: [
        'اپنے علاقے کے لیے منظور شدہ کنگی سے محفوظ گندم کی اقسام کاشت کریں۔',
        'یوریا کھاد متوازن مقدار میں ڈالیں اور بروقت بوائی کریں۔',
      ],
      pesticideGuidanceEn:
          'Apply an agriculture-extension-recommended triazole/strobilurin fungicide (e.g., propiconazole or tebuconazole) strictly at registered label dosage when threshold is crossed.',
      pesticideGuidanceUr:
          'محکمہ زراعت کی تجویز کردہ رجسٹرڈ پھپھوندی کش دوا (مثلاً پروپیکونازول یا ٹیبوکونازول) بیماری کی حد پار ہونے پر بوتل کی ہدایات کے عین مطابق اسپرے کریں۔',
      safetyPrecautionsEn:
          'Observe the pre-harvest interval (PHI) strictly before harvesting grain. Wear PPE including mask and long sleeves.',
      safetyPrecautionsUr:
          'کٹائی سے پہلے دوا کے انتظار کی مدت (PHI) کی سختی سے پابندی کریں۔ اسپرے کے وقت ماسک اور پورے بازو کے کپڑے پہنیں۔',
    ),
    DiseaseAdvisory(
      id: 'wheat_powdery_mildew',
      crop: CropType.wheat,
      severity: DiseaseSeverity.early,
      nameEn: 'Wheat Powdery Mildew',
      nameUr: 'گندم کا سفوفی پھپھوندا (پاؤڈری ملڈیو)',
      descriptionEn:
          'Fungal infection creating white to gray flour-like patches on upper leaf surfaces, especially in shaded, dense, cool-humid wheat stands.',
      descriptionUr:
          'ایک پھپھوندی کی بیماری جو گھنی اور سایہ دار گندم کے پتوں پر سفید یا سرمئی آٹے جیسی تہہ بنا دیتی ہے۔',
      symptomsEn: [
        'White powdery spots on upper leaf surface and sheaths',
        'Patches turn dull gray-brown with tiny black specks later',
        'Yellowing beneath heavily coated leaf patches',
      ],
      symptomsUr: [
        'پتوں کی اوپری سطح پر سفید پاؤڈر یا آٹے جیسے دھبے',
        'بعد میں دھبوں کا سرمئی بھورا ہونا اور ان میں باریک سیاہ نقطے بننا',
        'سفید تہہ کے نیچے پتے کا پیلا پڑنا',
      ],
      causesEn: [
        'Blumeria graminis fungus thriving in high humidity and dense canopies',
        'Excess nitrogen fertilization',
      ],
      causesUr: [
        'زیادہ نمی اور گھنی فصل میں بلومیریا پھپھوندی کا پھیلاؤ',
        'نائٹروجن کھاد کی زیادتی',
      ],
      managementEn: [
        'Monitor upper leaves; mild lower-leaf infection often stabilizes as temperatures warm.',
        'Avoid extra nitrogen top-dressing in affected plots.',
      ],
      managementUr: [
        'اوپری پتوں کی نگرانی کریں؛ موسم گرم ہونے پر نچلے پتوں کا ہلکا حملہ خود رک جاتا ہے۔',
        'متاثرہ کھیت میں مزید نائٹروجن کھاد نہ ڈالیں۔',
      ],
      preventionEn: [
        'Use recommended seed rate to prevent overly dense stands.',
        'Grow tolerant wheat cultivars.',
      ],
      preventionUr: [
        'بیج کی مقررہ شرح استعمال کریں تاکہ فصل بہت زیادہ گھنی نہ ہو۔',
        'قوتِ مدافعت رکھنے والی اقسام کاشت کریں۔',
      ],
      pesticideGuidanceEn:
          'Only if spreading rapidly onto the flag leaf, consult your local agri-extension officer for a registered sulfur or triazole fungicide at label rate.',
      pesticideGuidanceUr:
          'صرف اس صورت میں جب بیماری تیزی سے جھنڈے پتے پر پھیلے، مقامی زرعی ماہر کے مشورے سے رجسٹرڈ سلفر یا ٹرائیازول پھپھوندی کش دوا استعمال کریں۔',
      safetyPrecautionsEn:
          'Do not apply sulfur sprays when daytime temperatures exceed 32°C to prevent leaf scorching.',
      safetyPrecautionsUr:
          'اگر دن کا درجہ حرارت 32 ڈگری سینٹی گریڈ سے زیادہ ہو تو سلفر کا اسپرے نہ کریں ورنہ پتے جھلس سکتے ہیں۔',
    ),
    DiseaseAdvisory(
      id: 'wheat_septoria_leaf_blotch',
      crop: CropType.wheat,
      severity: DiseaseSeverity.moderate,
      nameEn: 'Septoria Leaf Blotch',
      nameUr: 'گندم کے پتوں کا سیپٹوریا جھلساؤ',
      descriptionEn:
          'Rain-splashed fungal blotches that begin on lower leaves as irregular tan-brown lesions speckled with tiny black fruiting bodies.',
      descriptionUr:
          'بارش کے چھینٹوں سے پھیلنے والی پھپھوندی جو نچلے پتوں پر بھورے بے ترتیب دھبے بناتی ہے جن کے اندر باریک سیاہ نقطے دکھائی دیتے ہیں۔',
      symptomsEn: [
        'Irregular yellow-to-tan blotches starting on lower leaves',
        'Tiny black pepper-like dots (pycnidia) inside dead brown lesions',
        'Leaves wither upward during prolonged wet weather',
      ],
      symptomsUr: [
        'نچلے پتوں پر بے ترتیب پیلے اور ہلکے بھورے دھبے',
        'سوکھے ہوئے دھبوں کے اندر کالی مرچ جیسے باریک سیاہ نقطے',
        'مسلسل نمی میں پتوں کا نیچے سے اوپر کی طرف سوکھنا',
      ],
      causesEn: [
        'Zymoseptoria tritici surviving on wheat stubble',
        'Frequent spring rains splashing spores upward',
      ],
      causesUr: [
        'پرانے بھوسے اور مڈھوں میں زندہ رہنے والی پھپھوندی',
        'بہار کی بارشوں کے چھینٹوں سے جراثیم کا اوپری پتوں تک پہنچنا',
      ],
      managementEn: [
        'Assess flag leaf and second leaf health after prolonged rainy spells.',
        'Avoid excessive irrigation while foliage remains wet.',
      ],
      managementUr: [
        'بارشوں کے بعد جھنڈے پتے اور اس کے نیچے والے پتے کا خاص معائنہ کریں۔',
        'نمی والے دنوں میں غیر ضروری آبپاشی سے گریز کریں۔',
      ],
      preventionEn: [
        'Rotate wheat with non-cereal crops and manage infected stubble.',
        'Choose varieties with good Septoria tolerance.',
      ],
      preventionUr: [
        'گندم کے بعد غیر اناجی فصل کاشت کر کے فصلوں کا ادل بدل کریں۔',
        'بیماری برداشت کرنے والی اقسام منتخب کریں۔',
      ],
      pesticideGuidanceEn:
          'If upper canopy leaves show expanding blotches during booting to heading, use a registered fungicide recommended by local agricultural extension staff.',
      pesticideGuidanceUr:
          'اگر گوبھ سے سٹہ نکلنے کے دوران اوپری پتوں پر دھبے پھیلیں تو مقامی محکمہ زراعت کی تجویز کردہ رجسٹرڈ پھپھوندی کش دوا استعمال کریں۔',
      safetyPrecautionsEn:
          'Follow label waiting periods before harvest and dispose of empty containers safely without burning or dumping in canals.',
      safetyPrecautionsUr:
          'کٹائی سے پہلے مقررہ مدت پوری کریں اور خالی ڈبوں کو نہروں یا کھیت میں پھینکنے کے بجائے محفوظ طریقے سے تلف کریں۔',
    ),

    // ==================== 3. SUGARCANE (گنا) ====================
    DiseaseAdvisory(
      id: 'sugarcane_healthy',
      crop: CropType.sugarcane,
      severity: DiseaseSeverity.healthy,
      nameEn: 'Healthy Sugarcane Leaf',
      nameUr: 'صحت مند گنے کا پتہ',
      descriptionEn:
          'Sugarcane foliage shows clean green blades without midrib reddening, smut whips, or rust pustules.',
      descriptionUr:
          'گنے کا پتہ مکمل طور پر صحت مند اور سبز ہے؛ درمیانی رگ میں سرخی، کانیاری یا کنگی کی کوئی علامت نہیں ہے۔',
      symptomsEn: [
        'Rich green leaf blade and clean white/pale-green midrib',
        'No reddish discoloration or black whip structures',
      ],
      symptomsUr: [
        'گہرا سبز پتہ اور صاف درمیانی رگ',
        'پتے پر سرخی مائل دھبے یا سیاہ چابک نما شاخ موجود نہیں',
      ],
      causesEn: [
        'Healthy seed setts and balanced field drainage',
      ],
      causesUr: [
        'صحت مند بیج (گنے کی پوریاں) اور کھیت میں پانی کا بہتر نکاس',
      ],
      managementEn: [
        'Keep inspecting clumps periodically, especially in ratoon (مونڈھی) crops.',
      ],
      managementUr: [
        'خصوصاً مونڈھی فصل میں گنے کے جھنڈوں کا باقاعدہ معائنہ جاری رکھیں۔',
      ],
      preventionEn: [
        'Avoid waterlogging and maintain weed-free rows.',
      ],
      preventionUr: [
        'کھیت میں پانی کھڑا نہ ہونے دیں اور قطاروں کو جڑی بوٹیوں سے صاف رکھیں۔',
      ],
      pesticideGuidanceEn:
          'No chemical treatment needed. Continue balanced nutrition and earthing up.',
      pesticideGuidanceUr:
          'کسی دوا کی ضرورت نہیں۔ متوازن کھاد اور مٹی چڑھانے کا عمل جاری رکھیں۔',
      safetyPrecautionsEn:
          'Always sanitize cutting knives when moving between seed plots.',
      safetyPrecautionsUr:
          'بیج کاٹنے والے آلات کو ایک کھیت سے دوسرے کھیت میں لے جانے سے پہلے صاف کریں۔',
    ),
    DiseaseAdvisory(
      id: 'sugarcane_red_rot',
      crop: CropType.sugarcane,
      severity: DiseaseSeverity.severe,
      nameEn: 'Sugarcane Red Rot',
      nameUr: 'گنے کا سرخ سڑن (ریڈ راٹ)',
      descriptionEn:
          'Known as the "cancer of sugarcane" in Pakistan; causes yellowing/drooping of upper leaves, reddish midrib lesions, and internal red stalk rot with a sour alcoholic odor.',
      descriptionUr:
          'پاکستان میں اسے گنے کا کینسر کہا جاتا ہے۔ اس سے اوپر کے پتے پیلے ہو کر لٹک جاتے ہیں، درمیانی رگ سرخ ہوتی ہے اور گنے کے اندر سرخ رنگت کے ساتھ کھٹی بو آتی ہے۔',
      symptomsEn: [
        'Third or fourth leaf from the top yellows and dries along margins',
        'Dark red lesions along the leaf midrib',
        'Split cane shows red internal tissue interrupted by white transverse bands and sour smell',
      ],
      symptomsUr: [
        'اوپر سے تیسرے یا چوتھے پتے کا کناروں سے پیلا ہو کر سوکھنا',
        'پتے کی درمیانی رگ پر گہرے سرخ دھبے بننا',
        'گنے کو چیرنے پر اندر سے سرخ گودا، سفید آڑی دھاریاں اور کھٹی بو آنا',
      ],
      causesEn: [
        'Colletotrichum falcatum fungus spread via infected seed setts and irrigation water',
        'Waterlogging and continuous ratoon cropping of susceptible varieties',
      ],
      causesUr: [
        'متاثرہ بیج اور آبپاشی کے پانی سے پھیلنے والی پھپھوندی',
        'کھیت میں پانی کا کھڑا رہنا اور متاثرہ فصل کی بار بار مونڈھی رکھنا',
      ],
      managementEn: [
        'Uproot and burn/destroy entire infected clumps immediately; do not throw them in water channels.',
        'Do not keep ratoon crop from a Red Rot-infected field.',
        'Avoid moving irrigation water from infected fields to healthy plots.',
      ],
      managementUr: [
        'متاثرہ پورے جھنڈے کو جڑ سمیت اکھاڑ کر جلا دیں؛ کھالوں یا کھیت کے کنارے ہرگز نہ پھینکیں۔',
        'ریڈ راٹ سے متاثرہ کھیت کی مونڈھی فصل بالکل نہ رکھیں۔',
        'بیمار کھیت کا پانی صحت مند کھیت میں داخل نہ ہونے دیں۔',
      ],
      preventionEn: [
        'Select seed setts strictly from healthy, certified nursery plots.',
        'Rotate with non-host crops (e.g., pulses or green manure) for 1–2 seasons.',
      ],
      preventionUr: [
        'بیج ہمیشہ صحت مند اور تصدیق شدہ نرسری سے لیں۔',
        'متاثرہ کھیت میں 1 سے 2 سال تک گنے کے بجائے دوسری فصل کاشت کریں۔',
      ],
      pesticideGuidanceEn:
          'Standing crop sprays cannot cure internal stalk rot. Focus on roguing diseased clumps and treating healthy seed setts prior to planting with a registered fungicide (such as thiophanate-methyl) per agricultural guidelines.',
      pesticideGuidanceUr:
          'کھڑی فصل پر اسپرے گنے کے اندرونی سڑن کو ختم نہیں کر سکتا۔ بیمار پودے تلف کریں اور نئی کاشت سے پہلے صحت مند بیج کو رجسٹرڈ پھپھوندی کش دوا (جیسے تھائیوفینیٹ میتھائل) کے محلول میں ڈبو کر لگائیں۔',
      safetyPrecautionsEn:
          'Use waterproof gloves when dipping seed setts in fungicide solution and dispose of leftover dip safely away from wells and canals.',
      safetyPrecautionsUr:
          'بیج کو دوا میں ڈبوتے وقت واٹر پروف دستانے پہنیں اور بچا ہوا محلول کنوؤں یا نہروں سے دور محفوظ طریقے سے تلف کریں۔',
    ),
    DiseaseAdvisory(
      id: 'sugarcane_smut',
      crop: CropType.sugarcane,
      severity: DiseaseSeverity.severe,
      nameEn: 'Sugarcane Smut',
      nameUr: 'گنے کی کانیاری (سمٹ)',
      descriptionEn:
          'Fungal disease producing a characteristic long black whip-like structure from the growing tip, causing grassy tillers and severe yield drop.',
      descriptionUr:
          'ایک پھپھوندی کی بیماری جس میں گنے کی چوٹی سے لمبا سیاہ چابک نما ابھار نکلتا ہے اور پودے میں گھاس جیسی پتلی شاخیں بن جاتی ہیں۔',
      symptomsEn: [
        'Long, curved, black whip-like shoot emerging from the central spindle',
        'Thin, grassy tillers with narrow leaves',
        'Silver-white membrane covering the black spore whip before rupturing',
      ],
      symptomsUr: [
        'پودے کے درمیان سے لمبا، مڑا ہوا سیاہ چابک نما شگوفہ نکلنا',
        'پتلی اور گھاس جیسی کمزور شاخیں نکلنا',
        'کالے سفوف کے پھٹنے سے پہلے چابک پر ہلکی چاندی جیسی جھلی کا ہونا',
      ],
      causesEn: [
        'Sporisorium scitamineum spread by wind-borne black spores and infected setts',
        'Warm dry conditions and neglected ratoon fields',
      ],
      causesUr: [
        'ہوا میں اڑنے والے کالے جراثیم اور بیمار بیج کا استعمال',
        'گرم خشک موسم اور پرانی مونڈھی فصل',
      ],
      managementEn: [
        'Carefully cover the black whip with a cloth/plastic bag before cutting so spores do not scatter.',
        'Uproot the whole diseased stool and burn it away from the field.',
      ],
      managementUr: [
        'سیاہ چابک کاٹنے سے پہلے اس پر کپڑا یا تھیلی چڑھا دیں تاکہ کالا سفوف ہوا میں نہ اڑے۔',
        'متاثرہ پورا جھنڈا اکھاڑ کر کھیت سے دور جلا دیں۔',
      ],
      preventionEn: [
        'Use hot-water-treated or certified smut-free seed setts.',
        'Adopt smut-resistant sugarcane varieties.',
      ],
      preventionUr: [
        'گرم پانی سے علاج شدہ یا کانیاری سے پاک بیج استعمال کریں۔',
        'کانیاری کے خلاف قوتِ مدافعت والی اقسام کاشت کریں۔',
      ],
      pesticideGuidanceEn:
          'No foliar spray eradicates systemic smut inside infected stools. Treat healthy planting setts before sowing with an approved systemic fungicide per extension recommendation.',
      pesticideGuidanceUr:
          'کھڑی فصل پر اسپرے کانیاری کا مستقل علاج نہیں ہے۔ نئی بوائی کے لیے بیج کو ماہرین کی ہدایت کے مطابق منظور شدہ سسٹمک پھپھوندی کش دوا سے ٹریٹ کریں۔',
      safetyPrecautionsEn:
          'Wear a dust mask when removing smut whips to avoid inhaling fungal spores.',
      safetyPrecautionsUr:
          'کانیاری کے متاثرہ پودے تلف کرتے وقت ماسک پہنیں تاکہ جراثیم سانس کے ذریعے اندر نہ جائیں۔',
    ),
    DiseaseAdvisory(
      id: 'sugarcane_rust',
      crop: CropType.sugarcane,
      severity: DiseaseSeverity.moderate,
      nameEn: 'Sugarcane Rust',
      nameUr: 'گنے کی کنگی (رسٹ)',
      descriptionEn:
          'Causes elongated orange-brown pustules on sugarcane leaves, reducing photosynthesis and cane sugar recovery during humid periods.',
      descriptionUr:
          'گنے کے پتوں پر نارنجی بھورے رنگ کے لمبوترے ابھار بن جاتے ہیں جو خوراک بنانے کا عمل کم کر کے مٹھاس اور پیداوار گھٹا دیتے ہیں۔',
      symptomsEn: [
        'Tiny yellow flecks elongating into orange-brown pustules',
        'Dusty rust spores mostly on the underside of leaves',
        'Premature leaf tip drying in susceptible varieties',
      ],
      symptomsUr: [
        'باریک پیلے دھبے جو بعد میں نارنجی بھورے ابھاروں میں بدل جاتے ہیں',
        'پتے کی نچلی سطح پر زنگ جیسا بھورا پاؤڈر',
        'متاثرہ اقسام میں پتوں کا وقت سے پہلے سوکھنا',
      ],
      causesEn: [
        'Puccinia melanocephala / kuehnii spread by wind and high humidity',
      ],
      causesUr: [
        'ہوا اور زیادہ نمی میں پھیلنے والی کنگی کی پھپھوندی',
      ],
      managementEn: [
        'Avoid over-application of nitrogen late in the season.',
        'Ensure good drainage and monitor younger ratoon shoots.',
      ],
      managementUr: [
        'فصل کے آخری حصے میں زیادہ نائٹروجن کھاد دینے سے گریز کریں۔',
        'پانی کے نکاس کو بہتر رکھیں اور نئی مونڈھی شاخوں پر نظر رکھیں۔',
      ],
      preventionEn: [
        'Plant locally recommended rust-resistant sugarcane varieties.',
      ],
      preventionUr: [
        'علاقائی زرعی تحقیقی اداروں کی منظور شدہ کنگی مزاحم اقسام لگائیں۔',
      ],
      pesticideGuidanceEn:
          'If infection is severe on young crops, consult an agricultural expert before using a registered strobilurin or triazole fungicide strictly following label instructions.',
      pesticideGuidanceUr:
          'اگر چھوٹی فصل پر حملہ شدید ہو تو زرعی ماہر سے مشورے کے بعد رجسٹرڈ پھپھوندی کش دوا لیبل کے مطابق استعمال کریں۔',
      safetyPrecautionsEn:
          'Use protective gear while spraying tall cane and avoid spraying near drinking water sources.',
      safetyPrecautionsUr:
          'اونچے گنے میں اسپرے کرتے وقت حفاظتی لباس پہنیں اور پینے کے پانی کے ذرائع کے قریب اسپرے نہ کریں۔',
    ),

    // ==================== 4. MAIZE (مکئی) ====================
    DiseaseAdvisory(
      id: 'maize_healthy',
      crop: CropType.maize,
      severity: DiseaseSeverity.healthy,
      nameEn: 'Healthy Maize Leaf',
      nameUr: 'صحت مند مکئی کا پتہ',
      descriptionEn:
          'Maize leaf shows uniform green color without rust pustules, rectangular gray lesions, or cigar-shaped blight streaks.',
      descriptionUr:
          'مکئی کا پتہ صحت مند اور سبز ہے؛ اس پر کنگی کے دانے، سرمئی دھبے یا جھلساؤ کی کوئی علامت نہیں پائی گئی۔',
      symptomsEn: [
        'Broad, healthy green leaf surface with smooth margins',
        'No dusty rust spots or elongated necrotic lesions',
      ],
      symptomsUr: [
        'چوڑا اور سرسبز پتہ جس کے کنارے صاف ہیں',
        'پتے پر زنگ آلود دھبے یا لمبے سوکھے نشانات نہیں ہیں',
      ],
      causesEn: [
        'Good hybrid selection, balanced fertilization, and weed control',
      ],
      causesUr: [
        'معیاری ہائبرڈ بیج، متوازن کھاد اور بروقت گوڈی',
      ],
      managementEn: [
        'Inspect ear leaves at tasseling and silking stages to keep yield protected.',
      ],
      managementUr: [
        'سٹا اور بال نکلنے کے مرحلے پر پتے کا معائنہ جاری رکھیں تاکہ پیداوار محفوظ رہے۔',
      ],
      preventionEn: [
        'Maintain timely irrigation and avoid nitrogen stress.',
      ],
      preventionUr: [
        'آبپاشی وقت پر کریں اور کھاد کی کمی نہ آنے دیں۔',
      ],
      pesticideGuidanceEn: 'No pesticide or fungicide spray is required.',
      pesticideGuidanceUr: 'کسی قسم کے کیمیائی اسپرے کی ضرورت نہیں ہے۔',
      safetyPrecautionsEn:
          'Regular scouting prevents unnecessary chemical expense.',
      safetyPrecautionsUr:
          'باقاعدہ معائنہ آپ کو غیر ضروری ادویات کے خرچ سے بچاتا ہے۔',
    ),
    DiseaseAdvisory(
      id: 'maize_common_rust',
      crop: CropType.maize,
      severity: DiseaseSeverity.moderate,
      nameEn: 'Maize Common Rust',
      nameUr: 'مکئی کی عام کنگی (کامن رسٹ)',
      descriptionEn:
          'Fungal disease producing cinnamon-brown, raised pustules on both upper and lower maize leaf surfaces during cool, humid weather.',
      descriptionUr:
          'ایک پھپھوندی کی بیماری جو ٹھنڈے اور مرطوب موسم میں مکئی کے پتے کی دونوں جانب دارچینی جیسے بھورے ابھرے ہوئے دانے بناتی ہے۔',
      symptomsEn: [
        'Small oval cinnamon-brown pustules on both sides of leaves',
        'Pustules rupture to release powdery reddish-brown spores',
        'Yellowing and drying of leaves under heavy infection',
      ],
      symptomsUr: [
        'پتے کی اوپری اور نچلی دونوں سطحوں پر بیضوی بھورے ابھرے ہوئے دانے',
        'دانے پھٹنے پر سرخی مائل بھورا سفوف نکلنا',
        'زیادہ حملے میں پتوں کا پیلا ہو کر سوکھ جانا',
      ],
      causesEn: [
        'Puccinia sorghi spores carried by wind',
        'Cool temperatures (16–23°C) and prolonged leaf wetness',
      ],
      causesUr: [
        'ہوا کے ذریعے آنے والے پکسینیا سارگائی کے جراثیم',
        'ٹھنڈا موسم اور پتوں پر طویل نمی',
      ],
      managementEn: [
        'Inspect upper ear leaves; early lower-leaf spots rarely require chemical intervention.',
        'Avoid evening sprinkler irrigation that prolongs overnight dew.',
      ],
      managementUr: [
        'بھٹے کے قریب والے اوپری پتوں کو چیک کریں؛ نچلے پتوں کے معمولی حملے پر اسپرے عموماً ضروری نہیں ہوتا۔',
        'شام کے وقت فوارے سے آبپاشی نہ کریں تاکہ رات بھر پتے گیلے نہ رہیں۔',
      ],
      preventionEn: [
        'Sow rust-tolerant maize hybrids suited for spring/autumn seasons.',
      ],
      preventionUr: [
        'بہاریہ اور خزاں کی کاشت کے لیے کنگی برداشت کرنے والے مکئی کے ہائبرڈ لگائیں۔',
      ],
      pesticideGuidanceEn:
          'If rust spreads rapidly onto ear leaves before grain fill, apply a registered triazole/strobilurin fungicide per local agricultural officer guidance.',
      pesticideGuidanceUr:
          'اگر دانہ بھرنے سے پہلے بیماری بھٹے کے پتوں تک تیزی سے پھیلے تو زرعی افسر کے مشورے سے رجسٹرڈ پھپھوندی کش دوا لیبل کے مطابق اسپرے کریں۔',
      safetyPrecautionsEn:
          'Do not feed freshly sprayed maize fodder to cattle until the label safety waiting period has passed.',
      safetyPrecautionsUr:
          'تازہ اسپرے شدہ مکئی کا چارہ مقررہ حفاظتی مدت گزرنے سے پہلے مویشیوں کو ہرگز نہ کھلائیں۔',
    ),
    DiseaseAdvisory(
      id: 'maize_gray_leaf_spot',
      crop: CropType.maize,
      severity: DiseaseSeverity.moderate,
      nameEn: 'Maize Gray Leaf Spot',
      nameUr: 'مکئی کے پتوں کا سرمئی دھبہ',
      descriptionEn:
          'Produces distinctive rectangular, matchstick-shaped gray-tan lesions bounded sharply by parallel leaf veins.',
      descriptionUr:
          'مکئی کے پتوں پر رگوں کے درمیان بالکل سیدھے اور مستطیل شکل کے سرمئی بھورے دھبے بن جاتے ہیں۔',
      symptomsEn: [
        'Narrow rectangular lesions restricted between parallel leaf veins',
        'Lesions turn silvery-gray to tan during humid mornings',
        'Adjacent spots merge, blighting entire lower leaves',
      ],
      symptomsUr: [
        'پتے کی متوازی رگوں کے درمیان سیدھے مستطیل شکل کے دھبے',
        'مرطوب صبحوں میں دھبوں کا سرمئی چاندی جیسا نظر آنا',
        'دھبوں کا آپس میں مل کر پورے پتے کو جھلسا دینا',
      ],
      causesEn: [
        'Cercospora zeae-maydis surviving in surface maize crop residue',
        'Warm humid conditions and continuous maize cultivation',
      ],
      causesUr: [
        'زمین کی سطح پر پڑے پرانے مکئی کے ٹانڈوں میں زندہ رہنے والی پھپھوندی',
        'گرم مرطوب موسم اور ایک ہی کھیت میں مسلسل مکئی کی کاشت',
      ],
      managementEn: [
        'Monitor ear-leaf health closely from tasseling onward.',
        'Control weeds inside rows to improve air circulation.',
      ],
      managementUr: [
        'سٹا نکلنے کے بعد بھٹے کے پتوں کی خاص نگرانی کریں۔',
        'جڑی بوٹیاں تلف کریں تاکہ فصل میں ہوا کا گزر بہتر ہو۔',
      ],
      preventionEn: [
        'Rotate maize with wheat, berseem, or legumes.',
        'Incorporate infected crop residue into the soil after harvest.',
      ],
      preventionUr: [
        'مکئی کا ادل بدل گندم، برسیم یا پھلی دار فصلوں سے کریں۔',
        'کٹائی کے بعد بیمار ٹانڈے اور پتے زمین میں دبا دیں۔',
      ],
      pesticideGuidanceEn:
          'Use a registered foliar fungicide (e.g., azoxystrobin + propiconazole) only when lesions threaten the ear leaf and upper canopy, following label dosage.',
      pesticideGuidanceUr:
          'اگر دھبے بھٹے کے پتے کو متاثر کر رہے ہوں تو ماہرین کی سفارش پر رجسٹرڈ پھپھوندی کش دوا لیبل کی مقدار کے مطابق استعمال کریں۔',
      safetyPrecautionsEn:
          'Wear protective mask and gloves while mixing concentrates. Observe fodder and grain waiting periods.',
      safetyPrecautionsUr:
          'دوا کا محلول بناتے وقت ماسک اور دستانے پہنیں اور چارے و دانے کی انتظار کی مدت کا خیال رکھیں۔',
    ),
    DiseaseAdvisory(
      id: 'maize_northern_leaf_blight',
      crop: CropType.maize,
      severity: DiseaseSeverity.severe,
      nameEn: 'Northern Corn Leaf Blight',
      nameUr: 'مکئی کا شمالی پتا جھلساؤ (لیف بلائٹ)',
      descriptionEn:
          'Causes long, cigar-shaped gray-green to tan lesions (up to several inches) that rapidly kill leaf area and reduce cob size.',
      descriptionUr:
          'مکئی کے پتوں پر سگار کی شکل کے لمبے سرمئی سبز یا بھورے دھبے بن جاتے ہیں جو تیزی سے پتے کو سکھا کر بھٹے کے دانے کمزور کر دیتے ہیں۔',
      symptomsEn: [
        'Long elliptical "cigar-shaped" gray-green lesions on leaves',
        'Lesions turn tan-brown with dark spore fuzz in damp weather',
        'Severe blighting reduces photosynthesis and grain fill',
      ],
      symptomsUr: [
        'پتے پر سگار یا کشتی کی شکل کے لمبے سرمئی سبز دھبے',
        'نمی میں دھبوں کا بھورا ہونا اور ان پر گہری روئیں دار تہہ بننا',
        'شدید حملے سے پتوں کا جلدی سوکھ جانا اور بھٹے چھوٹے رہ جانا',
      ],
      causesEn: [
        'Exserohilum turcicum fungus overwintering on old maize stalks',
        'Moderate temperatures and heavy dew or rainfall',
      ],
      causesUr: [
        'پرانے مکئی کے ڈنٹھلوں میں موجود پھپھوندی',
        'معتدل درجہ حرارت، شدید شبنم اور بارش',
      ],
      managementEn: [
        'Scout fields weekly from knee-high stage to silking.',
        'Ensure adequate potassium nutrition to strengthen leaf tissue.',
      ],
      managementUr: [
        'گھٹنے جتنی فصل سے لے کر بال نکلنے تک ہفتہ وار معائنہ کریں۔',
        'پتوں کو مضبوط رکھنے کے لیے پوٹاش کھاد کا مناسب استعمال کریں۔',
      ],
      preventionEn: [
        'Plant tolerant hybrids and practice crop rotation.',
        'Remove or bury infected maize residue after harvest.',
      ],
      preventionUr: [
        'بیماری برداشت کرنے والے ہائبرڈ بیج کاشت کریں اور فصلوں کا ادل بدل کریں۔',
        'کٹائی کے بعد بیمار باقیات زمین میں دبا دیں یا تلف کریں۔',
      ],
      pesticideGuidanceEn:
          'When cigar-shaped lesions appear on the upper third of the plant before silking, consult local agri-extension for a registered fungicide spray per label instructions.',
      pesticideGuidanceUr:
          'اگر بال نکلنے سے پہلے اوپری پتوں پر لمبے دھبے نمودار ہوں تو مقامی زرعی افسر کے مشورے سے رجسٹرڈ پھپھوندی کش دوا کا اسپرے کریں۔',
      safetyPrecautionsEn:
          'Never exceed the maximum number of sprays per season and observe strict livestock fodder safety intervals.',
      safetyPrecautionsUr:
          'ایک موسم میں مقررہ تعداد سے زیادہ اسپرے نہ کریں اور مویشیوں کے چارے کے لیے حفاظتی وقفہ ضرور پورا کریں۔',
    ),

    // ==================== 5. LEMON / CITRUS (لیموں) ====================
    DiseaseAdvisory(
      id: 'lemon_healthy',
      crop: CropType.lemon,
      severity: DiseaseSeverity.healthy,
      nameEn: 'Healthy Citrus Leaf',
      nameUr: 'صحت مند لیموں کا پتہ',
      descriptionEn:
          'No obvious citrus canker lesions, greening-related blotchy mottling, or dark leaf spots are visible. A leaf photo alone cannot rule out root, fruit, or whole-tree problems.',
      descriptionUr:
          'پتے پر سٹرس کینکر کے واضح زخم، گریننگ جیسی بے قاعدہ زردی یا گہرے دھبے نظر نہیں آتے۔ صرف پتے کی تصویر سے جڑ، پھل یا پورے درخت کی بیماری خارج نہیں کی جا سکتی۔',
      symptomsEn: [
        'Even green color with no raised corky lesions',
        'No asymmetric blotchy yellowing along the veins',
        'No spreading dark lesions or premature leaf drop',
      ],
      symptomsUr: [
        'پتے کا رنگ یکساں سبز اور ابھرے ہوئے کھردرے زخم موجود نہیں',
        'رگوں کے ساتھ بے قاعدہ زردی دکھائی نہیں دیتی',
        'پھیلتے ہوئے سیاہ دھبے یا قبل از وقت پت جھڑ نہیں',
      ],
      causesEn: [
        'Balanced irrigation, nutrition and routine orchard monitoring',
      ],
      causesUr: [
        'متوازن آبپاشی، غذائیت اور باغ کی باقاعدہ نگرانی',
      ],
      managementEn: [
        'Continue monitoring new flush, fruit and neighboring trees.',
        'Keep irrigation and nutrition suited to local soil and season.',
      ],
      managementUr: [
        'نئی کونپلوں، پھل اور قریبی درختوں کا معائنہ جاری رکھیں۔',
        'مقامی مٹی اور موسم کے مطابق آبپاشی اور غذائیت برقرار رکھیں۔',
      ],
      preventionEn: [
        'Use clean planting material and maintain orchard hygiene.',
        'Avoid moving potentially infected citrus plants between orchards.',
      ],
      preventionUr: [
        'صحت مند پودے لگائیں اور باغ کی صفائی کا خیال رکھیں۔',
        'مشتبہ ترشاوہ پودے ایک باغ سے دوسرے باغ منتقل نہ کریں۔',
      ],
      pesticideGuidanceEn:
          'No pesticide is indicated by this screening result. Do not spray preventively without a confirmed diagnosis.',
      pesticideGuidanceUr:
          'اس ابتدائی جانچ کی بنیاد پر کسی دوا کی سفارش نہیں۔ تصدیق کے بغیر احتیاطی اسپرے نہ کریں۔',
      safetyPrecautionsEn:
          'If symptoms or fruit drop continue, ask a local citrus extension specialist to inspect the whole tree.',
      safetyPrecautionsUr:
          'اگر علامات یا پھل گرنا جاری رہے تو مقامی ترشاوہ فصل کے ماہر سے پورے درخت کا معائنہ کرائیں۔',
      verifiedBy: 'General citrus guidance; local expert confirmation required',
    ),
    DiseaseAdvisory(
      id: 'lemon_canker',
      crop: CropType.lemon,
      severity: DiseaseSeverity.moderate,
      nameEn: 'Citrus Canker',
      nameUr: 'ترشاوہ کینکر',
      descriptionEn:
          'A bacterial disease that may cause raised, corky lesions with yellow halos on leaves, twigs and fruit. Similar marks can have other causes; confirm with an agricultural specialist.',
      descriptionUr:
          'یہ بیکٹیریائی بیماری پتوں، ٹہنیوں اور پھل پر زرد ہالے کے ساتھ کھردرے ابھرے ہوئے دھبے بنا سکتی ہے۔ ایسی علامات کی دوسری وجوہات بھی ہو سکتی ہیں؛ زرعی ماہر سے تصدیق کریں۔',
      symptomsEn: [
        'Raised tan or brown corky lesions, often on both leaf surfaces',
        'Yellow halos around young lesions',
        'Premature leaf or fruit drop in severe cases',
      ],
      symptomsUr: [
        'پتے کی دونوں سطحوں پر بھورے کھردرے ابھرے ہوئے دھبے',
        'نئے دھبوں کے گرد زرد حلقہ',
        'شدید حالت میں پتے یا پھل کا قبل از وقت گرنا',
      ],
      causesEn: [
        'Xanthomonas bacteria entering through wounds or natural openings',
        'Wind-driven rain and handling of wet, infected plants',
      ],
      causesUr: [
        'زخموں یا قدرتی سوراخوں سے داخل ہونے والے زینتھوموناس بیکٹیریا',
        'ہوا کے ساتھ بارش اور گیلی متاثرہ شاخوں کو چھونا',
      ],
      managementEn: [
        'Avoid pruning or handling trees while foliage is wet.',
        'Ask local extension staff to confirm suspected cases and advise on removal of infected material.',
      ],
      managementUr: [
        'گیلے پتوں کے دوران کٹائی یا متاثرہ درختوں کو چھونے سے گریز کریں۔',
        'مشتبہ بیماری کی تصدیق اور متاثرہ حصوں کے محفوظ انتظام کے لیے محکمہ زراعت سے رابطہ کریں۔',
      ],
      preventionEn: [
        'Use disease-free nursery stock and disinfect pruning tools between trees.',
        'Reduce unnecessary movement of people and equipment through wet orchards.',
      ],
      preventionUr: [
        'بیماری سے پاک نرسری پودے لیں اور درختوں کے درمیان کٹائی کے اوزار صاف کریں۔',
        'گیلے باغ میں غیر ضروری آمدورفت اور آلات کی منتقلی کم کریں۔',
      ],
      pesticideGuidanceEn:
          'Do not self-prescribe antibiotics or copper products. Any registered treatment must be selected by local citrus extension and used strictly per label.',
      pesticideGuidanceUr:
          'اینٹی بایوٹک یا تانبے والی دوا خود سے استعمال نہ کریں۔ کوئی بھی رجسٹرڈ علاج مقامی زرعی ماہر کے مشورے اور لیبل کے مطابق ہو۔',
      safetyPrecautionsEn:
          'Wear gloves when removing plant material and follow local rules for disposal; do not transport suspect leaves to other orchards.',
      safetyPrecautionsUr:
          'متاثرہ مواد ہٹاتے وقت دستانے پہنیں اور تلف کرنے کے مقامی اصول اپنائیں؛ مشتبہ پتے دوسرے باغ میں نہ لے جائیں۔',
      verifiedBy: 'General citrus guidance; local expert confirmation required',
    ),
    DiseaseAdvisory(
      id: 'lemon_greening',
      crop: CropType.lemon,
      severity: DiseaseSeverity.severe,
      nameEn: 'Citrus Greening (HLB) — Screening Alert',
      nameUr: 'سٹرس گریننگ (HLB) — ابتدائی انتباہ',
      descriptionEn:
          'Huanglongbing can cause asymmetric blotchy yellowing, sparse canopy and small, misshapen fruit. A leaf-only image cannot confirm HLB; laboratory or extension diagnosis is needed.',
      descriptionUr:
          'ہوانگ لونگ بنگ میں پتے پر بے قاعدہ زرد دھبے، پتوں کی کمی اور چھوٹے بگڑے ہوئے پھل ہو سکتے ہیں۔ صرف پتے کی تصویر سے HLB کی تصدیق نہیں ہوتی؛ لیبارٹری یا محکمہ زراعت سے جانچ ضروری ہے۔',
      symptomsEn: [
        'Asymmetric yellow mottling that does not mirror across the midrib',
        'Yellow shoots and sparse foliage on affected branches',
        'Small, unevenly colored or misshapen fruit',
      ],
      symptomsUr: [
        'درمیانی رگ کے دونوں طرف مختلف بے قاعدہ زرد دھبے',
        'متاثرہ شاخ پر زرد کونپلیں اور پتوں کی کمی',
        'چھوٹے، ناہموار رنگ یا بگڑی شکل کے پھل',
      ],
      causesEn: [
        'Candidatus Liberibacter bacteria spread by psyllid vectors and infected planting material',
      ],
      causesUr: [
        'سائیلڈ کیڑوں اور متاثرہ پودوں سے پھیلنے والے کینڈیڈیٹس لائبیری بیکٹر بیکٹیریا',
      ],
      managementEn: [
        'Arrange prompt inspection by a citrus specialist; report suspected cases to local plant-health authorities.',
        'Do not move seedlings, budwood or tools from a suspect block.',
      ],
      managementUr: [
        'فوری طور پر ترشاوہ فصل کے ماہر سے معائنہ کرائیں اور مشتبہ صورت میں مقامی محکمہ نباتات کو اطلاع دیں۔',
        'مشتبہ باغ سے پنیری، قلم یا آلودہ اوزار باہر منتقل نہ کریں۔',
      ],
      preventionEn: [
        'Plant certified healthy nursery stock and monitor for psyllids.',
        'Follow official quarantine and plant movement guidance.',
      ],
      preventionUr: [
        'تصدیق شدہ صحت مند پودے لگائیں اور سائیلڈ کیڑوں کی نگرانی کریں۔',
        'سرکاری قرنطینہ اور پودوں کی منتقلی سے متعلق ہدایات اپنائیں۔',
      ],
      pesticideGuidanceEn:
          'There is no curative spray for HLB. Do not apply pesticides based only on this AI screening; vector management must follow local extension guidance.',
      pesticideGuidanceUr:
          'HLB کا کوئی شفائی اسپرے نہیں۔ صرف اس AI جانچ کی بنیاد پر دوا نہ ڈالیں؛ کیڑوں کا تدارک محکمہ زراعت کے مشورے سے کریں۔',
      safetyPrecautionsEn:
          'This is a screening alert, not a confirmed diagnosis. Keep suspected plant material contained and seek official advice.',
      safetyPrecautionsUr:
          'یہ ابتدائی انتباہ ہے، حتمی تشخیص نہیں۔ مشتبہ پودے کا مواد محدود رکھیں اور سرکاری ماہر سے رابطہ کریں۔',
      verifiedBy: 'General citrus guidance; local expert confirmation required',
    ),
    DiseaseAdvisory(
      id: 'lemon_black_spot',
      crop: CropType.lemon,
      severity: DiseaseSeverity.early,
      nameEn: 'Citrus Black Spot — Screening Alert',
      nameUr: 'ترشاوہ بلیک اسپاٹ — ابتدائی انتباہ',
      descriptionEn:
          'Citrus black spot can produce dark, round lesions on leaves and fruit, but image appearance overlaps with other disorders. Confirm before considering treatment.',
      descriptionUr:
          'ترشاوہ بلیک اسپاٹ پتوں اور پھل پر گول گہرے دھبے بنا سکتا ہے، لیکن تصویر میں دوسری بیماریوں سے مشابہت ہو سکتی ہے۔ علاج سے پہلے ماہر سے تصدیق کریں۔',
      symptomsEn: [
        'Small dark spots that may have a lighter center or surrounding halo',
        'Lesions on fruit rind and leaves, varying with disease stage',
        'Premature fruit drop may occur in affected orchards',
      ],
      symptomsUr: [
        'چھوٹے گہرے دھبے جن کا مرکز ہلکا یا کنارے پر ہالہ ہو سکتا ہے',
        'بیماری کے مرحلے کے مطابق پھل کے چھلکے اور پتوں پر دھبے',
        'متاثرہ باغ میں قبل از وقت پھل گر سکتا ہے',
      ],
      causesEn: [
        'Phyllosticta citricarpa fungus associated with infected citrus debris and prolonged wetness',
      ],
      causesUr: [
        'فائلو سٹکٹا سٹرسیکرپا پھپھوندی جو متاثرہ باقیات اور طویل نمی سے وابستہ ہے',
      ],
      managementEn: [
        'Photograph affected leaves and fruit and request diagnosis from local citrus extension.',
        'Remove fallen diseased fruit where practical and avoid moving it between orchards.',
      ],
      managementUr: [
        'متاثرہ پتوں اور پھل کی تصاویر لے کر مقامی ترشاوہ ماہر سے تشخیص کرائیں۔',
        'ممکن ہو تو گرا ہوا بیمار پھل ہٹا دیں اور دوسرے باغ میں منتقل نہ کریں۔',
      ],
      preventionEn: [
        'Maintain orchard sanitation and avoid prolonged leaf wetness where possible.',
        'Use clean nursery stock and follow local plant-health recommendations.',
      ],
      preventionUr: [
        'باغ صاف رکھیں اور ممکن حد تک پتوں پر طویل نمی سے بچائیں۔',
        'صاف نرسری پودے استعمال کریں اور مقامی زرعی ہدایات اپنائیں۔',
      ],
      pesticideGuidanceEn:
          'Use a fungicide only after confirmation and local recommendation; follow the registered product label and pre-harvest interval.',
      pesticideGuidanceUr:
          'پھپھوندی کش دوا صرف تصدیق اور مقامی سفارش کے بعد لیبل اور برداشت سے پہلے وقفے کے مطابق استعمال کریں۔',
      safetyPrecautionsEn:
          'Wear label-required protective equipment and keep spray away from water, people and pollinators.',
      safetyPrecautionsUr:
          'لیبل کے مطابق حفاظتی لباس پہنیں اور اسپرے کو پانی، لوگوں اور زیرہ افشانی کرنے والے کیڑوں سے دور رکھیں۔',
      verifiedBy: 'General citrus guidance; local expert confirmation required',
    ),
  ];

  static DiseaseAdvisory getById(String id) {
    final advisory = tryGetById(id);
    if (advisory == null) {
      throw ArgumentError.value(id, 'id', 'Unknown disease ID');
    }
    return advisory;
  }

  static DiseaseAdvisory? tryGetById(String id) {
    for (final advisory in allDiseases) {
      if (advisory.id == id) return advisory;
    }
    return null;
  }

  static List<DiseaseAdvisory> byCrop(CropType crop) {
    return allDiseases.where((d) => d.crop == crop).toList();
  }

  static const List<DailyTip> dailyTips = [
    DailyTip(
      crop: CropType.cotton,
      titleUr: 'صبح سویرے سفید مکھی کا معائنہ',
      titleEn: 'Early Morning Whitefly Check',
      bodyUr:
          'کپاس کے نچلے پتوں کو صبح 8 بجے سے پہلے الٹ کر دیکھیں — سفید مکھی کو بروقت قابو کرنا پتہ مروڑ وائرس سے بچاتا ہے۔',
      bodyEn:
          'Check the underside of cotton leaves before 8 AM—catching whitefly early protects against Cotton Leaf Curl Virus.',
    ),
    DailyTip(
      crop: CropType.wheat,
      titleUr: 'گندم کے جھنڈے پتے کی حفاظت',
      titleEn: 'Protect the Wheat Flag Leaf',
      bodyUr:
          'گندم کی پیداوار کا بڑا حصہ اوپر والے جھنڈے پتے پر منحصر ہے۔ پیلی یا نارنجی کنگی نظر آتے ہی فوری اسکین کریں۔',
      bodyEn:
          'Most wheat grain filling depends on the top flag leaf. Scan immediately if you spot yellow-orange rust stripes.',
    ),
    DailyTip(
      crop: CropType.sugarcane,
      titleUr: 'گنے کے بیج کا انتخاب',
      titleEn: 'Inspect Sugarcane Seed Setts',
      bodyUr:
          'بوائی کے وقت گنے کی کٹی ہوئی پوریوں کا رنگ چیک کریں؛ اگر اندر سرخی یا کھٹی بو ہو تو وہ بیج ہرگز نہ لگائیں۔',
      bodyEn:
          'Inspect cut ends of sugarcane setts before planting; discard any sett with internal reddening or sour odor.',
    ),
    DailyTip(
      crop: CropType.maize,
      titleUr: 'متوازن پوٹاش اور ہوا کا گزر',
      titleEn: 'Balanced Potash & Airflow',
      bodyUr:
          'مکئی میں جڑی بوٹیوں کی تلفی اور پوٹاش کا استعمال پتوں کے جھلساؤ اور سرمئی دھبوں کے خطرے کو کم کرتا ہے۔',
      bodyEn:
          'Timely weed control and balanced potash reduce Northern Leaf Blight and Gray Leaf Spot pressure in maize.',
    ),
    DailyTip(
      crop: CropType.lemon,
      titleUr: 'لیموں کے پتوں اور پھل کا معائنہ',
      titleEn: 'Inspect Citrus Leaves and Fruit',
      bodyUr:
          'کینکر جیسے کھردرے دھبے، رگوں کے ساتھ بے قاعدہ زردی، اور پھل پر نشان دیکھیں۔ مشتبہ علامات کی تصدیق مقامی ترشاوہ ماہر سے کروائیں۔',
      bodyEn:
          'Look for raised canker-like lesions, asymmetric yellow mottling and fruit marks. Ask a local citrus specialist to confirm suspicious symptoms.',
    ),
  ];
}
