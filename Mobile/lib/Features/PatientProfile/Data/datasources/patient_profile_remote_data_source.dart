import 'dart:convert';

import 'package:http/http.dart';
import 'package:medlink/Core/Network/api_client.dart';
import 'package:medlink/Features/PatientProfile/Data/models/patient_profile_model.dart';

class PatientProfileRemoteDataSource {
  static const _path = '/api/PatientProfile/me';

  final ApiClient client;

  PatientProfileRemoteDataSource({required this.client});

  Future<PatientProfileModel> getMyProfile() async {
    final response = await client.get(_path);

    return _parse(response, 'Loading the profile failed');
  }

  Future<PatientProfileModel> updateMyProfile({
    required String userName,
    required String phoneNumber,
    required String preferredLanguage,
  }) async {
    final response = await client.put(
      _path,
      body: {
        'userName': userName,
        'phoneNumber': phoneNumber,
        'preferredLanguage': preferredLanguage,
      },
    );

    return _parse(response, 'Updating the profile failed');
  }

  PatientProfileModel _parse(Response response, String failure) {
    if (response.statusCode != 200) {
      throw Exception('$failure (${response.statusCode}): ${response.body}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid profile response format');
    }

    return PatientProfileModel.fromJson(decoded);
  }
}
