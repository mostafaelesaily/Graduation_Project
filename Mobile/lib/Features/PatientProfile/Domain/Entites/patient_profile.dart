class PatientProfile {
  final String userName;
  final String email;
  final String phoneNumber;
  final String preferredLanguage;
  final bool isActive;

  const PatientProfile({
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.preferredLanguage,
    required this.isActive,
  });
}
