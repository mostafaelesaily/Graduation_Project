import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/Cubit/provider_details_state.dart';

class RatingChips extends StatelessWidget {
  final ProviderDetailsState state;

  const RatingChips({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final details = state.details;
    if (details == null) return const SizedBox.shrink();

    final distance = state.distanceInKm;

    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          _chip(
            Icons.star_rounded,
            details.totalReviews == 0
                ? 'No reviews yet'.tr
                : '${details.averageRating.toStringAsFixed(1)} '
                      '({count} reviews)'.trp({'count': details.totalReviews}),
          ),
          if (details.isVerified) _chip(Icons.verified_outlined, 'Verified'.tr),
          if (details.totalBookings > 0)
            _chip(Icons.event_available, '{count} bookings'.trp({'count': details.totalBookings})),
          if (distance != null)
            _chip(
              Icons.location_on_outlined,
              '{km} km'.trp({'km': distance.toStringAsFixed(1)}),
            ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: ColorsManager.softBlue,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.sp, color: ColorsManager.primaryColor),
          SizedBox(width: 5.w),
          Text(
            label,
            style: TextStyle(color: ColorsManager.textDark, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}
