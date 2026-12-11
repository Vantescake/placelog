import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/painting.dart';

/// Категорія закладу: назва, назва в множині (для чипів фільтра)
/// і градієнт-заглушка, поки фото не завантажилось або його немає.
enum PlaceCategory {
  cafe('Кав’ярня', 'Кав’ярні', [Color(0xFFD2A57E), Color(0xFF8E5A3C)]),
  restaurant('Ресторан', 'Ресторани', [Color(0xFFD9B77E), Color(0xFF7A5B2E)]),
  bar('Бар', 'Бари', [Color(0xFF8FA39E), Color(0xFF3F5560)]),
  pizzeria('Піцерія', 'Піцерії', [Color(0xFFE3907A), Color(0xFFB04A31)]),
  sushi('Суші', 'Суші', [Color(0xFFA9C08A), Color(0xFF4E6B3A)]),
  other('Інше', 'Інше', [Color(0xFF9A93B8), Color(0xFF4B4566)]);

  final String label;
  final String plural;
  final List<Color> gradient;

  const PlaceCategory(this.label, this.plural, this.gradient);
}

/// Фото закладу: файл лежить у хмарному сховищі (Supabase Storage),
/// а в Firestore зберігаються його метадані (FR-09).
class PlacePhoto {
  /// Публічне посилання для показу.
  final String url;

  /// Шлях у bucket (`users/<uid>/places/…jpg`); порожній для зовнішніх фото.
  final String path;

  /// Розмір у байтах і MIME-тип файлу.
  final int size;
  final String contentType;
  final DateTime? uploadedAt;

  const PlacePhoto({
    required this.url,
    this.path = '',
    this.size = 0,
    this.contentType = 'image/jpeg',
    this.uploadedAt,
  });

  /// Чи лежить файл у нашому сховищі (тоді його треба видаляти разом із записом).
  bool get isStored => path.isNotEmpty;

  Map<String, Object?> toMap() => {
    'url': url,
    'path': path,
    'size': size,
    'contentType': contentType,
    'uploadedAt': uploadedAt?.toIso8601String(),
  };

  factory PlacePhoto.fromMap(Map<String, Object?> map) => PlacePhoto(
    url: map['url'] as String,
    path: map['path'] as String? ?? '',
    size: (map['size'] as num?)?.toInt() ?? 0,
    contentType: map['contentType'] as String? ?? 'image/jpeg',
    uploadedAt: DateTime.tryParse(map['uploadedAt'] as String? ?? ''),
  );
}

/// Відвіданий заклад: основна сутність застосунку (FR-07 – FR-09).
class Place {
  static const maxPhotos = 10;

  /// Порожній [id] означає новий заклад, який ще не збережено.
  final String id;
  final String name;
  final String address;
  final PlaceCategory category;
  final DateTime visitDate;

  /// Особиста оцінка від 1 до 5.
  final int rating;
  final String notes;
  final List<PlacePhoto> photos;

  const Place({
    this.id = '',
    required this.name,
    required this.address,
    required this.category,
    required this.visitDate,
    required this.rating,
    this.notes = '',
    this.photos = const [],
  });

  bool get isNew => id.isEmpty;

  /// Місто — остання частина адреси («вул. Руська, 12, Львів» → «Львів»).
  String get city => address.split(',').last.trim();

  /// Посилання на перше фото (обкладинка картки) або `null`.
  String? get coverUrl => photos.isEmpty ? null : photos.first.url;

  Place copyWith({
    String? id,
    String? name,
    String? address,
    PlaceCategory? category,
    DateTime? visitDate,
    int? rating,
    String? notes,
    List<PlacePhoto>? photos,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      category: category ?? this.category,
      visitDate: visitDate ?? this.visitDate,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      photos: photos ?? this.photos,
    );
  }

  // ---------- Cloud Firestore ----------

  /// Поля документа `users/{uid}/places/{placeId}`. Id не зберігається
  /// в полях: він є ідентифікатором самого документа.
  Map<String, Object?> toFirestore() => {
    'name': name,
    'nameLower': name.toLowerCase(),
    'address': address,
    'category': category.name,
    'visitDate': Timestamp.fromDate(visitDate),
    'rating': rating,
    'notes': notes,
    'photos': [for (final p in photos) p.toMap()],
  };

  factory Place.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Place(
      id: doc.id,
      name: data['name'] as String? ?? '',
      address: data['address'] as String? ?? '',
      category:
          PlaceCategory.values.asNameMap()[data['category']] ??
          PlaceCategory.other,
      visitDate: (data['visitDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      rating: (data['rating'] as num?)?.toInt() ?? 1,
      notes: data['notes'] as String? ?? '',
      photos: [
        for (final p in data['photos'] as List? ?? const [])
          PlacePhoto.fromMap(Map<String, Object?>.from(p as Map)),
      ],
    );
  }

  // ---------- локальне JSON-сховище (демо-режим і тести) ----------

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'category': category.name,
    'visitDate': visitDate.toIso8601String(),
    'rating': rating,
    'notes': notes,
    'photos': [for (final p in photos) p.toMap()],
  };

  factory Place.fromJson(Map<String, Object?> json) => Place(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String? ?? '',
    category:
        PlaceCategory.values.asNameMap()[json['category']] ??
        PlaceCategory.other,
    visitDate: DateTime.parse(json['visitDate'] as String),
    rating: json['rating'] as int,
    notes: json['notes'] as String? ?? '',
    photos: [
      for (final p in json['photos'] as List? ?? const [])
        p is String
            ? PlacePhoto(url: p)
            : PlacePhoto.fromMap(Map<String, Object?>.from(p as Map)),
    ],
  );
}
