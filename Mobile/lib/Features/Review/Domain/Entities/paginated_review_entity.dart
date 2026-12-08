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

  double get averageRating {
    if (data.isEmpty) return 0;

    final totalRating = data.fold<int>(0, (sum, review) => sum + review.rating);

    return totalRating / data.length;
  }
}
