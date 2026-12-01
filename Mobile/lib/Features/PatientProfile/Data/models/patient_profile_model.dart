import 'package:medlink/Features/PatientProfile/Domain/Entites/patient_profile.dart';

/// The body of GET and PUT /api/PatientProfile/me.
class PatientProfileModel extends PatientProfile {
  const PatientProfileModel({
    required super.userName,
    required super.email,
    required super.phoneNumber,
    required super.preferredLanguage,
    required super.isActive,
  });

  factory PatientProfileModel.fromJson(Map<String, dynamic> json) {
    return PatientProfileModel(
      userName: json['userName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      preferredLanguage: json['preferredLanguage'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}
