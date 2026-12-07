import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/section_card.dart';

class AboutSection extends StatelessWidget {
  final ProviderDetails details;

  const AboutSection({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    if (details.bio.isEmpty && details.services.isEmpty) {
      return const SizedBox.shrink();
    }

    return SectionCard(
      title: 'About'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (details.bio.isNotEmpty)
            Text(
              details.bio,
              style: TextStyle(
                color: ColorsManager.fadedText,
                fontSize: 14.sp,
                height: 1.6,
              ),
            ),
          if (details.services.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Specialized Expertise'.tr,
              style: TextStyle(
                color: ColorsManager.textDark,
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final service in details.services)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.softBlue,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      service,
                      style: TextStyle(
                        color: ColorsManager.primaryColor,
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
