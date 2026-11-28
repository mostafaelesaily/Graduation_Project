import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:medlink/Features/Appointments/Domain/Entites/appointment.dart';
import 'package:medlink/Features/Appointments/Domain/Repos/appointments_repository.dart';
import 'package:medlink/Features/Appointments/Presentation/Cubit/appointments_state.dart';

import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Repos/provider_repository.dart';

class AppointmentsCubit extends Cubit<AppointmentsState> {
  final AppointmentsRepository appointmentsRepository;
  final ProviderRepository providerRepository;

  AppointmentsCubit({
    required this.appointmentsRepository,
    required this.providerRepository,
  }) : super(const AppointmentsState());

  int _latestLoad = 0;

  // Change the selected appointments filter.
  void changeFilter(AppointmentFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  // Fetch appointments and enrich them with provider details.
  Future<void> load() async {
    final loadId = ++_latestLoad;

    // Keep the old appointments visible while refreshing.
    if (state.appointments.isEmpty) {
      emit(state.copyWith(status: AppointmentsStatus.loading));
    }

    try {
      final appointments = await appointmentsRepository.getMyAppointments();

      final providers = await _loadProviders();

      // Ignore outdated requests.
      if (isClosed || loadId != _latestLoad) return;

      final enrichedAppointments = appointments.map((appointment) {
        final provider = providers[appointment.providerId];

        if (provider == null) return appointment;

        return appointment.withProvider(
          providerName: provider.serviceName,
          address: provider.address,
          phoneNumber: provider.phoneNumber,
        );
      }).toList();

      emit(
        state.copyWith(
          status: AppointmentsStatus.success,
          appointments: enrichedAppointments,
        ),
      );
    } catch (_) {
      if (isClosed || loadId != _latestLoad) return;

      emit(state.copyWith(status: AppointmentsStatus.failure));
    }
  }

  // Cancel an appointment.
  Future<String?> cancel(String appointmentId) {
    return _runAction(() => appointmentsRepository.cancel(appointmentId));
  }

  // Update appointment notes.
  Future<String?> updateNotes(String appointmentId, String notes) {
    return _runAction(
      () => appointmentsRepository.updateNotes(appointmentId, notes),
    );
  }

  // Execute an action and reload appointments after success.
  Future<String?> _runAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      return _getErrorMessage(e);
    }

    if (!isClosed) {
      await load();
    }

    return null;
  }

  // Load providers separately so provider failures don't
  // prevent appointments from being displayed.
  Future<Map<String, ProviderProfile>> _loadProviders() async {
    try {
      final providers = await providerRepository.getProviders(pageSize: 200);

      return {for (final provider in providers) provider.id: provider};
    } catch (_) {
      return const {};
    }
  }

  // Extract a readable backend error message.
  String _getErrorMessage(Object error) {
    final message = error.toString();

    try {
      final jsonStart = message.indexOf('{');

      if (jsonStart == -1) {
        return 'Something went wrong. Please try again.';
      }

      final data = jsonDecode(message.substring(jsonStart));

      if (data is Map && data['Message'] != null) {
        return data['Message'].toString();
      }

      return 'Something went wrong. Please try again.';
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }
}
