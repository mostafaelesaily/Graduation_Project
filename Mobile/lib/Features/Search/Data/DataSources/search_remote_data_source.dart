import 'dart:convert';

import 'package:medlink/Core/Network/api_client.dart';
import 'package:medlink/Features/Search/Data/Models/search_item_model.dart';
import 'package:medlink/Features/Search/Data/Models/search_result_model.dart';

class SearchRemoteDataSource {
  final ApiClient client;

  SearchRemoteDataSource({required this.client});

  Future<List<SearchItemModel>> search(
    String keyWord,
    int radiusInMeters,
    double latitude,
    double longitude,
    int pageNumber,
    int pageSize,
  ) async {
    const path = '/api/Search/UnifiedMedicalSearch';

    final response = await client.post(
      path,
      body: {
        "keyword": keyWord,
        "latitude": latitude,
        "longitude": longitude,
        "radiusInMeters": radiusInMeters,
        "pageNumber": pageNumber,
        "pageSize": pageSize,
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Search Failed: ${response.body}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid search response format');
    }

    final results = SearchResultModel(
      databaseProviders: decoded['results']['medlinkProviders'],
      externalProviders: decoded['results']['externalProviders'],
    );

    final databaseItems = (results.databaseProviders['items'] as List).map(
      (item) => SearchItemModel.fromJson(item as Map<String, dynamic>),
    );

    final externalItems = (results.externalProviders['items'] as List).map(
      (item) => SearchItemModel.fromJson(item as Map<String, dynamic>),
    );

    return [...databaseItems, ...externalItems];
  }
}
