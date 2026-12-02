import 'package:medlink/Features/PatientProfile/Data/datasources/patient_profile_remote_data_source.dart';
import 'package:medlink/Features/PatientProfile/Domain/Entites/patient_profile.dart';
import 'package:medlink/Features/PatientProfile/Domain/Repos/patient_profile_repository.dart';

class PatientProfileRepositoryImpl implements PatientProfileRepository {
  final PatientProfileRemoteDataSource remoteDataSource;

  PatientProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PatientProfile> getMyProfile() => remoteDataSource.getMyProfile();

  @override
  Future<PatientProfile> updateMyProfile({
    required String userName,
    required String phoneNumber,
    required String preferredLanguage,
  }) => remoteDataSource.updateMyProfile(
    userName: userName,
    phoneNumber: phoneNumber,
    preferredLanguage: preferredLanguage,
  );
}
