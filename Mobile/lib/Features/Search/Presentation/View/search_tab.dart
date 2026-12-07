import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:medlink/Features/Home/Presentation/Cubit/home_cubit.dart';
import 'package:medlink/Features/Home/Presentation/Cubit/home_state.dart';
import 'package:medlink/Features/Search/Domain/Entities/search_item_entity.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/search_cubit.dart';
import 'package:medlink/Features/Search/Presentation/Cubit/search_state.dart';

class SearchTab extends StatefulWidget {
  final double latitude;
  final double longitude;
  final int radiusInMeters;
  final int pageNumber;
  final int pageSize;

  final String searchQuery;
  final String selectedCategory;
  final String selectedSort;
  final bool verifiedOnly;
  final bool mapView;

  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSortChanged;
  final ValueChanged<bool>? onVerifiedChanged;
  final ValueChanged<bool>? onViewChanged;
  final ValueChanged<SearchItemEntity>? onResultTap;
  final ValueChanged<SearchItemEntity>? onBook;

  const SearchTab({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.radiusInMeters,
    required this.pageNumber,
    required this.pageSize,
    this.searchQuery = '',
    this.selectedCategory = 'Cardiology',
    this.selectedSort = 'Recommended',
    this.verifiedOnly = true,
    this.mapView = false,
    this.onSearchChanged,
    this.onSortChanged,
    this.onVerifiedChanged,
    this.onViewChanged,
    this.onResultTap,
    this.onBook,
  });

  static const Color primary = Color(0xFF2980F7);
  static const Color background = Color(0xFFF6F9FD);
  static const Color dark = Color(0xFF153454);
  static const Color secondary = Color(0xFF7189A7);
  static const Color lightBlue = Color(0xFFE8F2FF);

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    // Initialize the search controller.
    _searchController = TextEditingController(text: widget.searchQuery);

