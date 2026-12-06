import 'package:medlink/Features/Search/Data/DataSources/search_remote_data_source.dart';
import 'package:medlink/Features/Search/Domain/Entities/ai_search_result.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';
import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource searchRemoteDataSource;

  SearchRepositoryImpl({required this.searchRemoteDataSource});

  @override
  Future<List<SearchItemEntity>> search(
    String keyWord,
    double latitude,
    double longitude,
    int radiusInMeters,
    int pageNumber,
    int pageSize,
  ) async {
    return await searchRemoteDataSource.search(
      keyWord,
      radiusInMeters,
      latitude,
      longitude,
      pageNumber,
      pageSize,
    );
  }

  @override
  Future<AiSearchResult> aiSearch(
    String description,
    double latitude,
    double longitude,
    int radiusInMeters,
  ) {
    return searchRemoteDataSource.aiSearch(
      description,
      latitude,
      longitude,
      radiusInMeters,
    );
  }
}
