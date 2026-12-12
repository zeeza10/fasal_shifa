import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

enum CropType {
  cotton,
  wheat,
  sugarcane,
  maize,
  lemon,
}

extension CropTypeX on CropType {
  String get id => name;

  String label({required bool isUrdu}) {
    switch (this) {
      case CropType.cotton:
        return isUrdu ? 'کپاس' : 'Cotton';
      case CropType.wheat:
        return isUrdu ? 'گندم' : 'Wheat';
      case CropType.sugarcane:
        return isUrdu ? 'گنا' : 'Sugarcane';
      case CropType.maize:
        return isUrdu ? 'مکئی' : 'Maize';
      case CropType.lemon:
        return isUrdu ? 'لیموں' : 'Lemon (Citrus)';
    }
  }

  String bilingualLabel() {
    switch (this) {
      case CropType.cotton:
        return 'Cotton • کپاس';
      case CropType.wheat:
        return 'Wheat • گندم';
      case CropType.sugarcane:
        return 'Sugarcane • گنا';
      case CropType.maize:
        return 'Maize • مکئی';
      case CropType.lemon:
        return 'Lemon • لیموں';
    }
  }

  String season({required bool isUrdu}) {
    switch (this) {
      case CropType.cotton:
        return isUrdu ? 'خریف (اپریل تا نومبر)' : 'Kharif (Apr – Nov)';
      case CropType.wheat:
        return isUrdu ? 'ربیع (نومبر تا اپریل)' : 'Rabi (Nov – Apr)';
      case CropType.sugarcane:
        return isUrdu ? 'بہاریہ و ستمبر کاشت' : 'Spring & Autumn (Feb / Sep)';
      case CropType.maize:
        return isUrdu ? 'بہاریہ و خزاں (دو فصلی)' : 'Spring & Autumn (Dual)';
      case CropType.lemon:
        return isUrdu
            ? 'سال بھر؛ مقامی موسم کے مطابق'
            : 'Year-round; seasonal flushes';
    }
  }

  String regions({required bool isUrdu}) {
    switch (this) {
      case CropType.cotton:
        return isUrdu
            ? 'ملتان، بہاولپور، رحیم یار خان، سکھر'
            : 'Multan, Bahawalpur, RYK, Sukkur';
      case CropType.wheat:
        return isUrdu
            ? 'پنجاب، سندھ، خیبرپختونخوا، بلوچستان'
            : 'Punjab, Sindh, KP & Balochistan';
      case CropType.sugarcane:
        return isUrdu
            ? 'وسطی و جنوبی پنجاب، سندھ، پشاور'
            : 'Central/South Punjab, Sindh, KP';
      case CropType.maize:
        return isUrdu
            ? 'ساہیوال، اوکاڑہ، قصور، چارسدہ'
            : 'Sahiwal, Okara, Kasur, Charsadda';
      case CropType.lemon:
        return isUrdu
            ? 'پنجاب، سندھ اور مقامی باغات'
            : 'Punjab, Sindh & local orchards';
    }
  }

  String summary({required bool isUrdu}) {
    switch (this) {
      case CropType.cotton:
        return isUrdu
            ? 'پاکستان کی اہم نقد آور فصل؛ سفید مکھی، پتہ مروڑ وائرس اور بیکٹیریل جھلساؤ سے حفاظت ضروری ہے۔'
            : 'Major Pakistani cash crop requiring early scouting for leaf curl virus, bacterial blight, and alternaria leaf spot.';
      case CropType.wheat:
        return isUrdu
            ? 'غذائی تحفظ کی بنیادی فصل؛ پیلی اور بھوری کنگی (رسٹ) اور سفوفی پھپھوندی کی بروقت تشخیص پیداوار بچاتی ہے۔'
            : 'Pakistan’s staple food crop; early detection of rust, powdery mildew, and leaf blotch protects grain fill.';
      case CropType.sugarcane:
        return isUrdu
            ? 'چینی و گڑ کی صنعت کی بنیاد؛ سرخ سڑن (ریڈ راٹ)، کانیاری اور کنگی سے بچاؤ کے لیے بیج و پتے کا معائنہ اہم ہے۔'
            : 'Core industrial crop; inspecting leaves and setts prevents red rot, whip smut, and rust losses.';
      case CropType.maize:
        return isUrdu
            ? 'غلہ اور چارے کی اہم فصل؛ عام کنگی، سرمئی دھبے اور شمالی پتا جھلساؤ کے لیے باقاعدہ نگرانی ضروری ہے۔'
            : 'High-yield grain and silage crop; timely checks prevent common rust, gray leaf spot, and northern leaf blight.';
      case CropType.lemon:
        return isUrdu
            ? 'ترشاوہ باغات میں کینکر، سٹرس گریننگ اور پتوں کے دھبوں کی نگرانی کریں؛ درست تشخیص کے لیے پورے پودے اور پھل بھی دیکھیں۔'
            : 'Scout citrus orchards for canker, greening and leaf spots; confirm leaf findings against whole-tree and fruit symptoms.';
    }
  }

