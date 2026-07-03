class CourseModel {
  final String id;
  final String titleFr;
  final String titleEn;
  final String titleBm;
  final String descriptionFr;
  final String thumbnailUrl;
  final String instructorName;
  final String instructorAvatar;
  final bool isFree;
  final double priceXof;   // FCFA — West Africa
  final double priceEur;   // Europe diaspora
  final double priceUsd;   // USA diaspora
  final int lessonCount;
  final int durationMinutes;
  final String level;      // beginner | intermediate | advanced
  final List<String> languages; // ['fr', 'bm', 'en']
  final String topic;      // java | flutter | sql | web
  final double rating;
  final int enrolledCount;

  const CourseModel({
    required this.id,
    required this.titleFr,
    required this.titleEn,
    required this.titleBm,
    required this.descriptionFr,
    required this.thumbnailUrl,
    required this.instructorName,
    required this.instructorAvatar,
    required this.isFree,
    required this.priceXof,
    required this.priceEur,
    required this.priceUsd,
    required this.lessonCount,
    required this.durationMinutes,
    required this.level,
    required this.languages,
    required this.topic,
    required this.rating,
    required this.enrolledCount,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        id: json['id'],
        titleFr: json['title_fr'],
        titleEn: json['title_en'],
        titleBm: json['title_bm'] ?? json['title_fr'],
        descriptionFr: json['description_fr'],
        thumbnailUrl: json['thumbnail_url'],
        instructorName: json['instructor_name'],
        instructorAvatar: json['instructor_avatar'],
        isFree: json['is_free'],
        priceXof: (json['price_xof'] ?? 0).toDouble(),
        priceEur: (json['price_eur'] ?? 0).toDouble(),
        priceUsd: (json['price_usd'] ?? 0).toDouble(),
        lessonCount: json['lesson_count'],
        durationMinutes: json['duration_minutes'],
        level: json['level'],
        languages: List<String>.from(json['languages']),
        topic: json['topic'],
        rating: (json['rating'] ?? 0).toDouble(),
        enrolledCount: json['enrolled_count'] ?? 0,
      );

  // Returns localized title based on current app locale
  String localizedTitle(String langCode) {
    switch (langCode) {
      case 'en': return titleEn;
      case 'bm': return titleBm;
      default:   return titleFr;
    }
  }

  // Returns price string formatted for user's region
  String priceForRegion(String countryCode) {
    if (['ML','SN','CI','BF','GN','TG','BJ','NE'].contains(countryCode)) {
      return '${priceXof.toStringAsFixed(0)} FCFA';
    } else if (['FR','DE','BE','CH','LU'].contains(countryCode)) {
      return '${priceEur.toStringAsFixed(2)} €';
    } else {
      return '\$${priceUsd.toStringAsFixed(2)}';
    }
  }
}
