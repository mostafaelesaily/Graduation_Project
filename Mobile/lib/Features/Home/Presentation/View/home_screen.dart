import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import 'package:medlink/Core/Style/colors_manager.dart';

import 'package:medlink/Features/Appointments/Domain/Entites/appointment.dart';
import 'package:medlink/Features/Appointments/Presentation/Cubit/appointments_cubit.dart';
import 'package:medlink/Features/Appointments/Presentation/Cubit/appointments_state.dart';
import 'package:medlink/Features/Appointments/Presentation/View/appointments_screen.dart';
import 'package:medlink/Features/Booking/Presentation/View/booking_screen.dart';

import 'package:medlink/Features/Home/Presentation/Cubit/home_cubit.dart';
import 'package:medlink/Features/Home/Presentation/Cubit/home_state.dart';
import 'package:medlink/Features/AiChatBot/Presentation/ChatBotBottomSheet.dart';
import 'package:medlink/Features/Home/Presentation/View/widgets/home_bottom_nav.dart';
import 'package:medlink/Features/Home/Presentation/View/widgets/home_header.dart';
import 'package:medlink/Features/Home/Presentation/View/widgets/home_tab.dart';

import 'package:medlink/Features/PatientProfile/Presentation/Cubit/patient_profile_cubit.dart';
import 'package:medlink/Features/PatientProfile/Presentation/View/profile_tab.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/search_cubit.dart';

import 'package:medlink/Features/Search/Presentation/View/search_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _appointmentsIndex = 2;
  static const _profileIndex = 4;

  int _currentIndex = 0;

  // Prevent repeated location requests while searching.
  bool _searchRequested = false;

  void _openTab(int index) {
    if (index == _appointmentsIndex) {
      context.read<AppointmentsCubit>().load();
    }

    if (index == _profileIndex) {
      context.read<PatientProfileCubit>().load();
    }

    setState(() {
      _currentIndex = index;
    });

    if (index == 0) {
      _searchRequested = false;
      context.read<HomeCubit>().changeHomeStatus(status: HomeStatus.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.primaryBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const ChatBotBottomSheet(),
          );
        },
        elevation: 6,
        backgroundColor: Colors.white,
        child: Image.asset('assets/images/chatbot_icon.png', fit: .cover),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // The Appointments tab has its own header.
            if (_currentIndex != _appointmentsIndex) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
                child: HomeHeader(
                  hasUnreadNotifications: true,
                  onProfileTap: () => _openTab(_profileIndex),
                ),
              ),
              SizedBox(height: 20.h),
            ],

            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  _buildHomeContent(),

                  _ComingSoonTab(title: 'Search'.tr),

                  AppointmentsScreen(
                    onProfileTap: () => _openTab(_profileIndex),
                  ),

                  _ComingSoonTab(title: 'Records'.tr),

                  const ProfileTab(),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar:
          BlocSelector<AppointmentsCubit, AppointmentsState, int>(
            selector: (state) =>
                state.byFilter(AppointmentFilter.upcoming).length,
            builder: (context, upcomingCount) {
              return HomeBottomNav(
                currentIndex: _currentIndex,
                appointmentsBadge: upcomingCount,
                onTap: _openTab,
              );
            },
          ),
    );
  }

  Widget _buildHomeContent() {
    return BlocConsumer<HomeCubit, HomeState>(
      listenWhen: (previous, current) {
        return previous.status != current.status ||
            previous.errorMessage != current.errorMessage;
      },
      listener: (context, state) async {
        // Reset the guard when returning to Home.
        if (state.status == HomeStatus.home) {
          _searchRequested = false;
        }

        // Request location when a search is requested.
        if ((state.status == HomeStatus.search ||
                state.status == HomeStatus.aiSearch) &&
            !_searchRequested) {
          _searchRequested = true;

          await context.read<HomeCubit>().search();
        }

        // Handle errors.
        if (state.errorMessage != null) {
          if (state.errorMessage ==
              'Exception: Location services are disabled.') {
            final shouldOpenSettings = await showLocationDialog(context);

            if (!context.mounted) return;

            if (shouldOpenSettings) {
              await Geolocator.openLocationSettings();
            }
          } else {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!.tr)));
          }
        }
      },
      builder: (context, state) {
        // Normal Home screen.
        if (state.status == HomeStatus.home) {
          return HomeTab(
            userName: context.select<PatientProfileCubit, String>(
              (cubit) => cubit.state.profile?.userName ?? '',
            ),
            onViewAllAppointments: () {
              context.read<AppointmentsCubit>().changeFilter(
                AppointmentFilter.upcoming,
              );

              _openTab(_appointmentsIndex);
            },
          );
        }

        // Search screen.
        if (state.status == HomeStatus.search ||
            state.status == HomeStatus.aiSearch) {
          final location = state.location;

          if (location == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SearchTab(
            radiusInMeters: 10000,
            pageNumber: 1,
            pageSize: 10,
            searchQuery: state.searchQuery,
            longitude: location.longitude,
            latitude: location.latitude,
            onSearchChanged: (newValue) {
              context.read<SearchCubit>().search(
                newValue,
                location.latitude,
                location.longitude,
                10000,
                1,
                10,
              );
            },
            onBook: (item) {
              if (item.address == null || item.phone == null) return;

              final profile = ProviderProfile(
                id: item.id ?? '-1',
                serviceName: item.name,
                address: item.address!,
                phoneNumber: item.phone!,
              );
              context.pushNamed('booking', extra: profile);
            },
            onResultTap: (item) {
              if (item.address == null || item.phone == null) return;

              final profile = ProviderProfile(
                id: item.id ?? '-1',
                serviceName: item.name,
                address: item.address!,
                phoneNumber: item.phone!,
              );
              context.pushNamed('providerProfile', extra: profile);
            },
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}

class _ComingSoonTab extends StatelessWidget {
  final String title;

  const _ComingSoonTab({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '{title} - coming soon'.trp({'title': title.tr}),
        style: const TextStyle(color: ColorsManager.fadedText, fontSize: 16),
      ),
    );
  }
}

Future<bool> showLocationDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text('Location Required'.tr),
      content: Text(
        ('Location services are disabled. '
        'Please enable your location to find nearby healthcare providers.').tr,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Enable Location'.tr),
        ),
      ],
    ),
  );

  return result ?? false;
}
