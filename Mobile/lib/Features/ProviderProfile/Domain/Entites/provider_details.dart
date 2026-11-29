/// The extra data of GET /api/ProviderProfile/{id}.
class ProviderDetails {
  final bool isVerified;
  final String type;
  final String branchName;
  final int totalBookings;
  final String bio;
  final double averageRating;
  final int totalReviews;
  final List<String> services;
  final List<WorkingHours> workingHours;
  final List<ProviderReview> reviews;
  final double? latitude;
  final double? longitude;

  const ProviderDetails({
    required this.isVerified,
    this.type = '',
    this.branchName = '',
    this.totalBookings = 0,
    this.bio = '',
    this.averageRating = 0,
    this.totalReviews = 0,
    this.services = const [],
    this.workingHours = const [],
    this.reviews = const [],
    this.latitude,
    this.longitude,
  });
}

class WorkingHours {
  /// 0 is Sunday, as in the backend.
  final int day;
  final String start;
  final String end;

  const WorkingHours({
    required this.day,
    required this.start,
    required this.end,
  });
}

class ProviderReview {
  final String patientName;
  final double rating;
  final String comment;
  final DateTime? date;

  const ProviderReview({
    required this.patientName,
    required this.rating,
    this.comment = '',
    this.date,
  });
}