  String optimalTemp({required bool isUrdu}) {
    switch (this) {
      case CropType.cotton:
        return isUrdu ? '25°C – 35°C' : '25°C – 35°C';
      case CropType.wheat:
        return isUrdu ? '15°C – 25°C' : '15°C – 25°C';
      case CropType.sugarcane:
        return isUrdu ? '26°C – 34°C' : '26°C – 34°C';
      case CropType.maize:
        return isUrdu ? '20°C – 30°C' : '20°C – 30°C';
      case CropType.lemon:
        return isUrdu ? '22°C – 32°C' : '22°C – 32°C';
    }
  }

  IconData get icon {
    switch (this) {
      case CropType.cotton:
        return Icons.cloud_queue_rounded;
      case CropType.wheat:
        return Icons.grass_rounded;
      case CropType.sugarcane:
        return Icons.forest_rounded;
      case CropType.maize:
        return Icons.eco_rounded;
      case CropType.lemon:
        return Icons.local_florist_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case CropType.cotton:
        return AppColors.primaryGreen;
      case CropType.wheat:
        return AppColors.amberGold;
      case CropType.sugarcane:
        return AppColors.harvestOrange;
      case CropType.maize:
        return AppColors.vibrantLeaf;
      case CropType.lemon:
        return AppColors.amberGold;
    }
  }
}

/// Maps directly to Green / Yellow / Orange / Red visual urgency.
enum DiseaseSeverity {
  healthy, // Green
  early, // Yellow
  moderate, // Orange
  severe, // Red
}

extension DiseaseSeverityX on DiseaseSeverity {
  Color get color {
    switch (this) {
      case DiseaseSeverity.healthy:
        return AppColors.primaryGreen;
      case DiseaseSeverity.early:
        return AppColors.amberGold;
      case DiseaseSeverity.moderate:
        return AppColors.harvestOrange;
      case DiseaseSeverity.severe:
        return AppColors.alertRed;
    }
  }

  Color get softBackground {
    switch (this) {
      case DiseaseSeverity.healthy:
        return AppColors.softMint;
      case DiseaseSeverity.early:
        return AppColors.softYellow;
      case DiseaseSeverity.moderate:
        return AppColors.softOrange;
      case DiseaseSeverity.severe:
        return AppColors.softRed;
    }
  }

  Color get textOnSoft {
    switch (this) {
      case DiseaseSeverity.healthy:
        return AppColors.deepForest;
      case DiseaseSeverity.early:
        return AppColors.darkAmber;
      case DiseaseSeverity.moderate:
        return AppColors.deepOrange;
      case DiseaseSeverity.severe:
        return AppColors.deepRed;
    }
  }

  String label({required bool isUrdu}) {
    switch (this) {
      case DiseaseSeverity.healthy:
        return isUrdu ? 'صحت مند فصل' : 'Healthy Leaf';
      case DiseaseSeverity.early:
        return isUrdu ? 'ابتدائی انتباہ' : 'Early Caution';
      case DiseaseSeverity.moderate:
        return isUrdu ? 'فوری توجہ درکار' : 'Moderate Risk';
      case DiseaseSeverity.severe:
        return isUrdu ? 'شدید خطرہ / ہنگامی علاج' : 'Severe Alert';
    }
  }

  IconData get icon {
    switch (this) {
      case DiseaseSeverity.healthy:
        return Icons.verified_rounded;
      case DiseaseSeverity.early:
        return Icons.light_mode_rounded;
      case DiseaseSeverity.moderate:
        return Icons.warning_amber_rounded;
      case DiseaseSeverity.severe:
        return Icons.crisis_alert_rounded;
    }
  }
}

