import 'package:medlink/Features/Review/Domain/Entities/paginated_review_entity.dart';

abstract class ReviewRepository {
  Future<void> submitReview({
    required String bookingId,
    required double rating,
    required String comment,
  });

  Future<PaginatedReviewEntity> getReviews({
    int pageSize = 10,
    int pageNumber = 1,
  });
}
