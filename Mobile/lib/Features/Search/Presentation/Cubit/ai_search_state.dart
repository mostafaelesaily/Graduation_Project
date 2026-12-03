import 'package:medlink/Features/Search/Domain/Entities/ai_search_result.dart';

enum AiSearchStatus { initial, loading, success, failure }

class AiSearchState {
  final AiSearchStatus status;
  final AiSearchResult result;
  final String? errorMessage;

  const AiSearchState({
    this.status = AiSearchStatus.initial,
    this.result = const AiSearchResult(),
    this.errorMessage,
  });
}
