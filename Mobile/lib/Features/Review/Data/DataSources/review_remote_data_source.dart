import 'dart:convert';

import 'package:medlink/Core/Network/api_client.dart';
import 'package:medlink/Features/Review/Data/Models/paginated_review_model.dart';
import 'package:medlink/Features/Review/Data/Models/review_model.dart';

class ReviewRemoteDataSource {
  final ApiClient apiClient;

  ReviewRemoteDataSource({required this.apiClient});

  Future<void> addReview(
    String bookingId,
    double rating,
    String comment,
  ) async {
    final path = '/api/Review/Add';

    final response = await apiClient.post(
      path,
      body: {'bookingId': bookingId, 'rating': rating, 'comment': comment},
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Login failed: ${response.body}');
    }
  }

  Future<PaginatedReviewModel> getReviews({
    int pageSize = 10,
    int pageNumber = 1,
  }) async {
    const path = '/api/Review/MyReviews';

    final response = await apiClient.get(
      path,
      queryParameters: {
        'pageNumber': pageNumber.toString(),
        'pageSize': pageSize.toString(),
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to get reviews: ${response.body}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid review response format');
    }

    return PaginatedReviewModel.fromJson(decoded);
  }
}
