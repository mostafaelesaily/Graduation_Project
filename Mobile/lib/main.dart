import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:medlink/Core/DI/dependecies.dart';
import 'package:medlink/Core/Router/app_router.dart';
import 'package:medlink/Core/Services/google_auth_service.dart';
import 'package:medlink/Core/Services/location_service.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/AiChatBot/Domain/Repos/chatbot_repository.dart';
import 'package:medlink/Features/AiChatBot/Presentation/Cubit/chatbot_cubit.dart';

import 'package:medlink/Features/Appointments/Domain/Repos/appointments_repository.dart';
import 'package:medlink/Features/Appointments/Presentation/Cubit/appointments_cubit.dart';

import 'package:medlink/Features/Auth/Domain/Repos/auth_repository.dart';
import 'package:medlink/Features/Auth/Presentation/Login/Cubit/login_cubit.dart';
import 'package:medlink/Features/Auth/Presentation/Provider Signup/Cubit/provider_signup_cubit.dart';
import 'package:medlink/Features/Auth/Presentation/Signup/Cubit/signup_cubit.dart';

import 'package:medlink/Features/Home/Presentation/Cubit/home_cubit.dart';

import 'package:medlink/Features/PatientProfile/Domain/Repos/patient_profile_repository.dart';

import 'package:medlink/Features/ProviderProfile/Domain/Repos/provider_repository.dart';
import 'package:medlink/Features/Review/Domain/Repos/review_repository.dart';
import 'package:medlink/Features/Review/Presentaion/Cubit/review_cubit.dart';

import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/search_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GoogleSignIn.instance.initialize(
    serverClientId: 'http://944174502713-kkm5rbhv1n2orp3jlh6nlpm8l31udfj4.apps.googleusercontent.com/',
  );

  final dependencies = Dependencies();

  runApp(MainApp(dependencies: dependencies));
}

class MainApp extends StatelessWidget {
  final Dependencies dependencies;

  const MainApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>.value(
            value: dependencies.authRepository,
          ),
          RepositoryProvider<ProviderRepository>.value(
            value: dependencies.providerRepository,
          ),
          RepositoryProvider<AppointmentsRepository>.value(
            value: dependencies.appointmentsRepository,
          ),
          RepositoryProvider<PatientProfileRepository>.value(
            value: dependencies.patientProfileRepository,
          ),
          RepositoryProvider<LocationService>.value(
            value: dependencies.locationService,
          ),
          RepositoryProvider<SearchRepository>.value(
            value: dependencies.searchRepository,
          ),
          RepositoryProvider<GoogleAuthService>.value(
            value: dependencies.googleAuthService,
          ),
          RepositoryProvider<ChatbotRepository>.value(
            value: dependencies.chatbotRepository,
          ),
          RepositoryProvider<ReviewRepository>.value(
            value: dependencies.reviewRepository,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => LoginCubit(
                authRepository: context.read<AuthRepository>(),
                googleAuthService: context.read<GoogleAuthService>(),
              ),
            ),
            BlocProvider(
              create: (context) => SignupCubit(
                authRepository: context.read<AuthRepository>(),
                googleAuthService: context.read<GoogleAuthService>(),
              ),
            ),
            BlocProvider(
              create: (context) => ProviderSignupCubit(
                authRepository: context.read<AuthRepository>(),
              ),
            ),
            BlocProvider(
              create: (context) => HomeCubit(context.read<LocationService>()),
            ),
            BlocProvider(
              create: (context) => AppointmentsCubit(
                appointmentsRepository: context.read<AppointmentsRepository>(),
                providerRepository: context.read<ProviderRepository>(),
              ),
            ),
            BlocProvider(
              create: (context) => SearchCubit(
                searchRepository: context.read<SearchRepository>(),
              ),
            ),
            BlocProvider(
              create: (context) =>
                  ChatbotCubit(repository: context.read<ChatbotRepository>()),
            ),
            BlocProvider(
              create: (context) =>
                  ReviewCubit(context.read<ReviewRepository>()),
            ),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.router,
            theme: ThemeData(
              progressIndicatorTheme: ProgressIndicatorThemeData(
                color: Colors.white,
              ),
              textSelectionTheme: TextSelectionThemeData(
                cursorColor: ColorsManager.primaryColor,
              ),
              scaffoldBackgroundColor: ColorsManager.primaryBackgroundColor,
              fontFamily: 'LiberationSans',
            ),
          ),
        ),
      ),
    );
  }
}
