import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Features/PatientProfile/Domain/Repos/patient_profile_repository.dart';
import 'package:medlink/Features/PatientProfile/Presentation/Cubit/patient_profile_state.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  final PatientProfileRepository repository;

  PatientProfileCubit({required this.repository})
    : super(const PatientProfileState());

  Future<void> load() async {
    // Keep the old profile visible while refreshing.
    if (state.profile == null) {
      emit(const PatientProfileState());
    }

    try {
      final profile = await repository.getMyProfile();
      if (isClosed) return;

      emit(
        PatientProfileState(
          status: PatientProfileStatus.success,
          profile: profile,
        ),
      );
    } catch (e) {
      // A failed refresh keeps showing what was loaded before.
      if (isClosed || state.profile != null) return;

      emit(
        PatientProfileState(
          status: PatientProfileStatus.failure,
          errorMessage: _getErrorMessage(e),
        ),
      );
    }
  }

  /// Returns an error message, or null when the profile was saved.
  Future<String?> save({
    required String userName,
    required String phoneNumber,
    required String preferredLanguage,
  }) async {
    try {
      final profile = await repository.updateMyProfile(
        userName: userName,
        phoneNumber: phoneNumber,
        preferredLanguage: preferredLanguage,
      );

      if (!isClosed) {
        emit(
          PatientProfileState(
            status: PatientProfileStatus.success,
            profile: profile,
          ),
        );
      }

      return null;
    } catch (e) {
      return _getErrorMessage(e);
    }
  }

  // Extract a readable backend error message.
  String _getErrorMessage(Object error) {
    final message = error.toString();

    if (message.contains('(403)')) {
      return 'This page is available for patient accounts only.';
    }

    try {
      final jsonStart = message.indexOf('{');

      if (jsonStart != -1) {
        final data = jsonDecode(message.substring(jsonStart));

        if (data is Map && data['Message'] != null) {
          return data['Message'].toString();
        }
      }
    } catch (_) {
      // Not a JSON body, the generic message below is used.
    }

    return 'Something went wrong. Please try again.';
  }
}
