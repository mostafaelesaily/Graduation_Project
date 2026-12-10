import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Features/Review/Domain/Entities/paginated_review_entity.dart';
import 'package:medlink/Features/Review/Domain/Repos/review_repository.dart';
import 'package:medlink/Features/Review/Presentaion/Cubit/review_state.dart';

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewRepository reviewRepository;

  ReviewCubit(this.reviewRepository) : super(const ReviewState());

  // ---------------- RATING ----------------

  void selectRating(int rating) {
    if (state.status == ReviewStatus.submitting) return;
    if (rating < 1 || rating > 5) return;

    emit(state.copyWith(rating: rating, clearError: true));
  }

  // ---------------- COMMENT ----------------

  void updateComment(String comment) {
    if (state.status == ReviewStatus.submitting) return;

    emit(state.copyWith(comment: comment, clearError: true));
  }

  // ---------------- ADD REVIEW ----------------

  Future<void> submitReview({required String bookingId}) async {
    if (state.rating == 0 || state.status == ReviewStatus.submitting) {
      return;
    }

    emit(state.copyWith(status: ReviewStatus.submitting, clearError: true));

    try {
      await reviewRepository.submitReview(
        bookingId: bookingId,
        rating: state.rating.toDouble(),
        comment: state.comment.trim(),
      );

      emit(state.copyWith(status: ReviewStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ReviewStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // ---------------- GET REVIEWS ----------------

  Future<void> getReviews({int pageSize = 10, int pageNumber = 0}) async {
    if (state.fetchStatus == ReviewsFetchStatus.loading) return;

    emit(
      state.copyWith(
        fetchStatus: ReviewsFetchStatus.loading,
        clearFetchError: true,
      ),
    );

    try {
      final reviews = await reviewRepository.getReviews(
        pageSize: pageSize,
        pageNumber: pageNumber,
      );

      emit(
        state.copyWith(
          reviews: reviews,
          fetchStatus: ReviewsFetchStatus.success,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          fetchStatus: ReviewsFetchStatus.failure,
          fetchErrorMessage: e.toString(),
        ),
      );
    }
  }

  // ---------------- LOAD MORE REVIEWS ----------------

  Future<void> loadMoreReviews() async {
    final currentReviews = state.reviews;

    if (currentReviews == null ||
        state.fetchStatus == ReviewsFetchStatus.loading ||
        currentReviews.pageNumber >= currentReviews.totalPages - 1) {
      return;
    }

    emit(
      state.copyWith(
        fetchStatus: ReviewsFetchStatus.loading,
        clearFetchError: true,
      ),
    );

    try {
      final nextPage = currentReviews.pageNumber + 1;

      final newReviews = await reviewRepository.getReviews(
        pageSize: currentReviews.pageSize,
        pageNumber: nextPage,
      );

      final updatedReviews = PaginatedReviewEntity(
        data: [...currentReviews.data, ...newReviews.data],
        pageNumber: newReviews.pageNumber,
        pageSize: newReviews.pageSize,
        totalCount: newReviews.totalCount,
        totalPages: newReviews.totalPages,
      );

      emit(
        state.copyWith(
          reviews: updatedReviews,
          fetchStatus: ReviewsFetchStatus.success,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          fetchStatus: ReviewsFetchStatus.failure,
          fetchErrorMessage: e.toString(),
        ),
      );
    }
  }

  // ---------------- RESET ----------------

  void reset() {
    emit(const ReviewState());
  }
}
