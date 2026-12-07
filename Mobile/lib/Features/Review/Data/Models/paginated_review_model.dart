import 'package:medlink/Features/Review/Data/Models/review_model.dart';
import 'package:medlink/Features/Review/Domain/Entities/paginated_review_entity.dart';

class PaginatedReviewModel extends PaginatedReviewEntity {
  const PaginatedReviewModel({
    required super.data,
    required super.pageNumber,
    required super.pageSize,
    required super.totalCount,
    required super.totalPages,
  });

  factory PaginatedReviewModel.fromJson(Map<String, dynamic> json) {
    return PaginatedReviewModel(
      data: (json['data'] as List<dynamic>)
          .map((item) => ReviewModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      pageNumber: json['pageNumber'] as int,
      pageSize: json['pageSize'] as int,
      totalCount: json['totalCount'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
