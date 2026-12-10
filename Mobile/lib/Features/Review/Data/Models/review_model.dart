import 'package:medlink/Features/Review/Domain/Entities/review_entity.dart';

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.reviewId,
    required super.rating,
    required super.comment,
    required super.createdAt,
    required super.providerId,
    required super.patientId,
    required super.providerName,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      reviewId: json['reviewId'] as String,
      rating: json['rating'] as double,
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      providerId: json['providerId'] as String,
      patientId: json['patientId'] as String,
      providerName: json['providerName'] as String? ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reviewId': reviewId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'providerId': providerId,
      'patientId': patientId,
      'providerName': providerName,
    };
  }
}
