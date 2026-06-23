import 'package:flutter/material.dart';
import 'package:ag_mall/core/constants/app_constants.dart';
import 'package:ag_mall/core/constants/app_colors.dart';
import 'package:ag_mall/models/category_model.dart';
import 'package:ag_mall/widgets/Product_Card_Widget.dart';
import 'package:ag_mall/models/delivery_model.dart';
import 'package:ag_mall/core/routing/app_router.dart';
import 'package:ag_mall/core/routing/app_routes.dart';
import 'package:ag_mall/utils/locationProviders.dart' as loc;
import 'package:ag_mall/widgets/SlidersWidget.dart';
import 'package:ag_mall/widgets/app_loader.dart';
import 'package:ag_mall/notifiers/coupon_notifier.dart';
import 'package:ag_mall/models/coupon_model.dart';
import 'package:ag_mall/notifiers/story_notifier.dart';
import 'package:ag_mall/models/story_item_model.dart';
import 'package:ag_mall/notifiers/brand_notifier.dart';
import 'package:ag_mall/models/brand_model.dart';
import 'package:ag_mall/notifiers/flash_sale_notifier.dart';
import 'package:ag_mall/notifiers/buy_again_notifier.dart';
import 'package:ag_mall/notifiers/order_notifier.dart';
import 'package:ag_mall/notifiers/user_notifier.dart';
import 'package:ag_mall/widgets/image_builder.dart';

class CategoryTabBarDelegate extends SliverPersistentHeaderDelegate {
  final List<CategoryModel> rootCategories;
  final bool isLoading;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const CategoryTabBarDelegate({
    required this.rootCategories,
    required this.isLoading,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  double get minExtent => 100;

  @override
  double get maxExtent => 100;

  @override
  bool shouldRebuild(CategoryTabBarDelegate old) =>
      old.selectedIndex != selectedIndex ||
      old.rootCategories.length != rootCategories.length ||
      old.isLoading != isLoading;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: isLoading
          ? _buildLoadingTabs()
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              // +1 for the "All" tab
              itemCount: rootCategories.length + 1,
              itemBuilder: (context, index) {
                final isSelected = index == selectedIndex;
                return GestureDetector(
                  onTap: () => onTabSelected(index),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon / image
                        if (index == 0)
                          _AllTabIcon(isSelected: isSelected)
                        else
                          _CategoryTabIcon(
                            category: rootCategories[index - 1],
                            isSelected: isSelected,
                          ),
                        const SizedBox(height: 3),
                        // Label
                        Text(
                          index == 0
                              ? 'All'
                              : _shortName(rootCategories[index - 1].name),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.brandSeed
                                : AppColors.grey600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Animated underline
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isSelected ? 22 : 0,
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: AppColors.brandSeed,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildLoadingTabs() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          width: 40,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  // Trim long category names to keep tabs compact
  String _shortName(String name) {
    const maxLen = 8;
    if (name.length <= maxLen) return name;
    return '${name.substring(0, maxLen - 1)}…';
  }
}

class _AllTabIcon extends StatelessWidget {
  final bool isSelected;
  const _AllTabIcon({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.brandSeed : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.shopping_basket,
        size: 22,
        color: isSelected ? Colors.white : AppColors.grey600,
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
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.brandSeed.withValues(alpha: 0.1)
            : AppColors.grey100,
        shape: BoxShape.circle,
        border: isSelected
            ? Border.all(color: AppColors.brandSeed, width: 1.5)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: category.imageUrl != null
          ? ImageBuilder(
              url: category.imageUrl,
              fit: BoxFit.cover,
              errorWidget: Icon(Icons.category_outlined,
                  size: 20, color: AppColors.grey500),
            )
          : Icon(Icons.category_outlined,
              size: 20,
              color: isSelected ? AppColors.brandSeed : AppColors.grey500),
    );
  }
}
