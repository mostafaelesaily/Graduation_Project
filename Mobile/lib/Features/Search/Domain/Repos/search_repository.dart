import 'package:medlink/Features/Search/Domain/Entities/ai_search_result.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';

abstract class SearchRepository {
  Future<List<SearchItemEntity>> search(
    String keyWord,
    double latitude,
    double longitude,
    int radiusInMeters,
    int pageNumber,
    int pageSize,
  );

  Future<AiSearchResult> aiSearch(
    String description,
    double latitude,
    double longitude,
    int radiusInMeters,
  );
}
