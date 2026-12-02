import 'package:medlink/Features/PatientProfile/Domain/Entites/patient_profile.dart';

enum PatientProfileStatus { loading, success, failure }

class PatientProfileState {
  final PatientProfileStatus status;
  final PatientProfile? profile;
  final String? errorMessage;

  const PatientProfileState({
    this.status = PatientProfileStatus.loading,
    this.profile,
    this.errorMessage,
  });
}