    // Perform the initial search.
    context.read<SearchCubit>().search(
      widget.searchQuery,
      widget.latitude,
      widget.longitude,
      widget.radiusInMeters,
      widget.pageNumber,
      widget.pageSize,
    );
  }

  @override
  void didUpdateWidget(covariant SearchTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update the text field when the parent changes searchQuery.
    if (oldWidget.searchQuery != widget.searchQuery &&
        _searchController.text != widget.searchQuery) {
      _searchController.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        final items = state.items;

        return Scaffold(
          backgroundColor: SearchTab.background,
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.only(bottom: 24.h),
              children: [
                _buildSearchBar(context),
                SizedBox(height: 14.h),
                _buildFilters(),
                SizedBox(height: 20.h),
                _buildResultsHeader(items.length),
                SizedBox(height: 14.h),

                if (state.status == SearchStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else if (state.status == SearchStatus.failed)
                  Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 40,
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          (state.errorMessage ?? 'Something went wrong.'.tr).tr,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12.h),
                        ElevatedButton(
                          onPressed: () {
                            context.read<SearchCubit>().search(
                              widget.searchQuery,
                              widget.latitude,
                              widget.longitude,
                              widget.radiusInMeters,
                              widget.pageNumber,
                              widget.pageSize,
                            );
                          },
                          child: Text('Retry'.tr),
                        ),
                      ],
                    ),
                  )
                else if (items.isEmpty)
                  _buildEmptyState()
                else
                  ...items.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: 14.h),
                      child: _ResultCard(
                        item: item,
                        onTap: () => widget.onResultTap?.call(item),
                        onBook: () => widget.onBook?.call(item),
                      ),
                    ),
                  ),

                SizedBox(height: 4.h),
                _buildMapPreview(items.length),
              ],
            ),
          ),
        );
      },
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                context.read<HomeCubit>().changeHomeStatus(
                  status: HomeStatus.home,
                );
              },
              icon: Icon(
                Icons.arrow_back,
                color: SearchTab.secondary,
                size: 23.sp,
              ),
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                iconSize: 23.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                controller: _searchController,
                onChanged: widget.onSearchChanged,
                style: TextStyle(fontSize: 14.sp, color: SearchTab.dark),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search doctors, specialties...'.tr,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),

            // Clear button updates automatically with controller changes.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                if (value.text.isEmpty) {
                  return const SizedBox.shrink();
                }

                return InkWell(
                  onTap: () {
                    _searchController.clear();
                  },
                  child: Icon(
                    Icons.close,
                    color: SearchTab.secondary,
                    size: 19.sp,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // FILTERS
  Widget _buildFilters() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 10.w,
        children: [
          _filterChip(
            'Verified'.tr,
            selected: widget.verifiedOnly,
            icon: Icons.verified_outlined,
            onTap: () => widget.onVerifiedChanged?.call(!widget.verifiedOnly),
          ),
          _filterChip('Specialty'.tr, icon: Icons.keyboard_arrow_down),
        ],
      ),
    );
  }

  Widget _filterChip(
    String label, {
    bool selected = false,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: selected ? SearchTab.primary : Colors.white,
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14.sp,
                color: selected ? Colors.white : SearchTab.primary,
              ),
              SizedBox(width: 4.w),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : SearchTab.dark,
                fontSize: 13.sp,
              ),
            ),
            if (selected) ...[
              SizedBox(width: 8.w),
              Icon(Icons.check, size: 15.sp, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }

  // RESULTS HEADER
  Widget _buildResultsHeader(int resultsCount) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        children: [
          Text(
            '{count} providers'.trp({'count': resultsCount}),
            style: TextStyle(
              color: SearchTab.dark,
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            onSelected: widget.onSortChanged,
            initialValue: widget.selectedSort,
            padding: EdgeInsets.zero,
            child: Row(
              children: [
                Text(
                  'Sort: {sort}'.trp({'sort': widget.selectedSort.tr}),
                  style: TextStyle(
                    color: SearchTab.primary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(Icons.unfold_more, color: SearchTab.primary, size: 19.sp),
              ],
            ),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'Recommended', child: Text('Recommended'.tr)),
              PopupMenuItem(value: 'Rating', child: Text('Rating'.tr)),
              PopupMenuItem(value: 'Distance', child: Text('Distance'.tr)),
            ],
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 35.h),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 55.sp,
            color: SearchTab.secondary,
          ),
          SizedBox(height: 12.h),
          Text(
            'No providers found'.tr,
            style: TextStyle(
              color: SearchTab.dark,
              fontSize: 17.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Try changing your search or filters.'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(color: SearchTab.secondary, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }

  // MAP PREVIEW
  Widget _buildMapPreview(int resultsCount) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.explore_outlined, color: SearchTab.primary),
              SizedBox(width: 8.w),
              Text(
                'Map View Preview'.tr,
                style: TextStyle(
                  color: SearchTab.dark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
              const Spacer(),
              Text(
                '{count} Pins Loaded'.trp({'count': resultsCount}),
                style: TextStyle(color: SearchTab.primary, fontSize: 13.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 125.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFE4F0E8),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.map_outlined,
                  size: 95.sp,
                  color: const Color(0xFF9CBCA9),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 9.h,
                  ),
                  decoration: BoxDecoration(
                    color: SearchTab.primary,
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Text(
                    '{count} Providers'.trp({'count': resultsCount}),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROVIDER CARD
// =====================================================

class _ResultCard extends StatelessWidget {
  final SearchItemEntity item;

  final VoidCallback onTap;
  final VoidCallback onBook;

  const _ResultCard({
    required this.item,
    required this.onTap,
    required this.onBook,
  });

  static const Color primary = SearchTab.primary;
  static const Color dark = SearchTab.dark;
  static const Color secondary = SearchTab.secondary;
  static const Color lightBlue = SearchTab.lightBlue;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: dark,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      item.specialty,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: secondary, fontSize: 12.5.sp),
                    ),
                    SizedBox(height: 5.h),
                    _buildRating(),
                  ],
                ),
              ),
            ],
          ),

          if (item.isVerified != null && item.isVerified!) ...[
            SizedBox(height: 12.h),
            _tag(Icons.verified_outlined, 'Verified'.tr),
          ],

          SizedBox(height: 13.h),

          Row(
            children: [
              Expanded(child: _actionButton('View Profile'.tr, false, onTap)),
              SizedBox(width: 8.w),
              Expanded(child: _actionButton('Book Visit'.tr, true, onBook)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return Container(
      width: 55.w,
      height: 55.w,
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(15.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: item.imageUrl != null && item.imageUrl!.isNotEmpty
          ? Image.network(
              item.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _imagePlaceholder(),
            )
          : _imagePlaceholder(),
    );
  }

  Widget _imagePlaceholder() {
    return Icon(Icons.person, color: primary, size: 31.sp);
  }

  Widget _buildRating() {
    if (item.rating == null) {
      return const SizedBox.shrink();
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4.w,
      children: [
        Icon(Icons.star, color: primary, size: 16.sp),
        Text(
          item.rating!.toStringAsFixed(1),
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
          ),
        ),
        Text('•', style: TextStyle(color: secondary)),
        Text(
          '({count} reviews)'.trp({'count': item.reviewsCount ?? 0}),
          style: TextStyle(color: secondary, fontSize: 11.5.sp),
        ),
        Text('•', style: TextStyle(color: secondary)),
        Text(
          '${item.distance != null ? item.distance!.toStringAsFixed(1) : ''} mi',
          style: TextStyle(color: secondary, fontSize: 11.5.sp),
        ),
      ],
    );
  }

  Widget _tag(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: primary),
          SizedBox(width: 4.w),
          Text(
            text,
            style: TextStyle(
              color: primary,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(String label, bool filled, VoidCallback onPressed) {
    return SizedBox(
      height: 39.h,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: filled ? primary : SearchTab.background,
          foregroundColor: filled ? Colors.white : dark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
