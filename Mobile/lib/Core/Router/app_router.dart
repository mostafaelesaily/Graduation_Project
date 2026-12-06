import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/Cubit/provider_details_cubit.dart';
import 'package:medlink/Features/Appointments/Domain/Repos/appointments_repository.dart';
import 'package:medlink/Features/Appointments/Presentation/Cubit/appointments_cubit.dart';
import 'package:medlink/Features/Auth/Data/models/register_request_model.dart';
import 'package:medlink/Features/PatientProfile/Domain/Repos/patient_profile_repository.dart';
import 'package:medlink/Features/PatientProfile/Presentation/Cubit/patient_profile_cubit.dart';
import 'package:medlink/Features/Booking/Presentation/Cubit/booking_cubit.dart';
import 'package:medlink/Features/Booking/Presentation/View/booking_screen.dart';
import 'package:medlink/Features/Auth/Presentation/Admin%20Review/View/admin_review.dart';
import 'package:medlink/Features/Auth/Presentation/Login/View/login_screen.dart';
import 'package:medlink/Features/Auth/Presentation/Provider%20Signup/View/provider_signup_screen.dart';
import 'package:medlink/Features/Auth/Presentation/Signup/View/signup_screen.dart';
import 'package:medlink/Features/Home/Presentation/View/home_screen.dart';
import 'package:medlink/Features/Onboarding/Presentation/View/onboarding_screen.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Repos/provider_repository.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/provider_profile_screen.dart';
import 'package:medlink/Core/Services/location_service.dart';
import 'package:medlink/Features/Search/Domain/Repos/search_repository.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/ai_search_cubit.dart';
import 'package:medlink/Features/Search/Presentation/View/ai_search_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => SignUpScreen(),
      ),
      GoRoute(
        path: '/signupProvider',
        name: 'signupProvider',
        builder: (context, state) {
          final model = state.extra as RegisterRequestModel;

          return ProviderSignup(model: model);
        },
      ),
      GoRoute(
        path: '/adminReview',
        name: 'adminReview',
        builder: (context, state) => AdminReview(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => AppointmentsCubit(
                appointmentsRepository: context.read<AppointmentsRepository>(),
                providerRepository: context.read<ProviderRepository>(),
              )..load(),
            ),
            // Home greets the patient by name, so it is loaded right away.
            BlocProvider(
              create: (context) => PatientProfileCubit(
                repository: context.read<PatientProfileRepository>(),
              )..load(),
            ),
          ],
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/aiSearch',
        name: 'aiSearch',
        builder: (context, state) {
          final query = state.extra as String? ?? '';

          return BlocProvider(
            create: (context) => AiSearchCubit(
              searchRepository: context.read<SearchRepository>(),
              locationService: context.read<LocationService>(),
            )..search(query),
            child: AiSearchScreen(initialQuery: query),
          );
        },
      ),
      GoRoute(
        path: '/provider',
        name: 'providerProfile',
        redirect: (context, state) =>
            state.extra is ProviderProfile ? null : '/home',
        builder: (context, state) {
          final profile = state.extra as ProviderProfile;

          return BlocProvider(
            create: (context) => ProviderDetailsCubit(
              providerRepository: context.read<ProviderRepository>(),
              providerId: profile.id,
            )..load(),
            child: ProviderProfileScreen(profile: profile),
          );
        },
      ),
      GoRoute(
        path: '/book',
        name: 'booking',
        redirect: (context, state) =>
            state.extra is ProviderProfile ? null : '/home',
        builder: (context, state) {
          final profile = state.extra as ProviderProfile;

          return BlocProvider(
            create: (context) => BookingCubit(
              providerRepository: context.read<ProviderRepository>(),
              appointmentsRepository: context.read<AppointmentsRepository>(),
              providerId: profile.id,
            )..loadSlots(),
            child: BookingScreen(profile: profile),
          );
        },
      ),
    ],
  );
}
