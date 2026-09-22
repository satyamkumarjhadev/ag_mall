import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ag_mall/core/constants/app_constants.dart';
import 'package:ag_mall/core/constants/app_colors.dart';
import 'package:ag_mall/models/category_model.dart';
import 'package:ag_mall/widgets/Product_Card_Widget.dart';
import 'package:ag_mall/widgets/image_builder.dart';
import 'package:ag_mall/notifiers/category_notifier.dart';
import 'package:ag_mall/screens/navigation/NavigationButton.dart';

import '../../core/routing/app_routes.dart';

class CategoryTabBarDelegate extends SliverPersistentHeaderDelegate {
  final WidgetRef ref;
  final List<CategoryModel> rootCategories;
  final bool isLoading;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const CategoryTabBarDelegate({
    required this.ref,
    required this.rootCategories,
    required this.isLoading,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  double get minExtent => 190.h;

  @override
  double get maxExtent => 190.h;

  @override
  bool shouldRebuild(CategoryTabBarDelegate old) =>
      old.selectedIndex != selectedIndex || old.rootCategories.length != rootCategories.length || old.isLoading != isLoading;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 190.h,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10.r,
                  offset: Offset(0, 4.h),
                ),
              ]
            : null,
      ),
      child: isLoading
          ? _buildLoadingTabs()
          : GridView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 15.w,
                crossAxisSpacing: 6.h,
                childAspectRatio: 1.1, // Adjusted for Flipkart style look
              ),
              itemCount: rootCategories.length,
              itemBuilder: (context, index) {
                final isSelected = index == selectedIndex;
                final category = rootCategories[index];
                return GestureDetector(
                  onTap: () {
                    onTabSelected(index);
                    context.push(
                      '/category-items/${category.docId}',
                      extra: {
                        'categoryName': category.name,
                        'sortBy': 'Popularity',
                      },
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon / image section
                      _CategoryTabIcon(
                        category: category,
                        isSelected: isSelected,
                      ),
                      SizedBox(height: 6.h),
                      // Label
                      Expanded(
                        child: Text(
                          category.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? AppColors.brandSeed : AppColors.textPrimary.withValues(alpha: 0.9),
                            letterSpacing: -0.2,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildLoadingTabs() {
    return GridView.builder(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8.w,
        crossAxisSpacing: 12.h,
        childAspectRatio: 1.1,
      ),
      itemCount: 8,
      itemBuilder: (_, __) => Column(
        children: [
          Container(
            width: 58.w,
            height: 58.w,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            width: 45.w,
            height: 10.h,
            color: AppColors.shimmerBase,
          ),
        ],
      ),
    );
  }
}

class _CategoryTabIcon extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  const _CategoryTabIcon({required this.category, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58.w,
      height: 58.w,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.brandSeed.withValues(alpha: 0.12) : const Color(0xffF0F5FF), // Flipkart-ish light blue bg
        borderRadius: BorderRadius.circular(18.r),
        border: isSelected ? Border.all(color: AppColors.brandSeed, width: 1.5.w) : Border.all(color: Colors.white, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(4.w),
      clipBehavior: Clip.antiAlias,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: category.imageUrl != null
            ? ImageBuilder(
                url: category.imageUrl,
                fit: BoxFit.contain, // Contain usually looks better for icons
                errorWidget: Icon(Icons.category_outlined, size: 24.sp, color: AppColors.grey500),
              )
            : Icon(Icons.category_outlined, size: 24.sp, color: isSelected ? AppColors.brandSeed : AppColors.grey500),
      ),
    );
  }
}
