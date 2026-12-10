class ReviewEntity {
  final String reviewId;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final String providerId;
  final String patientId;
  final String providerName;

  const ReviewEntity({
    required this.reviewId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.providerId,
    required this.patientId,
    required this.providerName,
  });
}
