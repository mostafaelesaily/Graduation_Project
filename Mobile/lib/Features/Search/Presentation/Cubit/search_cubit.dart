import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Features/Search/Data/Models/search_item_model.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';
import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchRepository searchRepository;
  SearchCubit({required this.searchRepository}) : super(SearchState());

  void changeSearchStatus(SearchStatus status) {
    emit(state.copyWith(status: status, clearErrorMessage: true));
  }

  Future<void> search(
    keyWord,
    latitude,
    longitude,
    radiusInMeters,
    pageNumber,
    pageSize,
  ) async {
    emit(state.copyWith(status: SearchStatus.loading));
    try {
      List<SearchItemEntity> items = await searchRepository.search(
        keyWord,
        latitude,
        longitude,
        radiusInMeters,
        pageNumber,
        pageSize,
      );

      emit(state.copyWith(items: items, status: SearchStatus.succeeded));
      debugPrint('''
========== SEARCH DEBUG ==========
Keyword: $keyWord
Latitude: $latitude
Longitude: $longitude
Radius: $radiusInMeters meters
Page Number: $pageNumber
Page Size: $pageSize
==================================
''');
    } catch (e) {
      emit(
        state.copyWith(errorMessage: e.toString(), status: SearchStatus.failed),
      );
    }
  }
}
