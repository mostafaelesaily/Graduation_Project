import 'package:geolocator/geolocator.dart';

enum HomeStatus { home, search, aiSearch }

class HomeState {
  final HomeStatus status;
  final String searchQuery;
  final Position? location;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.home,
    this.searchQuery = '',
    this.location,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    String? searchQuery,
    Position? location,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      searchQuery: searchQuery ?? this.searchQuery,
      location: location ?? this.location,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
