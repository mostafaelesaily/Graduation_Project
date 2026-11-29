class SearchItemEntity {
  final String? id;
  final String name;
  final String specialty;
  final String? type;
  final String? category;
  final String? address;
  final String? phone;

  final double? rating;
  final int? reviewsCount;
  final double? distance;
  final bool? isVerified;

  final String? imageUrl;
  final String? workingHours;
  final String? googleMapsUrl;
  final String? source;

  const SearchItemEntity({
    this.id,
    required this.name,
    required this.specialty,
    this.type,
    this.category,
    this.address,
    this.phone,
    this.rating,
    this.reviewsCount,
    this.distance,
    this.isVerified,
    this.imageUrl,
    this.workingHours,
    this.googleMapsUrl,
    this.source,
  });
}
