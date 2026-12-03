import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Core/Services/location_service.dart';
import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/ai_search_state.dart';

class AiSearchCubit extends Cubit<AiSearchState> {
  final SearchRepository searchRepository;
  final LocationService locationService;

  AiSearchCubit({
    required this.searchRepository,
    required this.locationService,
  }) : super(const AiSearchState());

  static const _radiusInMeters = 10000;

  Future<void> search(String description) async {
    final text = description.trim();

    if (text.isEmpty || state.status == AiSearchStatus.loading) return;

    emit(const AiSearchState(status: AiSearchStatus.loading));

    try {
      final position = await locationService.getCurrentLocation();

      final result = await searchRepository.aiSearch(
        text,
        position.latitude,
        position.longitude,
        _radiusInMeters,
      );

      if (isClosed) return;

      emit(AiSearchState(status: AiSearchStatus.success, result: result));
    } catch (e) {
      if (isClosed) return;

      final error = e.toString();

      emit(
        AiSearchState(
          status: AiSearchStatus.failure,
          errorMessage: error.startsWith('Exception: Location')
              ? error.replaceFirst('Exception: ', '')
              : 'Search failed. Please try again.',
        ),
      );
    }
  }
}
