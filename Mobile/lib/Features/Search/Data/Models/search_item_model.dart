import '../../Domain/Entities/search_item_entity.dart';

class SearchItemModel extends SearchItemEntity {
  const SearchItemModel({
    super.id,
    required super.name,
    required super.specialty,
    super.type,
    super.category,
    super.address,
    super.phone,
    super.rating,
    super.reviewsCount,
    super.distance,
    super.isVerified,
    super.imageUrl,
    super.workingHours,
    super.googleMapsUrl,
    super.source,
  });

  factory SearchItemModel.fromJson(Map<String, dynamic> json) {
    return SearchItemModel(
      id: json['id']?.toString(),
      name: json['name']?.toString() ?? '',

      // Internal providers use specialty; external providers use category.
      specialty:
          json['specialty']?.toString() ?? json['category']?.toString() ?? '',

      type: json['type']?.toString(),
      category: json['category']?.toString(),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),

      rating: (json['rating'] as num?)?.toDouble(),
      reviewsCount: (json['reviewsCount'] as num?)?.toInt(),
      distance: (json['distance'] as num?)?.toDouble(),
      isVerified: json['isVerified'] as bool?,

      imageUrl: json['imageUrl']?.toString(),
      workingHours: json['workingHours']?.toString(),
      googleMapsUrl: json['googleMapsUrl']?.toString(),
      source: json['source']?.toString(),
    );
  }
}
