/// Exam Model
///
/// Represents an exam/quiz tenant with configuration and branding
class Exam {
  final String id;
  final String name;
  final String slug;
  final Map<String, dynamic>? branding;
  final Map<String, dynamic>? config;
  final bool isActive;

  Exam({
    required this.id,
    required this.name,
    required this.slug,
    this.branding,
    this.config,
    required this.isActive,
  });

  factory Exam.fromJson(Map<String, dynamic> json) {
    String safeString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is Map) {
        return value['id']?.toString() ??
            value['_id']?.toString() ??
            value['\$oid']?.toString() ??
            value.toString();
      }
      return value.toString();
    }

    return Exam(
      id: safeString(json['_id'] ?? json['id']),
      name: safeString(json['name']),
      slug: safeString(json['slug']),
      branding: json['branding'] as Map<String, dynamic>?,
      config: json['config'] as Map<String, dynamic>?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'slug': slug,
      if (branding != null) 'branding': branding,
      if (config != null) 'config': config,
      'isActive': isActive,
    };
  }

  @override
  String toString() =>
      'Exam(id: $id, name: $name, slug: $slug, isActive: $isActive)';

  Exam copyWith({
    String? id,
    String? name,
    String? slug,
    Map<String, dynamic>? branding,
    Map<String, dynamic>? config,
    bool? isActive,
  }) {
    return Exam(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      branding: branding ?? this.branding,
      config: config ?? this.config,
      isActive: isActive ?? this.isActive,
    );
  }
}

class Subject {
  final String id;
  final String name;
  final String slug;
  final double weightage;

  Subject({
    required this.id,
    required this.name,
    required this.slug,
    required this.weightage,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    String safeString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is Map) {
        return value['id']?.toString() ??
            value['_id']?.toString() ??
            value['\$oid']?.toString() ??
            value.toString();
      }
      return value.toString();
    }

    return Subject(
      id: safeString(json['_id'] ?? json['id']),
      name: safeString(json['name']),
      slug: safeString(json['slug']),
      weightage: (json['weightage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'slug': slug,
      'weightage': weightage,
    };
  }
}

