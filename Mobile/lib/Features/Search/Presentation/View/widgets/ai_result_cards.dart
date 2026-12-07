import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_profile.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';
import 'package:url_launcher/url_launcher.dart';

class AiProviderCard extends StatelessWidget {
  final ProviderProfile provider;
  final VoidCallback onViewProfile;
  final VoidCallback onBook;

  const AiProviderCard({
    super.key,
    required this.provider,
    required this.onViewProfile,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return _ResultCard(
      tag: 'Verified on MedLink'.tr,
      tagIcon: Icons.verified_outlined,
      title: provider.serviceName,
      address: provider.address,
      actions: Row(
        children: [
          Expanded(child: _button('View Profile'.tr, onViewProfile)),
          SizedBox(width: 10.w),
          Expanded(child: _button('Book Visit'.tr, onBook, filled: true)),
        ],
      ),
    );
  }
}

class AiExternalPlaceCard extends StatelessWidget {
  final SearchItemEntity place;

  const AiExternalPlaceCard({super.key, required this.place});

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);

    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}

    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not open this on your phone.'.tr)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = place.phone ?? '';
    final address = place.address ?? '';

    return _ResultCard(
      tag: 'Outside MedLink - not verified'.tr,
      tagIcon: Icons.info_outline,
      title: place.name,
      subtitle: place.type ?? place.category,
      address: address,
      actions: Row(
        children: [
          if (phone.isNotEmpty) ...[
            Expanded(
              child: _button(
                'Call'.tr,
                () => _open(context, Uri(scheme: 'tel', path: phone)),
              ),
            ),
            SizedBox(width: 10.w),
          ],
          Expanded(
            child: _button(
              'Find on Maps'.tr,
              // Searched by name, as the link from the AI may not be real.
              () => _open(
                context,
                Uri.https('www.google.com', '/maps/search/', {
                  'api': '1',
                  'query': '${place.name} $address'.trim(),
                }),
              ),
              filled: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String tag;
  final IconData tagIcon;
  final String title;
  final String? subtitle;
  final String address;
  final Widget actions;

  const _ResultCard({
    required this.tag,
    required this.tagIcon,
    required this.title,
    required this.address,
    required this.actions,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: ColorsManager.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(tagIcon, size: 15.sp, color: ColorsManager.primaryColor),
              SizedBox(width: 5.w),
              Text(
                tag,
                style: TextStyle(
                  color: ColorsManager.primaryColor,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: ColorsManager.softBlue,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.local_hospital_outlined,
                  color: ColorsManager.primaryColor,
                  size: 28.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ColorsManager.textDark,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: ColorsManager.primaryColor,
                          fontSize: 13.sp,
                        ),
                      ),
                    if (address.isNotEmpty)
                      Text(
                        address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ColorsManager.fadedText,
                          fontSize: 13.sp,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          actions,
        ],
      ),
    );
  }
}

Widget _button(String label, VoidCallback onPressed, {bool filled = false}) {
  return SizedBox(
    height: 44.h,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: filled ? ColorsManager.primaryColor : Colors.white,
        foregroundColor: filled ? Colors.white : ColorsManager.primaryColor,
        side: BorderSide(color: ColorsManager.cardBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      child: FittedBox(
        child: Text(
          label,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
      ),
    ),
  );
}