class DiseaseAdvisory {
  final String id;
  final CropType crop;
  final DiseaseSeverity severity;
  final String nameEn;
  final String nameUr;
  final String descriptionEn;
  final String descriptionUr;
  final List<String> symptomsEn;
  final List<String> symptomsUr;
  final List<String> causesEn;
  final List<String> causesUr;
  final List<String> managementEn;
  final List<String> managementUr;
  final List<String> preventionEn;
  final List<String> preventionUr;
  final String pesticideGuidanceEn;
  final String pesticideGuidanceUr;
  final String safetyPrecautionsEn;
  final String safetyPrecautionsUr;
  final String verifiedBy;

  const DiseaseAdvisory({
    required this.id,
    required this.crop,
    required this.severity,
    required this.nameEn,
    required this.nameUr,
    required this.descriptionEn,
    required this.descriptionUr,
    required this.symptomsEn,
    required this.symptomsUr,
    required this.causesEn,
    required this.causesUr,
    required this.managementEn,
    required this.managementUr,
    required this.preventionEn,
    required this.preventionUr,
    required this.pesticideGuidanceEn,
    required this.pesticideGuidanceUr,
    required this.safetyPrecautionsEn,
    required this.safetyPrecautionsUr,
    this.verifiedBy = 'Agricultural Advisory Panel (Pakistan)',
  });

  String name({required bool isUrdu}) => isUrdu ? nameUr : nameEn;
  String description({required bool isUrdu}) =>
      isUrdu ? descriptionUr : descriptionEn;
  List<String> symptoms({required bool isUrdu}) =>
      isUrdu ? symptomsUr : symptomsEn;
  List<String> causes({required bool isUrdu}) => isUrdu ? causesUr : causesEn;
  List<String> management({required bool isUrdu}) =>
      isUrdu ? managementUr : managementEn;
  List<String> prevention({required bool isUrdu}) =>
      isUrdu ? preventionUr : preventionEn;
  String pesticideGuidance({required bool isUrdu}) =>
      isUrdu ? pesticideGuidanceUr : pesticideGuidanceEn;
  String safetyPrecautions({required bool isUrdu}) =>
      isUrdu ? safetyPrecautionsUr : safetyPrecautionsEn;
}

class PredictionCandidate {
  final String diseaseId;
  final double confidence;

  const PredictionCandidate({
    required this.diseaseId,
    required this.confidence,
  });

  Map<String, dynamic> toJson() => {
        'diseaseId': diseaseId,
        'confidence': confidence,
      };

  factory PredictionCandidate.fromJson(Map<String, dynamic> json) =>
      PredictionCandidate(
        diseaseId: json['diseaseId'] as String,
        confidence: (json['confidence'] as num).toDouble(),
      );
}

class ScanRecord {
  final String id;
  final CropType? crop;
  final String? unrecognizedCropId;
  final String diseaseId;
  final double confidence;
  final List<PredictionCandidate> topCandidates;
  final DateTime timestamp;
  final String? imagePath;
  final String sourceLabel;
  final bool synced;
  final bool diagnosisValidated;
  final String? modelVersion;

  const ScanRecord({
    required this.id,
    required this.crop,
    this.unrecognizedCropId,
    required this.diseaseId,
    required this.confidence,
    required this.topCandidates,
    required this.timestamp,
    this.imagePath,
    required this.sourceLabel,
    this.synced = false,
    this.diagnosisValidated = false,
    this.modelVersion,
  });

  bool get hasValidModelProvenance =>
      diagnosisValidated &&
      crop != null &&
      modelVersion?.trim().isNotEmpty == true &&
      confidence.isFinite &&
      confidence >= 0 &&
      confidence <= 1;

