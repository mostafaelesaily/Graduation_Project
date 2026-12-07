import 'package:medlink/Core/Localization/app_language.dart';
import 'package:medlink/Core/Localization/language_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:medlink/Core/Services/google_auth_service.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/Auth/Domain/Repos/auth_repository.dart';
import 'package:medlink/Features/Home/Presentation/Cubit/home_cubit.dart';
import 'package:medlink/Features/Home/Presentation/Cubit/home_state.dart';
import 'package:medlink/Features/PatientProfile/Domain/Entites/patient_profile.dart';
import 'package:medlink/Features/PatientProfile/Presentation/Cubit/patient_profile_cubit.dart';
import 'package:medlink/Features/PatientProfile/Presentation/Cubit/patient_profile_state.dart';
import 'package:medlink/Features/PatientProfile/Presentation/Widgets/edit_profile_sheet.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/section_card.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PatientProfileCubit, PatientProfileState>(
      builder: (context, state) {
        final profile = state.profile;

        return RefreshIndicator(
          onRefresh: () => context.read<PatientProfileCubit>().load(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
            children: [
              Text(
                'My Profile'.tr,
                style: TextStyle(
                  color: ColorsManager.textDark,
                  fontSize: 26.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),
              if (profile != null) ...[
                _buildHeader(context, profile),
                _buildDetails(profile),
              ] else if (state.status == PatientProfileStatus.loading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h),
                  child: const Center(child: CircularProgressIndicator()),
                )
              else
                _buildError(context, state.errorMessage),
              const Center(child: LanguageButton()),
              SizedBox(height: 8.h),
              // Available even when the profile could not be loaded.
              OutlinedButton.icon(
                onPressed: () => _logOut(context),
                icon: const Icon(Icons.logout),
                label: Text('Log out'.tr),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  minimumSize: Size.fromHeight(48.h),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, PatientProfile profile) {
    final initial = profile.userName.isEmpty
        ? '?'
        : profile.userName.characters.first.toUpperCase();

    return SectionCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            CircleAvatar(
              radius: 36.r,
              backgroundColor: ColorsManager.softBlue,
              child: Text(
                initial,
                style: TextStyle(
                  color: ColorsManager.primaryColor,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              profile.userName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorsManager.textDark,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Patient account'.tr,
              style: TextStyle(color: ColorsManager.fadedText, fontSize: 13.sp),
            ),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: ColorsManager.softBlue,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                profile.isActive ? 'Profile active'.tr : 'Profile inactive'.tr,
                style: TextStyle(
                  color: profile.isActive
                      ? ColorsManager.primaryColor
                      : ColorsManager.fadedText,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            FilledButton.icon(
              onPressed: () => _edit(context, profile),
              icon: const Icon(Icons.edit_outlined),
              label: Text('Edit Profile'.tr),
              style: FilledButton.styleFrom(
                backgroundColor: ColorsManager.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(PatientProfile profile) {
    return SectionCard(
      title: 'Personal information'.tr,
      child: Column(
        spacing: 14.h,
        children: [
          _buildRow(Icons.person_outline, 'Full name'.tr, profile.userName),
          _buildRow(Icons.email_outlined, 'Email address'.tr, profile.email),
          _buildRow(Icons.phone_outlined, 'Phone number'.tr, profile.phoneNumber),
          _buildRow(
            Icons.language,
            'Preferred language'.tr,
            profile.preferredLanguage,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Row(
      spacing: 12.w,
      children: [
        Icon(icon, color: ColorsManager.primaryColor, size: 22.sp),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: ColorsManager.fadedText,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                value.isEmpty ? '-' : value,
                style: TextStyle(
                  color: ColorsManager.textDark,
                  fontSize: 15.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    return SectionCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              (message ?? 'Could not load your profile.'.tr).tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: ColorsManager.textDark, fontSize: 14.sp),
            ),
            TextButton(
              onPressed: () => context.read<PatientProfileCubit>().load(),
              child: Text('Try again'.tr),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, PatientProfile profile) async {
    final cubit = context.read<PatientProfileCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (context) => EditProfileSheet(profile: profile, cubit: cubit),
    );

    if (saved == true) {
      messenger.showSnackBar(SnackBar(content: Text('Profile updated.'.tr)));
    }
  }

  Future<void> _logOut(BuildContext context) async {
    final authRepository = context.read<AuthRepository>();
    final googleAuthService = context.read<GoogleAuthService>();
    final homeCubit = context.read<HomeCubit>();
    final router = GoRouter.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log out?'.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Log out'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await authRepository.logOut();
    } catch (_) {
      // The saved tokens are cleared even if the server call fails.
    }

    try {
      await googleAuthService.signOut();
    } catch (_) {
      // Nothing to do when the user did not sign in with Google.
    }

    // The next login starts from the normal Home screen.
    homeCubit.changeHomeStatus(status: HomeStatus.home);
    router.goNamed('login');
  }
}
