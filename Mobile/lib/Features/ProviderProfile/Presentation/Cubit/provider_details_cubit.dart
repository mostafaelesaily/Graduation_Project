import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Repos/provider_repository.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/Cubit/provider_details_state.dart';

class ProviderDetailsCubit extends Cubit<ProviderDetailsState> {
  final ProviderRepository providerRepository;
  final String providerId;

  ProviderDetailsCubit({
    required this.providerRepository,
    required this.providerId,
  }) : super(const ProviderDetailsState());

  Future<void> load() async {
    emit(const ProviderDetailsState());

    try {
      final details = await providerRepository.getDetails(providerId);
      if (isClosed) return;

      _emitSuccess(details);

      final distance = await _distanceTo(details);
      if (isClosed) return;
      if (distance != null) _emitSuccess(details, distance: distance);

      final nextSlot = await _findNextSlot(details.workingHours);
      if (isClosed || nextSlot == null) return;

      _emitSuccess(details, distance: distance, nextSlot: nextSlot);
    } catch (_) {
      if (isClosed) return;

      emit(const ProviderDetailsState(status: ProviderDetailsStatus.failure));
    }
  }

  void _emitSuccess(
    ProviderDetails details, {
    double? distance,
    DateTime? nextSlot,
  }) {
    emit(
      ProviderDetailsState(
        status: ProviderDetailsStatus.success,
        details: details,
        distanceInKm: distance,
        nextSlot: nextSlot,
      ),
    );
  }

  /// The first free half hour inside the working hours of the next two weeks.
  /// Gives up after a few taken times to avoid flooding the server.
  Future<DateTime?> _findNextSlot(List<WorkingHours> hours) async {
    final now = DateTime.now();
    var checks = 0;

    try {
      for (var offset = 0; offset < 14; offset++) {
        final day = DateTime(now.year, now.month, now.day + offset);
        final ranges =
            hours.where((h) => h.day == day.weekday % 7).toList()
              ..sort((a, b) => a.start.compareTo(b.start));

        for (final range in ranges) {
          final end = _timeOn(day, range.end);

          for (
            var slot = _timeOn(day, range.start);
            slot.isBefore(end);
            slot = slot.add(const Duration(minutes: 30))
          ) {
            if (!slot.isAfter(now)) continue;
            if (isClosed || checks++ == 20) return null;

            if (await providerRepository.isSlotAvailable(providerId, slot)) {
              return slot;
            }
          }
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  DateTime _timeOn(DateTime day, String time) {
    final parts = time.split(':');

    return DateTime(
      day.year,
      day.month,
      day.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  /// Never asks for permission here, the distance is only shown if the
  /// location is already allowed.
  Future<double?> _distanceTo(ProviderDetails details) async {
    final latitude = details.latitude;
    final longitude = details.longitude;
    if (latitude == null || longitude == null) return null;

    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }

      final position = await Geolocator.getLastKnownPosition();
      if (position == null) return null;

      return Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            latitude,
            longitude,
          ) /
          1000;
    } catch (_) {
      return null;
    }
  }
}