  ScanRecord copyWith({bool? synced}) => ScanRecord(
        id: id,
        crop: crop,
        unrecognizedCropId: unrecognizedCropId,
        diseaseId: diseaseId,
        confidence: confidence,
        topCandidates: topCandidates,
        timestamp: timestamp,
        imagePath: imagePath,
        sourceLabel: sourceLabel,
        synced: synced ?? this.synced,
        diagnosisValidated: diagnosisValidated,
        modelVersion: modelVersion,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'crop': crop?.id ?? unrecognizedCropId,
        'diseaseId': diseaseId,
        'confidence': confidence,
        'topCandidates': topCandidates.map((e) => e.toJson()).toList(),
        'timestamp': timestamp.toIso8601String(),
        'imagePath': imagePath,
        'sourceLabel': sourceLabel,
        'synced': synced,
        'diagnosisValidated': diagnosisValidated,
        'modelVersion': modelVersion,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    final cropId = json['crop'] as String?;
    CropType? crop;
    for (final value in CropType.values) {
      if (value.id == cropId) {
        crop = value;
        break;
      }
    }
    return ScanRecord(
      id: json['id'] as String,
      crop: crop,
      unrecognizedCropId: crop == null ? cropId : null,
      diseaseId: json['diseaseId'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      topCandidates: (json['topCandidates'] as List<dynamic>? ?? [])
          .map((e) => PredictionCandidate.fromJson(e as Map<String, dynamic>))
          .toList(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      imagePath: json['imagePath'] as String?,
      sourceLabel: json['sourceLabel'] as String? ?? 'Camera',
      synced: json['synced'] as bool? ?? false,
      diagnosisValidated:
          crop != null && (json['diagnosisValidated'] as bool? ?? false)
              ? true
              : false,
      modelVersion: crop == null ? null : json['modelVersion'] as String?,
    );
  }
}

class FarmerProfile {
  final String name;
  final String phone;
  final String district;
  final bool isGuest;
  final String farmAcres;
  final List<CropType> preferredCrops;

  const FarmerProfile({
    required this.name,
    required this.phone,
    required this.district,
    this.isGuest = false,
    this.farmAcres = '5',
    this.preferredCrops = const [CropType.cotton, CropType.wheat],
  });

  FarmerProfile copyWith({
    String? name,
    String? phone,
    String? district,
    bool? isGuest,
    String? farmAcres,
    List<CropType>? preferredCrops,
  }) {
    return FarmerProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      isGuest: isGuest ?? this.isGuest,
      farmAcres: farmAcres ?? this.farmAcres,
      preferredCrops: preferredCrops ?? this.preferredCrops,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'district': district,
        'isGuest': isGuest,
        'farmAcres': farmAcres,
        'preferredCrops': preferredCrops.map((c) => c.id).toList(),
      };

  factory FarmerProfile.fromJson(Map<String, dynamic> json) => FarmerProfile(
        name: json['name'] as String? ?? 'Kissan',
        phone: json['phone'] as String? ?? '',
        district: json['district'] as String? ?? 'Punjab',
        isGuest: json['isGuest'] as bool? ?? false,
        farmAcres: json['farmAcres'] as String? ?? '5',
        preferredCrops:
            (json['preferredCrops'] as List<dynamic>? ?? ['cotton', 'wheat'])
                .map(
                  (id) => CropType.values.firstWhere(
                    (c) => c.id == id,
                    orElse: () => CropType.cotton,
                  ),
                )
                .toList(),
      );
}

class DailyTip {
  final String titleUr;
  final String titleEn;
  final String bodyUr;
  final String bodyEn;
  final CropType crop;

  const DailyTip({
    required this.titleUr,
    required this.titleEn,
    required this.bodyUr,
    required this.bodyEn,
    required this.crop,
  });
}

class AppNotificationItem {
  final String id;
  final String titleUr;
  final String titleEn;
  final String bodyUr;
  final String bodyEn;
  final DiseaseSeverity severity;
  final DateTime timestamp;
  final bool isRead;

  const AppNotificationItem({
    required this.id,
    required this.titleUr,
    required this.titleEn,
    required this.bodyUr,
    required this.bodyEn,
    required this.severity,
    required this.timestamp,
    this.isRead = false,
  });

  AppNotificationItem copyWith({bool? isRead}) => AppNotificationItem(
        id: id,
        titleUr: titleUr,
        titleEn: titleEn,
        bodyUr: bodyUr,
        bodyEn: bodyEn,
        severity: severity,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
      );
}

class ConsultationRequest {
  final String id;
  final CropType crop;
  final String? diseaseId;
  final String question;
  final String expertName;
  final DateTime createdAt;
  final bool queuedOffline;

  const ConsultationRequest({
    required this.id,
    required this.crop,
    this.diseaseId,
    required this.question,
    required this.expertName,
    required this.createdAt,
    this.queuedOffline = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'crop': crop.id,
        'diseaseId': diseaseId,
        'question': question,
        'expertName': expertName,
        'createdAt': createdAt.toIso8601String(),
        'queuedOffline': queuedOffline,
      };

  factory ConsultationRequest.fromJson(Map<String, dynamic> json) =>
      ConsultationRequest(
        id: json['id'] as String,
        crop: CropType.values.firstWhere(
          (c) => c.id == json['crop'],
          orElse: () => CropType.cotton,
        ),
        diseaseId: json['diseaseId'] as String?,
        question: json['question'] as String? ?? '',
        expertName: json['expertName'] as String? ?? 'Agri Extension Officer',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        queuedOffline: json['queuedOffline'] as bool? ?? true,
      );
}
