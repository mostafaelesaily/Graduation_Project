import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Features/Home/Presentation/View/widgets/home_header.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/ai_search_cubit.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/ai_search_state.dart';
import 'package:medlink/Features/Search/Presentation/View/widgets/ai_result_cards.dart';
import 'package:medlink/Features/Search/Presentation/View/widgets/ai_search_input_card.dart';

class AiSearchScreen extends StatefulWidget {
  final String initialQuery;

  const AiSearchScreen({super.key, this.initialQuery = ''});

  @override
  State<AiSearchScreen> createState() => _AiSearchScreenState();
}

class _AiSearchScreenState extends State<AiSearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<AiSearchCubit>().search(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.primaryBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(4.w, 8.h, 12.w, 8.h),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(child: HomeHeader(title: 'AI Search'.tr)),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<AiSearchCubit, AiSearchState>(
                builder: (context, state) => ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
                  children: [
                    Text(
                      'Find the right care, fast'.tr,
                      style: TextStyle(
                        color: ColorsManager.textDark,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      ('Describe your symptoms or the service you need in '
                      'plain language, in Arabic or English.').tr,
                      style: _faded,
                    ),
                    SizedBox(height: 16.h),
                    AiSearchInputCard(
                      controller: _controller,
                      isLoading: state.status == AiSearchStatus.loading,
                      onSubmit: _search,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      ('AI search does not replace professional diagnosis or '
                      'emergency care (call 123 in emergencies).').tr,
                      style: _faded,
                    ),
                    SizedBox(height: 20.h),
                    ..._results(context, state),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, AiSearchState state) {
    switch (state.status) {
      case AiSearchStatus.initial:
        return const [];
      case AiSearchStatus.loading:
        return const [Center(child: CircularProgressIndicator())];
      case AiSearchStatus.failure:
        return [
          Text(
            (state.errorMessage ?? 'Search failed. Please try again.'.tr).tr,
            textAlign: TextAlign.center,
            style: _faded,
          ),
          TextButton(onPressed: _search, child: Text('Retry'.tr)),
        ];
      case AiSearchStatus.success:
        final result = state.result;

        if (result.isEmpty) {
          return [
            Text(
              ('No providers found. Try describing what you need in another '
              'way. If it is urgent, call 123.').tr,
              textAlign: TextAlign.center,
              style: _faded,
            ),
          ];
        }

        return [
          if (result.providers.isNotEmpty) ...[
            _title('Matched providers'.tr),
            for (final provider in result.providers)
              AiProviderCard(
                provider: provider,
                onViewProfile: () =>
                    context.pushNamed('providerProfile', extra: provider),
                onBook: () => context.pushNamed('booking', extra: provider),
              ),
          ],
          if (result.externalPlaces.isNotEmpty) ...[
            _title('Other places nearby'.tr),
            Text(
              'Suggested by AI. Check the details before you go.'.tr,
              style: _faded,
            ),
            SizedBox(height: 10.h),
            for (final place in result.externalPlaces)
              AiExternalPlaceCard(place: place),
          ],
        ];
    }
  }

  Widget _title(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        text,
        style: TextStyle(
          color: ColorsManager.textDark,
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  TextStyle get _faded =>
      TextStyle(color: ColorsManager.fadedText, fontSize: 14.sp);
}
