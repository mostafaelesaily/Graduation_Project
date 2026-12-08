import 'package:medlink/Features/PatientProfile/Domain/Entites/patient_profile.dart';

abstract class PatientProfileRepository {
  Future<PatientProfile> getMyProfile();
  Future<PatientProfile> updateMyProfile({
    required String userName,
    required String phoneNumber,
    required String preferredLanguage,
  });
  // Future<PatientProfile> getProfileById(String id);
}
