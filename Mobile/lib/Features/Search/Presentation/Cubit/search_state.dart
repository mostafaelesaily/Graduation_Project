import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';

enum SearchStatus { initial, loading, succeeded, failed }

class SearchState {
  final List<SearchItemEntity> items;
  final SearchStatus status;
  final String? errorMessage;
  SearchState({
    this.items = const [],
    this.status = SearchStatus.initial,
    this.errorMessage,
  });

  SearchState copyWith({
    List<SearchItemEntity>? items,
    SearchStatus? status,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return SearchState(
      items: items ?? this.items,
      status: status ?? this.status,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}
