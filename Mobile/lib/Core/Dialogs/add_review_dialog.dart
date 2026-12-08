import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Core/Style/colors_manager.dart';

import 'package:medlink/Features/Review/Presentaion/Cubit/review_cubit.dart';
import 'package:medlink/Features/Review/Presentaion/Cubit/review_state.dart';

class AddReviewDialog extends StatelessWidget {
  final String doctorName;
  final String visitDate;
  final String bookingId;

  const AddReviewDialog({
    super.key,
    required this.doctorName,
    required this.visitDate,
    required this.bookingId,
  });

  static const Color primaryColor = ColorsManager.primaryColor;
  static const Color darkGreen = Color(0xFF073D35);
  static const Color starColor = Color(0xFFFFA51E);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReviewCubit, ReviewState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ReviewStatus.success) {
          Navigator.of(context).pop(true);
        }

        if (state.status == ReviewStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Something went wrong'),
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<ReviewCubit>();

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add review',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 12),

                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFF64746F),
                      ),
                      children: [
                        const TextSpan(text: 'How was your experience with '),
                        TextSpan(
                          text: doctorName,
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: '?'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF64746F),
                      ),
                      children: [
                        const TextSpan(text: 'Visit date: '),
                        TextSpan(
                          text: visitDate,
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Rating stars
                  Row(
                    children: List.generate(5, (index) {
                      final starNumber = index + 1;
                      final isSelected = starNumber <= state.rating;

                      return IconButton(
                        onPressed: state.status == ReviewStatus.submitting
                            ? null
                            : () => cubit.selectRating(starNumber),
                        padding: const EdgeInsets.only(right: 8),
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          isSelected ? Icons.star : Icons.star_border,
                          size: 45,
                          color: isSelected
                              ? starColor
                              : const Color(0xFFADB7B6),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 30),

                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 17, color: darkGreen),
                      children: [
                        TextSpan(
                          text: 'Comment ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: '(optional)',
                          style: TextStyle(color: Color(0xFF64746F)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Comment field
                  TextField(
                    maxLines: 5,
                    minLines: 5,
                    maxLength: 500,
                    onChanged: cubit.updateComment,
                    enabled: state.status != ReviewStatus.submitting,
                    decoration: InputDecoration(
                      hintText: 'Share more about your experience...',
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(18),
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: Color(0xFFD5DAD9)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: Color(0xFFD5DAD9)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(
                          color: primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Error message
                  if (state.errorMessage != null &&
                      state.status == ReviewStatus.failure)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        state.errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: state.status == ReviewStatus.submitting
                              ? null
                              : () => Navigator.of(context).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: darkGreen,
                            minimumSize: const Size(0, 56),
                            side: const BorderSide(color: Color(0xFFD5DAD9)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              state.rating == 0 ||
                                  state.status == ReviewStatus.submitting
                              ? null
                              : () => cubit.submitReview(bookingId: bookingId),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: primaryColor.withOpacity(
                              0.5,
                            ),
                            minimumSize: const Size(0, 56),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: state.status == ReviewStatus.submitting
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Add',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
