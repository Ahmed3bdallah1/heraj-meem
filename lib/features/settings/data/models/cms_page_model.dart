class CmsPageModel {
  final String id;
  final String slug;
  final String titleAr;
  final String titleEn;
  final String contentAr;
  final String contentEn;
  final String? status;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CmsPageModel({
    required this.id,
    required this.slug,
    required this.titleAr,
    required this.titleEn,
    required this.contentAr,
    required this.contentEn,
    this.status,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
  });

  String getLocalizedTitle(bool isArabic) {
    if (isArabic) {
      return titleAr.isNotEmpty ? titleAr : titleEn;
    } else {
      return titleEn.isNotEmpty ? titleEn : titleAr;
    }
  }

  String getLocalizedContent(bool isArabic) {
    if (isArabic) {
      return contentAr.isNotEmpty ? contentAr : contentEn;
    } else {
      return contentEn.isNotEmpty ? contentEn : contentAr;
    }
  }

  factory CmsPageModel.fromJson(Map<String, dynamic> json) {
    return CmsPageModel(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      titleAr: json['titleAr']?.toString() ?? '',
      titleEn: json['titleEn']?.toString() ?? '',
      contentAr: json['contentAr']?.toString() ?? '',
      contentEn: json['contentEn']?.toString() ?? '',
      status: json['status']?.toString(),
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'slug': slug,
    'titleAr': titleAr,
    'titleEn': titleEn,
    'contentAr': contentAr,
    'contentEn': contentEn,
    'status': status,
    'publishedAt': publishedAt?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

