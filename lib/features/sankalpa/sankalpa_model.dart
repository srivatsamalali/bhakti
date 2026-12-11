import 'dart:convert';

class SankalpaModel {
  final String id;
  final String title;
  final String intention;
  final int targetDays;
  final int completedDays;
  final String? lastCompletedDate; // 'YYYY-MM-DD'
  final int currentStreak;
  final String startDate;
  final String category; // 'pooja', 'japa', 'stotra', 'general'
  final bool isActive;

  const SankalpaModel({
    required this.id,
    required this.title,
    required this.intention,
    required this.targetDays,
    this.completedDays = 0,
    this.lastCompletedDate,
    this.currentStreak = 0,
    required this.startDate,
    this.category = 'general',
    this.isActive = true,
  });

  bool get isCompletedToday {
    if (lastCompletedDate == null) return false;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return lastCompletedDate == today;
  }

  double get progressPercentage {
    if (targetDays <= 0) return 0.0;
    return (completedDays / targetDays).clamp(0.0, 1.0);
  }

  bool get isVowFulfilled => completedDays >= targetDays;

  String get spiritualBadge => getSpiritualBadge('en');

  String getSpiritualBadge(String lang) {
    if (completedDays >= 48) {
      switch (lang) {
        case 'kn': return 'ತಪಸ್ವಿ (ಮಹಾ ಸಾಧಕ)';
        case 'mr': return 'तपस्वी (महा साधक)';
        case 'hi': return 'तपस्वी (महा साधक)';
        case 'te': return 'తపస్వి (మహా సాధకుడు)';
        case 'ta': return 'தபஸ்வி (மகா சாதகர்)';
        case 'ml': return 'തപസ്വി (മഹാ സാധകൻ)';
        default: return 'Tapasvi (Maha Sadhaka)';
      }
    } else if (completedDays >= 21) {
      switch (lang) {
        case 'kn': return 'ನಿಯಮ ಪಾಲಕ (ನಿಷ್ಠಾವಂತ ಭಕ್ತ)';
        case 'mr': return 'नियम पालक (निष्ठित भक्त)';
        case 'hi': return 'नियम पालक (निष्ठित भक्त)';
        case 'te': return 'నియమ పాలక (నిష్ఠావంతుడు)';
        case 'ta': return 'நியம பாலகர் (ஒழுங்கான பக்தர்)';
        case 'ml': return 'നിയമ പാലകൻ (നിഷ്ഠയുള്ള ഭക്തൻ)';
        default: return 'Niyama Palaka (Disciplined Devotee)';
      }
    } else if (completedDays >= 7) {
      switch (lang) {
        case 'kn': return 'ಸಾಧಕ (ದೀಕ್ಷಿತ)';
        case 'mr': return 'साधक (दीक्षित)';
        case 'hi': return 'साधक (दीक्षित)';
        case 'te': return 'సాధకుడు (దీక్షితుడు)';
        case 'ta': return 'சாதகர் (தீட்சை பெற்றவர்)';
        case 'ml': return 'സാധകൻ (ദീക്ഷിതൻ)';
        default: return 'Sadhaka (Initiated)';
      }
    } else if (isVowFulfilled) {
      switch (lang) {
        case 'kn': return 'ಸಂಕಲ್ಪ ಸಿದ್ಧ (ಪೂರ್ಣ ಸಾಧಕ)';
        case 'mr': return 'संकल्प सिद्ध (पूर्ण साधक)';
        case 'hi': return 'संकल्प सिद्ध (पूर्ण साधक)';
        case 'te': return 'సంకల్ప సిద్ధుడు';
        case 'ta': return 'சங்கல்ப சித்தர்';
        case 'ml': return 'സങ്കല്പ സിദ്ധൻ';
        default: return 'Sankalpa Siddha (Fulfilled)';
      }
    } else {
      switch (lang) {
        case 'kn': return 'ಆರಂಭಕ (ಜಿಜ್ಞಾಸು)';
        case 'mr': return 'आरंभक (जिज्ञासू)';
        case 'hi': return 'आरंभक (जिज्ञासु)';
        case 'te': return 'ఆరంభకుడు (జిజ్ఞాసి)';
        case 'ta': return 'ஆரம்பகர் (ஆர்வலர்)';
        case 'ml': return 'ആരംഭകൻ (അന്വേഷി)';
        default: return 'Aarambhaka (Seeker)';
      }
    }
  }

  SankalpaModel copyWith({
    String? id,
    String? title,
    String? intention,
    int? targetDays,
    int? completedDays,
    String? lastCompletedDate,
    int? currentStreak,
    String? startDate,
    String? category,
    bool? isActive,
  }) {
    return SankalpaModel(
      id: id ?? this.id,
      title: title ?? this.title,
      intention: intention ?? this.intention,
      targetDays: targetDays ?? this.targetDays,
      completedDays: completedDays ?? this.completedDays,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      currentStreak: currentStreak ?? this.currentStreak,
      startDate: startDate ?? this.startDate,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'intention': intention,
      'targetDays': targetDays,
      'completedDays': completedDays,
      'lastCompletedDate': lastCompletedDate,
      'currentStreak': currentStreak,
      'startDate': startDate,
      'category': category,
      'isActive': isActive,
    };
  }

  factory SankalpaModel.fromMap(Map<String, dynamic> map) {
    return SankalpaModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      intention: map['intention'] ?? '',
      targetDays: map['targetDays'] ?? 21,
      completedDays: map['completedDays'] ?? 0,
      lastCompletedDate: map['lastCompletedDate'],
      currentStreak: map['currentStreak'] ?? 0,
      startDate: map['startDate'] ?? DateTime.now().toIso8601String().substring(0, 10),
      category: map['category'] ?? 'general',
      isActive: map['isActive'] ?? true,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory SankalpaModel.fromJson(String source) =>
      SankalpaModel.fromMap(jsonDecode(source));
}
