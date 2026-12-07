import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/ProviderProfile/Domain/Entites/provider_details.dart';
import 'package:medlink/Features/ProviderProfile/Presentation/View/widgets/section_card.dart';
import 'package:medlink/Features/Review/Data/Models/review_model.dart';
import 'package:medlink/Features/Review/Domain/Entities/review_entity.dart';
import 'package:medlink/Features/Review/Presentaion/Cubit/review_cubit.dart';
import 'package:medlink/Features/Review/Presentaion/Cubit/review_state.dart';

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReviewCubit, ReviewState>(
      builder: (context, state) {
        return SectionCard(
          title: 'Patient Reviews',
          child: state.reviews != null || state.reviews!.data != []
              ? Text('No reviews yet.', style: _faded)
              : Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          state.reviews!.averageRating.toStringAsFixed(1),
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
                          '${state.reviews!.totalCount} ratings',
                          style: _faded,
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    for (var stars = 5; stars >= 1; stars--)
                      _bar(stars, state.reviews!.data),
                    SizedBox(height: 8.h),
                    for (final review in state.reviews!.data.take(3))
                      _review(review),
                  ],
                ),
        );
      },
    );
  }

  TextStyle get _faded =>
      TextStyle(color: ColorsManager.fadedText, fontSize: 13.sp);

  Widget _bar(int stars, List<ReviewEntity> reviews) {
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

  Widget _review(ReviewEntity review) {
    final date = review.createdAt;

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
              // CircleAvatar(
              //   radius: 18.r,
              //   backgroundColor: Colors.white,
              //   child: Text(_initials(review.patientName), style: _faded),
              // ),
              SizedBox(width: 10.w),
              // Expanded(
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text(
              //         review.patientName.isEmpty
              //             ? 'Patient'
              //             : review.patientName,
              //         style: TextStyle(
              //           color: ColorsManager.textDark,
              //           fontSize: 14.sp,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //       if (date != null) Text(_ago(date), style: _faded),
              //     ],
              //   ),
              // ),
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
