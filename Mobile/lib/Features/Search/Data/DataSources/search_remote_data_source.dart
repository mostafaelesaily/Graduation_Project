import 'dart:convert';

import 'package:medlink/Core/Network/api_client.dart';
import 'package:medlink/Features/ProviderProfile/Data/models/provider_profile_model.dart';
import 'package:medlink/Features/Search/Data/Models/search_item_model.dart';
import 'package:medlink/Features/Search/Data/Models/search_result_model.dart';
import 'package:medlink/Features/Search/Domain/Entities/ai_search_result.dart';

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

    print(decoded);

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

  /// The backend turns the description into keywords and then searches.
  Future<AiSearchResult> aiSearch(
    String description,
    double latitude,
    double longitude,
    int radiusInMeters,
  ) async {
    const path = '/api/Search/AISearch';

    final response = await client.post(
      path,
      body: {
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'radiusInMeters': radiusInMeters,
        'pageNumber': 1,
        'pageSize': 10,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('AI search failed: ${response.body}');
    }

    final decoded = jsonDecode(response.body);
    final metadata = decoded['metadata'];
    final internal = decoded['results']['medlinkProviders']['items'] as List;
    final external = decoded['results']['externalProviders']['items'] as List;

    // A failed source is only an error when the other one has nothing to show.
    if (internal.isEmpty &&
        external.isEmpty &&
        (metadata['internalSearchSucceeded'] == false ||
            metadata['externalSearchSucceeded'] == false)) {
      throw Exception('AI search failed');
    }

    return AiSearchResult(
      providers: internal
          .map((item) => ProviderProfileModel.fromJson(item))
          .toList(),
      externalPlaces: external
          .map((item) => SearchItemModel.fromJson(item))
          .toList(),
    );
  }
}
