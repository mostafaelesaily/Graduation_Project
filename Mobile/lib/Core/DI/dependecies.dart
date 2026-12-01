import 'package:medlink/Core/Network/api_client.dart';
import 'package:medlink/Core/Network/token_storage.dart';
import 'package:medlink/Core/Services/google_auth_service.dart';
import 'package:medlink/Core/Services/location_service.dart';
import 'package:medlink/Features/Appointments/Data/datasources/appointments_remote_data_source.dart';
import 'package:medlink/Features/Appointments/Data/repos/appointments_repository_impl.dart';
import 'package:medlink/Features/Appointments/Domain/Repos/appointments_repository.dart';
import 'package:medlink/Features/Auth/Data/datasources/auth_remote_data_source.dart';
import 'package:medlink/Features/Auth/Data/repos/auth_repository_impl.dart';
import 'package:medlink/Features/Auth/Domain/Repos/auth_repository.dart';
import 'package:medlink/Features/PatientProfile/Data/datasources/patient_profile_remote_data_source.dart';
import 'package:medlink/Features/PatientProfile/Data/repos/patient_profile_repository_impl.dart';
import 'package:medlink/Features/PatientProfile/Domain/Repos/patient_profile_repository.dart';
import 'package:medlink/Features/ProviderProfile/Data/datasources/provider_remote_data_source.dart';
import 'package:medlink/Features/ProviderProfile/Data/repos/provider_repository_impl.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Repos/provider_repository.dart';
import 'package:medlink/Features/Search/Data/DataSources/search_remote_data_source.dart';
import 'package:medlink/Features/Search/Data/Repos/search_repository_impl.dart';
import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';

class Dependencies {
  late final TokenStorage tokenStorage;
  late final ApiClient apiClient;
  late final AuthRemoteDataSource authRemoteDataSource;
  late final AuthRepository authRepository;
  late final ProviderRepository providerRepository;
  late final AppointmentsRepository appointmentsRepository;
  late final LocationService locationService;
  late final SearchRemoteDataSource searchRemoteDataSource;
  late final SearchRepository searchRepository;
  late final GoogleAuthService googleAuthService;
  late final PatientProfileRepository patientProfileRepository;

  Dependencies() {
    tokenStorage = TokenStorage();

    apiClient = ApiClient(
      tokenStorage: tokenStorage,
      // baseUrl: 'http://192.168.1.6:7048',
      // baseUrl: 'http://192.168.1.6:5031',
      baseUrl: 'http://192.168.1.8:5031',
    );

    authRemoteDataSource = AuthRemoteDataSource(client: apiClient);

    authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      tokenStorage: tokenStorage,
    );

    googleAuthService = GoogleAuthService();

    providerRepository = ProviderRepositoryImpl(
      remoteDataSource: ProviderRemoteDataSource(client: apiClient),
    );

    appointmentsRepository = AppointmentsRepositoryImpl(
      remoteDataSource: AppointmentsRemoteDataSource(client: apiClient),
    );

    patientProfileRepository = PatientProfileRepositoryImpl(
      remoteDataSource: PatientProfileRemoteDataSource(client: apiClient),
    );

    locationService = LocationService();

    searchRemoteDataSource = SearchRemoteDataSource(client: apiClient);

    searchRepository = SearchRepositoryImpl(
      searchRemoteDataSource: searchRemoteDataSource,
    );
  }
}
