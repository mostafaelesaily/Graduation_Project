import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';

class ProviderDetailsModel extends ProviderDetails {
  const ProviderDetailsModel({
    required super.isVerified,
    super.type,
    super.branchName,
    super.totalBookings,
    super.bio,
    super.averageRating,
    super.totalReviews,
    super.services,
    super.workingHours,
    super.reviews,
    super.latitude,
    super.longitude,
  });

  factory ProviderDetailsModel.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) =>
        (json[key] as List? ?? const []).cast<Map<String, dynamic>>();

    final branches = list('locations');
    final locations = branches
        .where((l) => l['latitude'] != null && l['longitude'] != null)
        .toList();

    return ProviderDetailsModel(
      // 0 is "Approved" in the backend VerificationStatus enum.
      isVerified: json['verificationStatus'] == 0,
      // Same order as the backend ProviderType enum.
      type: switch (json['providerType']) {
        0 => 'Lab',
        1 => 'Hospital',
        2 => 'Clinic',
        _ => '',
      },
      branchName: branches.isEmpty ? '' : branches.first['branchName'] ?? '',
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
      bio: json['bio'] ?? '',
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      services: list('services')
          .where((s) => s['isActive'] != false)
          .map((s) => s['serviceName']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),
      workingHours: list('availability')
          .map(
            (a) => WorkingHours(
              day: (a['dayOfWeek'] as num).toInt(),
              start: a['startTime'].toString(),
              end: a['endTime'].toString(),
            ),
          )
          .toList(),
      reviews: list('reviews')
          .map(
            (r) => ProviderReview(
              patientName: r['patientUserName'] ?? '',
              rating: (r['rating'] as num?)?.toDouble() ?? 0,
              comment: r['comment'] ?? '',
              date: DateTime.tryParse(r['createdAt'] ?? ''),
            ),
          )
          .toList(),
      latitude: locations.isEmpty
          ? null
          : (locations.first['latitude'] as num).toDouble(),
      longitude: locations.isEmpty
          ? null
          : (locations.first['longitude'] as num).toDouble(),
    );
  }
}
