import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Core/Services/location_service.dart';
import 'package:medlink/Features/Home/Presentation/Cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final LocationService locationService;
  HomeCubit(this.locationService) : super(const HomeState());

  void changeHomeStatus({HomeStatus? status, String? searchQuery}) {
    emit(
      state.copyWith(
        status: status,
        searchQuery: searchQuery,
        clearError: true,
      ),
    );
  }

  Future<void> search() async {
    try {
      final position = await locationService.getCurrentLocation();

      emit(state.copyWith(status: HomeStatus.search, location: position));
    } catch (e) {
      emit(state.copyWith(status: HomeStatus.home, errorMessage: e.toString()));
    }
  }
}
