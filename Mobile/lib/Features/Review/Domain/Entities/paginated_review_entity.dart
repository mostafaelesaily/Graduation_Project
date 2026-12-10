import 'review_entity.dart';

class PaginatedReviewEntity {
  final List<ReviewEntity> data;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  const PaginatedReviewEntity({
    required this.data,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });
}
