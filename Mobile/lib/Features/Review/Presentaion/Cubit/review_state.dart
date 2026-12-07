import 'package:medlink/Features/Review/Domain/Entities/paginated_review_entity.dart';

enum ReviewStatus { initial, submitting, success, failure }

enum ReviewsFetchStatus { initial, loading, success, failure }

class ReviewState {
  final int rating;
  final String comment;

  final ReviewStatus status;
  final ReviewsFetchStatus fetchStatus;

  final PaginatedReviewEntity? reviews;

  final String? errorMessage;
  final String? fetchErrorMessage;

  const ReviewState({
    this.rating = 0,
    this.comment = '',
    this.status = ReviewStatus.initial,
    this.fetchStatus = ReviewsFetchStatus.initial,
    this.reviews,
    this.errorMessage,
    this.fetchErrorMessage,
  });

  ReviewState copyWith({
    int? rating,
    String? comment,
    ReviewStatus? status,
    ReviewsFetchStatus? fetchStatus,
    PaginatedReviewEntity? reviews,
    String? errorMessage,
    String? fetchErrorMessage,
    bool clearError = false,
    bool clearFetchError = false,
  }) {
    return ReviewState(
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      status: status ?? this.status,
      fetchStatus: fetchStatus ?? this.fetchStatus,
      reviews: reviews ?? this.reviews,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      fetchErrorMessage: clearFetchError
          ? null
          : fetchErrorMessage ?? this.fetchErrorMessage,
    );
  }
}
