import 'package:medlink/Features/Review/Data/DataSources/review_remote_data_source.dart';
import 'package:medlink/Features/Review/Domain/Entities/paginated_review_entity.dart';
import 'package:medlink/Features/Review/Domain/Repos/review_repository.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remoteDataSource;

  ReviewRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> submitReview({
    required String bookingId,
    required double rating,
    required String comment,
  }) async {
    await remoteDataSource.addReview(bookingId, rating, comment);
  }

  @override
  Future<PaginatedReviewEntity> getReviews({
    int pageSize = 10,
    int pageNumber = 1,
  }) async {
    return await remoteDataSource.getReviews(
      pageSize: pageSize,
      pageNumber: pageNumber,
    );
  }
}
