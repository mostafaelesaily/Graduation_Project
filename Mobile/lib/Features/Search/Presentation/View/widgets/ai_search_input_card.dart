import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';

class AiSearchInputCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSubmit;

  const AiSearchInputCard({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: ColorsManager.primaryColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _chip(Icons.auto_awesome, 'AI Search'.tr, highlighted: true),
              const Spacer(),
              _chip(Icons.my_location, 'Near you'.tr),
            ],
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: controller,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => onSubmit(),
            style: TextStyle(color: ColorsManager.textDark, fontSize: 16.sp),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: 'Example: my knee has been hurting for 2 weeks'.tr,
              hintStyle: TextStyle(
                color: ColorsManager.fadedText,
                fontSize: 15.sp,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onSubmit,
              icon: Icon(Icons.search, size: 20.sp),
              label: Text(
                isLoading ? 'Searching...'.tr : 'Find providers'.tr,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: ColorsManager.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, {bool highlighted = false}) {
    final color = highlighted
        ? ColorsManager.primaryColor
        : ColorsManager.fadedText;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: highlighted ? ColorsManager.softBlue : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: ColorsManager.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 5.w),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
