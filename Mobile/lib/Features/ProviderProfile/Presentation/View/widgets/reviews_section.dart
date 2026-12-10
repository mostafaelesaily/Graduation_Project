import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/section_card.dart';

class ReviewsSection extends StatelessWidget {
  final ProviderDetails details;

  const ReviewsSection({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final reviews = [
      ...details.reviews,
    ]..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));

    return SectionCard(
      title: 'Patient Reviews'.tr,
      child: reviews.isEmpty
          ? Text('No reviews yet.'.tr, style: _faded)
          : Column(
              children: [
                Row(
                  children: [
                    Text(
                      details.averageRating.toStringAsFixed(1),
                      style: TextStyle(
                        color: ColorsManager.textDark,
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.star_rounded,
                      color: ColorsManager.star,
                      size: 28.sp,
                    ),
                    const Spacer(),
                    Text(
                      '{count} ratings'.trp({'count': details.totalReviews}),
                      style: _faded,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                for (var stars = 5; stars >= 1; stars--) _bar(stars, reviews),
                SizedBox(height: 8.h),
                for (final review in reviews.take(3))
                  ReviewItem(review: review),
              ],
            ),
    );
  }

  TextStyle get _faded =>
      TextStyle(color: ColorsManager.fadedText, fontSize: 13.sp);

  Widget _bar(int stars, List<ProviderReview> reviews) {
    final share =
        reviews.where((r) => r.rating.round() == stars).length / reviews.length;

    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        children: [
          SizedBox(
            width: 30.w,
            child: Text('$stars ★', style: _faded),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: share,
              minHeight: 8.h,
              borderRadius: BorderRadius.circular(8.r),
              backgroundColor: ColorsManager.softBlue,
              color: ColorsManager.primaryColor,
            ),
          ),
          SizedBox(
            width: 44.w,
            child: Text(
              '${(share * 100).round()}%',
              textAlign: TextAlign.end,
              style: _faded,
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final words = name.trim().split(' ').where((w) => w.isNotEmpty);

    return words.isEmpty
        ? 'P'
        : words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  String _ago(DateTime date) {
    final days = DateTime.now().difference(date).inDays;

    if (days <= 0) return 'Today'.tr;
    if (days == 1) return 'Yesterday'.tr;
    if (days < 30) return '{days} days ago'.trp({'days': days});

    return '${date.day}/${date.month}/${date.year}';
  }
}

class ReviewItem extends StatelessWidget {
  final ProviderReview review;

  const ReviewItem({super.key, required this.review});

  TextStyle get _faded =>
      TextStyle(color: ColorsManager.fadedText, fontSize: 13.sp);

  String _initials(String name) {
    final words = name.trim().split(' ').where((w) => w.isNotEmpty);

    return words.isEmpty
        ? 'P'
        : words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  String _ago(DateTime date) {
    final days = DateTime.now().difference(date).inDays;

    if (days <= 0) return 'Today'.tr;
    if (days == 1) return 'Yesterday'.tr;
    if (days < 30) return '{days} days ago'.trp({'days': days});

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final date = review.date;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorsManager.softBlue,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: Colors.white,
                child: Text(_initials(review.patientName), style: _faded),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.patientName.isEmpty
                          ? 'Patient'.tr
                          : review.patientName,
                      style: TextStyle(
                        color: ColorsManager.textDark,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (date != null) Text(_ago(date), style: _faded),
                  ],
                ),
              ),
              for (var i = 0; i < review.rating.round(); i++)
                Icon(
                  Icons.star_rounded,
                  color: ColorsManager.star,
                  size: 16.sp,
                ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              '"${review.comment}"',
              style: _faded.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }
}
