import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';
import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchRepository searchRepository;

  SearchCubit({required this.searchRepository}) : super(SearchState());

  Timer? _debounce;

  void changeSearchStatus(SearchStatus status) {
    emit(state.copyWith(status: status, clearErrorMessage: true));
  }

  void search(
    String keyWord,
    double latitude,
    double longitude,
    int radiusInMeters,
    int pageNumber,
    int pageSize,
  ) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      emit(state.copyWith(status: SearchStatus.loading));

      try {
        final List<SearchItemEntity> items = await searchRepository.search(
          keyWord,
          latitude,
          longitude,
          radiusInMeters,
          pageNumber,
          pageSize,
        );

        if (!isClosed) {
          emit(state.copyWith(items: items, status: SearchStatus.succeeded));
        }
      } catch (e) {
        if (!isClosed) {
          emit(
            state.copyWith(
              errorMessage: e.toString(),
              status: SearchStatus.failed,
            ),
          );
        }
      }
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
