import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:medlink/Core/Shared/auth_button.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/Booking/Presentation/View/widgets/date_labels.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/Cubit/provider_details_cubit.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/Cubit/provider_details_state.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/about_section.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/location_section.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/profile_header.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/rating_chips.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/reviews_section.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/working_hours_section.dart';
import 'package:medlink/Features/Review/Presentaion/Cubit/review_cubit.dart';

class ProviderProfileScreen extends StatefulWidget {
  final ProviderProfile profile;

  const ProviderProfileScreen({super.key, required this.profile});

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ReviewCubit>().getReviews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.primaryBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Text(
          'Provider Profile'.tr,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<ProviderDetailsCubit, ProviderDetailsState>(
        builder: (context, state) {
          final details = state.details;

          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              ProfileHeader(
                profile: widget.profile,
                badges: RatingChips(state: state),
                type: details?.type ?? '',
                branchName: details?.branchName ?? '',
                isVerified: details?.isVerified ?? false,
              ),
              if (state.status == ProviderDetailsStatus.loading)
                const Center(child: CircularProgressIndicator()),
              if (state.status == ProviderDetailsStatus.failure)
                TextButton(
                  onPressed: () => context.read<ProviderDetailsCubit>().load(),
                  child: Text('Could not load all details. Retry'.tr),
                ),
              if (details != null) AboutSection(details: details),

              LocationSection(
                key: const ValueKey('location'),
                address: widget.profile.address,
                branchName: details?.branchName ?? '',
                distanceInKm: state.distanceInKm,
                footer: details == null
                    ? null
                    : WorkingHoursSummary(hours: details.workingHours),
              ),
              if (details != null) ReviewsSection(),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: BlocBuilder<ProviderDetailsCubit, ProviderDetailsState>(
              builder: (context, state) {
                final nextSlot = state.nextSlot;
                final button = AuthButton(
                  onPressed: () async {
                    final cubit = context.read<ProviderDetailsCubit>();
                    await context.push('/book', extra: widget.profile);
                    // The shown time may have just been booked.
                    if (!cubit.isClosed) await cubit.load();
                  },
                  text: 'Book Visit'.tr,
                );

                if (nextSlot == null) return button;

                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NEXT AVAILABLE'.tr,
                            style: TextStyle(
                              color: ColorsManager.primaryColor,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _slotLabel(nextSlot),
                            style: TextStyle(
                              color: ColorsManager.textDark,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(child: button),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Like "Today, 03:15 PM".
  String _slotLabel(DateTime slot) {
    final now = DateTime.now();
    final days = DateTime(
      slot.year,
      slot.month,
      slot.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final day = switch (days) {
      0 => 'Today'.tr,
      1 => 'Tomorrow'.tr,
      _ => '${weekdayNames[slot.weekday - 1].tr} ${slot.day}/${slot.month}',
    };

    return '$day, ${timeLabel(slot)}';
  }
}
