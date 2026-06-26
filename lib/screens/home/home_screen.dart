import 'dart:async';

import 'package:ag_mall/screens/home/footer_card.dart';
import 'package:ag_mall/widgets/app_shimmer.dart';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fade_shimmer/fade_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:ag_mall/core/app_version_config/remote_config_service.dart';
import 'package:ag_mall/core/constants/app_config.dart';
import 'package:ag_mall/core/theme/app_theme.dart';
import 'package:ag_mall/features/searchLog/providers/popular_search_provider.dart';
import 'package:ag_mall/features/searchLog/providers/search_log_provider.dart';
import 'package:ag_mall/models/category_model.dart';
import 'package:ag_mall/models/pack_variant_model.dart';
import 'package:ag_mall/models/product_model.dart';
import 'package:ag_mall/notifiers/cart_notifier.dart';
import 'package:ag_mall/notifiers/category_notifier.dart';
import 'package:ag_mall/notifiers/product_notifier.dart';
import 'package:ag_mall/models/warehouse_model.dart';
// import 'package:ag_mall/screens/home/all_category_tab_bar.dart';
import 'package:ag_mall/screens/home/buy_again_card.dart';
import 'package:ag_mall/screens/home/horizontal_product_strip.dart';
import 'package:ag_mall/services/warehouse_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ag_mall/widgets/components.dart';
import 'package:ag_mall/widgets/image_builder.dart';
import 'package:tuple/tuple.dart';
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
import 'package:ag_mall/widgets/not_reacheable_widget.dart';


import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
 
import 'package:tuple/tuple.dart';

// ---------------------------------------------------------------------------
// HomeScreen
// ---------------------------------------------------------------------------

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchActive = false;
  Timer? _debounce;
  int _selectedTab = 0;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus && !_isSearchActive) {
        setState(() => _isSearchActive = true);
      }
    });
  }

  // @override
  // void dispose() {
  //   _scrollController.dispose();
  //   _searchController.dispose();
  //   _searchFocusNode.dispose();
  //   _debounce?.cancel();
  //   super.dispose();
  // }

  Future<void> _onSearchChanged(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final trimmed = query.trim();
      ref.read(productSearchQueryProvider.notifier).state = trimmed;
    });
    final active = query.isNotEmpty;
    if (active != _isSearchActive) {
      setState(() => _isSearchActive = active);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    ref.read(productSearchQueryProvider.notifier).state = '';
    setState(() => _isSearchActive = false);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final selectedWarehouses = ref.watch(resolvedWarehouseProvider);
    final cart = ref.watch(cartProvider).value;
    final categoriesAsync = ref.watch(categoryProvider);
    final rootCategories = ref.watch(categoryTreeProvider);
    final nearestWarehouseAsync = ref.watch(nearestWarehouseProvider);

    ref.listen<AsyncValue<Warehouse?>>(nearestWarehouseProvider, (_, next) {
      next.whenData((warehouse) {
        if (warehouse != null &&
            ref.read(resolvedWarehouseProvider).isNotEmpty) {
          final ids = ref.read(resolvedWarehouseProvider);
          ref
              .read(cartProvider.notifier)
              .setActiveWarehouse(ids.isNotEmpty ? ids.first : null);
        }

        if (warehouse == null) {
          debugPrint('[Home] No nearest warehouse detected');
        }
      });
    });

    final cartItemCount = cart?.items
            .where((i) => !i.isSubscription)
            .fold<int>(0, (sum, i) => sum + i.quantity) ??
        0;

    // Keep selected tab in bounds as categories load/change
    final maxTab = rootCategories.length;
    final safeTab = _selectedTab.clamp(0, maxTab);
    if (safeTab != _selectedTab) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => setState(() => _selectedTab = safeTab));
    }

    return PopScope(
      canPop: !_isSearchActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clearSearch();
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceSecondary,
        body: Stack(
          children: [
            CustomScrollView(
              controller: _isSearchActive ? null : _scrollController,
              physics: _isSearchActive
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              slivers: [
                // ── App bar + search ──────────────────────────────
                SliverAppBar(
                  pinned: true,
                  stretch: false,
                  elevation: 0,
                  toolbarHeight: 68.h,
                  centerTitle: false,
                  backgroundColor:
                      AppTheme.lightTheme.appBarTheme.backgroundColor,
                  surfaceTintColor: Colors.transparent,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.r),
                      bottomRight: Radius.circular(20.r),
                    ),
                  ),
                  title: const _AppBarContent(),
                  // actions: [
                  //   IconButton(
                  //     icon: const Icon(Icons.notifications_none_rounded,
                  //         color: AppColors.onBrand),
                  //     onPressed: () =>
                  //         context.push(AppRoutes.notificationScreen),
                  //   ),
                  //   IconButton(
                  //     icon: const Icon(Icons.inventory_2_outlined,
                  //         color: AppColors.onBrand),
                  //     onPressed: () => context.push(AppRoutes.stockAlertScreen),
                  //   ),
                  //   SizedBox(width: 4.w),
                  // ],
                  bottom: PreferredSize(
                    preferredSize: Size.fromHeight(56.h),
                    child: Container(
                      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        style: TextStyle(
                            fontSize: 13.sp, color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search products, brands...',
                          hintStyle: TextStyle(
                              color: AppColors.textHint, fontSize: 13.sp),
                          prefixIcon: Icon(Icons.search_rounded,
                              color: AppColors.brandSeed, size: 20.sp),
                          suffixIcon: _isSearchActive
                              ? Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: AppActionChip(
                                      label: "Clear",
                                      icon: Icons.clear,
                                      onTap: _clearSearch),
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                            borderSide: const BorderSide(
                                color: AppColors.border, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                            borderSide: const BorderSide(
                                color: AppColors.brandSeed, width: 1.0),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Category tab bar (pinned) ─────────────────────
                // if (!_isSearchActive)
                //   SliverPersistentHeader(
                //     pinned: false,
                //     delegate: CategoryTabBarDelegate(
                //       rootCategories: rootCategories,
                //       isLoading: categoriesAsync.isLoading,
                //       selectedIndex: safeTab,
                //       onTabSelected: (i) => setState(() => _selectedTab = i),
                //     ),
                //   ),

                // ── Search results ────────────────────────────────
                if (_isSearchActive) ...[
                  _SearchResultsSliver(
                    warehouseIds: selectedWarehouses,
                    onClear: _clearSearch,
                  ),
                ] else ...[
                  // ── Warehouses ──────────────────────────────────
                  // const WarehouseSliver(),

// for testing
                  if (nearestWarehouseAsync.hasValue &&
                      nearestWarehouseAsync.value == null)
                    const SliverFillRemaining(
                      hasScrollBody: true,
                      child: NotReachableArea(),
                    )
                  else ...[
                    // ── Hero banner slider ──────────────────────────
                    SliverToBoxAdapter(child: SliderWidget()),

                    // ── Story strip ─────────────────────────────────
                    const StoryStripSliver(),

                    // ── Quick Actions ───────────────────────────────

                    QuickActionsSliver(),

                    // ── Flash Sale ───────────────────────────────────
                    FlashSaleSliver(warehouseIds: selectedWarehouses),

                    // ── Buy Again ────────────────────────────────────
                    const BuyAgainSliver(),
                    // ── Offers / Coupons ────────────────────────────

                    const OffersSliver(),

                    // ── Best Deals ──────────────────────────────────

                    DiscountSliver(warehouseIds: selectedWarehouses),

                    // // ── Quick Delivery ──────────────────────────────
                    // SliverToBoxAdapter(
                    //   child: HorizontalProductStrip(
                    //     title: 'Quick Delivery',
                    //     icon: Icons.electric_bolt_rounded,
                    //     iconColor: AppColors.warningDark,
                    //     onSeeAll: () => context.push(AppRoutes.quickDelivery),
                    //     deliveryType: DeliveryType.quick,
                    //     warehouseIds: selectedWarehouses,
                    //     maxItems: 8,
                    //   ),
                    // ),

                    // ── New Arrivals ─────────────────────────────────

                    NewProductsSliver(warehouseIds: selectedWarehouses),

                    // ── Featured Brands ──────────────────────────────

                    const FeaturedBrandsSliver(),

                    // ── Subscribe & Save ────────────────────────────

                    // ── Category grid (driven by selected tab) ──────
                    if (categoriesAsync.isLoading)
                      SliverToBoxAdapter(child: _buildCategoryShimmer())
                    else if (rootCategories.isNotEmpty) ...[
                      if (safeTab == 0)
                        ...rootCategories.map(
                          (cat) => SliverToBoxAdapter(
                              child: _CategorySection(
                                  category: cat, showTitle: true)),
                        )
                      else
                        SliverToBoxAdapter(
                          child: _CategorySection(
                            category: rootCategories[safeTab - 1],
                            showTitle: false,
                          ),
                        ),
                    ],
                  ],

                  SliverToBoxAdapter(
                    child: SizedBox(height: cartItemCount > 0 ? 88.h : 24.h),
                  ),

                  SliverToBoxAdapter(child: MobileFooterCard())
                ],
              ],
            ),

            // // ── Floating cart bar ─────────────────────────────────
            // if (cartItemCount > 0)
            //   Positioned(
            //     bottom: 12.h,
            //     left: 16.w,
            //     right: 16.w,
            //     child: _buildCartBar(cartItemCount),
            //   ),
          ],
        ),
      ),
    );
  }

  // ── Loading shimmer placeholder ───────────────────────────────────────────

  Widget _buildCategoryShimmer() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 4.h),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
          childAspectRatio: 0.78,
        ),
        itemBuilder: (_, __) => AppShimmer(
          height: 100,
          width: 100,
          radius: 14,
        ),
      ),
    );
  }

  // ── Floating cart bar ─────────────────────────────────────────────────────

  Widget _buildCartBar(int itemCount) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.cart),
      child: Container(
        height: 60.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.brandSeed, AppColors.brand100],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandSeed.withValues(alpha: 0.45),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Icon(Icons.shopping_cart_rounded,
                color: Colors.white70, size: 20.sp),
            SizedBox(width: 10.w),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                      fontSize: 13.sp, color: Colors.white, height: 1.4),
                  children: [
                    TextSpan(
                      text:
                          '$itemCount ${itemCount == 1 ? 'item' : 'items'} in cart',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.sp),
                    ),
                    const TextSpan(text: '\n'),
                    TextSpan(
                      text: 'Tap to view cart',
                      style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
            ),
            Container(
                width: 1,
                height: 30.h,
                color: Colors.white.withValues(alpha: 0.25)),
            SizedBox(width: 14.w),
            Text(
              'VIEW\nCART',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12.sp,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 14.sp),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category Section — uses subcategoriesProvider as fallback
// ---------------------------------------------------------------------------

class _CategorySection extends ConsumerWidget {
  final CategoryModel category;
  final bool showTitle;

  const _CategorySection({required this.category, required this.showTitle});

  int _crossAxisCount(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w < 360) return 2;
    if (w < 600) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = category.children?.isNotEmpty == true
        ? category.children!
        : ref.watch(subcategoriesProvider(category.docId));

    if (children.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(
        top: showTitle ? 16.h : 10.h,
        bottom: 6.h,
        left: 16.w,
        right: 16.w,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle) _buildHeader(context, category),
          GridView.builder(
            padding: EdgeInsets.fromLTRB(0, 10.h, 0, 0),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: children.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _crossAxisCount(context),
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 5.h,
              mainAxisExtent: 118.h,
            ),
            itemBuilder: (ctx, i) => _CategoryTile(
              category: children[i],
              parentCategoryId: category.docId,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final String parentCategoryId;

  const _CategoryTile({
    required this.category,
    required this.parentCategoryId,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: () => context.push(
        '/category-items/$parentCategoryId',
        extra: {
          'categoryName': category.name,
          'subcategoryId': category.id,
        },
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: category.imageUrl != null
                  ? ImageBuilder(url: category.imageUrl, fit: BoxFit.cover)
                  : Icon(Icons.category_outlined,
                      size: 26.sp, color: AppColors.statusDelayed),
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            category.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildHeader(BuildContext context, CategoryModel category) {
  return Row(
    children: [
      Expanded(
        child: Text(
          category.name,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      InkWell(
        onTap: () => context.push(
          AppRoutes.categoryItemsPath(category.docId),
          extra: {'categoryName': category.name},
        ),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
          child: Text(
            'See all',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.brandSeed,
            ),
          ),
        ),
      ),
    ],
  );
}
// ---------------------------------------------------------------------------
// Category tab bar delegate — real Firestore categories
// ---------------------------------------------------------------------------

// ── Tab icon widgets ──────────────────────────────────────────────────────────

// ---------------------------------------------------------------------------
// Search Results Sliver
// ---------------------------------------------------------------------------

class _SearchResultsSliver extends ConsumerWidget {
  final List<String>? warehouseIds;
  final VoidCallback onClear;

  const _SearchResultsSliver({
    required this.warehouseIds,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final results = ref.watch(searchedProductsProvider);
    final query = ref.watch(productSearchQueryProvider);

    // Log only when results come back empty — actionable product-gap data.
    ref.listen(searchedProductsProvider, (_, next) {
      next.whenData((products) {
        final q = ref.read(productSearchQueryProvider);
        if (products.isEmpty && q.isNotEmpty) {
          ref.read(submitSearchLogProvider)(
            keyword: q,
            hubId: warehouseIds?.join(',') ?? '',
            serviceArea: ref
                    .read(loc.currentLocationProvider)
                    .asData
                    ?.value
                    ?.fullAddress ??
                'Unknown Location',
          );
        }
      });
    });
// Fetch trending searches for empty state (could be optimized to avoid refetching on every keystroke, but generally fast and not a big deal)
    final popularSearches = ref.watch(fetchTrendingSearchesProvider);

    if (query.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 18.w,
            vertical: 10.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Popular Searches
              Text(
                "Popular Searches",
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 14.h),

              popularSearches.when(
                loading: () => const AppLoader(size: 24),
                error: (e, __) {
                  print('Error loading popular searches: $e');
                  return Text(
                    'Failed to load',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.error,
                    ),
                  );
                },
                data: (searches) => Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: searches
                      .map((s) => AppActionChip(
                            label: s.keyword,
                            icon: Icons.trending_up_rounded,
                            onTap: () {
                              ref
                                  .read(productSearchQueryProvider.notifier)
                                  .state = s.keyword;
                              // increment search count for this term
                              ref.read(incrementSearchCount)(s.keyword);
                            },
                          ))
                      .toList(),
                ),
              ),

              SizedBox(height: 40.h),

              /// Empty Search Illustration
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 110.w,
                        width: 110.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary.withOpacity(0.08),
                        ),
                        child: Icon(
                          Icons.search_rounded,
                          size: 52.sp,
                          color: scheme.primary,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Text(
                        'Search Products',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 30.w,
                        ),
                        child: Text(
                          'Find groceries, daily essentials and more instantly',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return results.when(
      loading: () => const SliverFillRemaining(
        child: Center(
          child: AppLoader(),
        ),
      ),
      error: (_, __) => SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 54.sp,
                color: scheme.error,
              ),
              SizedBox(height: 12.h),
              Text(
                'Something went wrong',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      data: (products) {
        if (products.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 30.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 110.w,
                      width: 110.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.error.withOpacity(0.08),
                      ),
                      child: Icon(
                        Icons.search_off_rounded,
                        size: 52.sp,
                        color: scheme.error,
                      ),
                    ),
                    SizedBox(height: 22.h),
                    Text(
                      'No products found',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'We couldn’t find anything for "$query"',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 8.h,
          ),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _SearchResultTile(
                    product: products[index],
                    onTap: onClear,
                  ),
                );
              },
              childCount: products.length,
            ),
          ),
        );
      },
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final firstVariant =
        product.packVariants.isNotEmpty ? product.packVariants.first : null;

    final price = firstVariant?.price;
    final mrp = firstVariant?.mrp;

    final imageUrl =
        product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

    return InkWell(
      borderRadius: BorderRadius.circular(24.r),
      onTap: () {
        onTap();
        context.goToProductDetails(product);
      },
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: scheme.outlineVariant.withOpacity(0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            /// Product Image
            Hero(
              tag: product.id!,
              child: Container(
                width: 78.w,
                height: 78.w,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.image_not_supported_outlined,
                            color: scheme.primary,
                            size: 26.sp,
                          ),
                        )
                      : Icon(
                          Icons.shopping_bag_outlined,
                          color: scheme.primary,
                          size: 28.sp,
                        ),
                ),
              ),
            ),

            SizedBox(width: 14.w),

            /// Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Product Name
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  /// Brand
                  if (product.brandName != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      product.brandName!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],

                  SizedBox(height: 10.h),

                  /// Price Section
                  Row(
                    children: [
                      if (price != null)
                        Text(
                          '${AppConfig.currencySymbol}${price.toStringAsFixed(0)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: scheme.primary,
                          ),
                        ),
                      if (mrp != null && price != null && mrp > price) ...[
                        SizedBox(width: 8.w),
                        Text(
                          '${AppConfig.currencySymbol}${mrp.toStringAsFixed(0)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                          child: Text(
                            '${(((mrp - price) / mrp) * 100).round()}% OFF',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.successDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            /// Arrow
            Container(
              height: 36.w,
              width: 36.w,
              decoration: BoxDecoration(
                color: scheme.primary.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14.sp,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// ---------------------------------------------------------------------------
// App Bar Content
// ---------------------------------------------------------------------------

class _AppBarContent extends ConsumerWidget {
  const _AppBarContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(loc.currentLocationProvider).asData?.value;
    final warehouse = ref.watch(nearestWarehouseProvider).asData?.value;

    final address = location != null && location.fullAddress.isNotEmpty
        ? location.fullAddress
        : 'Detecting location...';

    String? etaText;
    if (location != null && warehouse != null) {
      final roadDistance = ref
          .watch(loc.roadDistanceBetweenCoordinatesProvider(
            Tuple2(LatLng(location.latitude, location.longitude),
                LatLng(warehouse.latitude, warehouse.longitude)),
          ))
          .asData
          ?.value;

      // if (roadDistance != null) {
      //   final km = roadDistance / 1000;
      //   etaText = '${(km * 5).toStringAsFixed(0)} min';
      // }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Text(
                AppConfig.appName,
                style: TextStyle(
                    fontSize: 25.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onBrand),
              ),
            ),
            if (etaText != null) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.onBrand.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.electric_bolt_rounded,
                        color: AppColors.statusDelayed, size: 10.sp),
                    SizedBox(width: 2.w),
                    Text(etaText,
                        style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onBrand)),
                  ],
                ),
              ),
            ],
          ],
        ),
        Text(address,
            style: TextStyle(
                fontSize: 11.sp,
                color: AppColors.onBrand.withValues(alpha: 0.8)),
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Quick Actions
// ---------------------------------------------------------------------------
class QuickActionsSliver extends StatelessWidget {
  const QuickActionsSliver({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      QuickAction(
        icon: Icons.category_rounded,
        title: 'Categories',
        subtitle: 'Shop by categories',
        bgColor: AppColors.warningBg,
        iconColor: AppColors.warningDark,
        route: AppRoutes.category,
        imageUrl:
            'https://images.unsplash.com/photo-1441986300917-64674bd600d8',
      ),
      QuickAction(
        icon: Icons.shopping_bag_rounded,
        title: 'New Arrivals',
        subtitle: 'Latest products',
        bgColor: AppColors.infoLight,
        iconColor: AppColors.infoBright,
        route: AppRoutes.brandScreen,
        imageUrl: 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d',
      ),
      QuickAction(
        icon: Icons.local_offer_rounded,
        title: 'Offers',
        subtitle: 'Save more today',
        bgColor: AppColors.successLight,
        iconColor: AppColors.successDark,
        route: AppRoutes.offers,
        imageUrl:
            'https://images.unsplash.com/photo-1607083206968-13611e3d76db',
      ),
    ];
    return SliverToBoxAdapter(
      child: CarouselSlider.builder(
        itemCount: actions.length,
        itemBuilder: (context, index, realIndex) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: QuickActionCard(
              item: actions[index],
            ),
          );
        },
        options: CarouselOptions(
          height: 150.h,
          viewportFraction: 0.48,
          // shows ~2 items
          enlargeCenterPage: false,

          enableInfiniteScroll: true,
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 3),
        ),
      ),
    );
  }
}

class QuickActionCard extends StatelessWidget {
  final QuickAction item;

  const QuickActionCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: () => context.push(item.route),
      child: Ink(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: Image.network(item.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: AppColors.onBrand.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, size: 18.sp, color: item.iconColor),
                  ),
                  const Spacer(),
                  Text(item.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.onBrand,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 2.h),
                  Text(item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.onBrand.withValues(alpha: 0.85))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuickAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color bgColor;
  final Color iconColor;
  final String route;
  final String imageUrl;

  const QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bgColor,
    required this.iconColor,
    required this.route,
    required this.imageUrl,
  });
}

// ---------------------------------------------------------------------------
// Section Header
// ---------------------------------------------------------------------------

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2)),
        ),
        if (onSeeAll != null)
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onSeeAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text('See all',
                  style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }
}

class WarehouseSliver extends ConsumerWidget {
  const WarehouseSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warehousesAsync = ref.watch(warehousesInRangeProvider);
    final selectedId = ref.watch(selectedWarehousesProvider).firstOrNull;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
      sliver: SliverToBoxAdapter(
        child: warehousesAsync.when(
          loading: () => SizedBox(
            height: 130.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(right: 16.w),
              itemCount: 3,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (_, __) => AppShimmer(
                width: 170.w,
                height: 130.h,
                radius: 16,
              ),
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (warehouseDistances) {
            if (warehouseDistances.isEmpty) return const SizedBox.shrink();
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                color: Colors.white,
              ),
              margin: EdgeInsets.only(top: 8.h),
              height: 170.h,
              child: Column(
                children: [
                  warehouseDistances.length == 1
                      ? SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Reachable Warehouses',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                  Expanded(
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.only(right: 16.w),
                      itemCount: warehouseDistances.length,
                      separatorBuilder: (_, __) => SizedBox(width: 10.w),
                      itemBuilder: (context, i) {
                        final wd = warehouseDistances[i];
                        final w = wd.warehouse;
                        final isSelected = w.id == selectedId;
                        final hasImage = w.imageUrl?.isNotEmpty ?? false;

                        return GestureDetector(
                          onTap: () {
                            if (w.id != null) {
                              ref
                                  .read(selectedWarehousesProvider.notifier)
                                  .state = [w.id!];
                              ref
                                  .read(cartProvider.notifier)
                                  .setActiveWarehouse(w.id);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 170.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.brandSeed
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isSelected
                                      ? AppColors.brandSeed
                                          .withValues(alpha: 0.25)
                                      : Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14.r),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // ── Background image / colour ──────────────
                                  hasImage
                                      ? ImageBuilder(
                                          url: w.imageUrl!,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                AppColors.brandSeed,
                                                AppColors.brand100,
                                              ],
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.storefront_rounded,
                                            size: 48.sp,
                                            color: Colors.white
                                                .withValues(alpha: 0.15),
                                          ),
                                        ),

                                  // ── Dark gradient overlay ──────────────────
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.65),
                                        ],
                                        stops: const [0.35, 1.0],
                                      ),
                                    ),
                                  ),

                                  // ── Top-right: status badge ────────────────
                                  Positioned(
                                    top: 8.h,
                                    right: 8.w,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 7.w, vertical: 3.h),
                                      decoration: BoxDecoration(
                                        color: w.isActive
                                            ? AppColors.success
                                            : AppColors.error,
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 5,
                                            height: 5,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            w.isActive ? 'Open' : 'Closed',
                                            style: TextStyle(
                                              fontSize: 9.sp,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // ── Bottom: name + radius ──────────────────
                                  Positioned(
                                    left: 10.w,
                                    right: 10.w,
                                    bottom: 10.h,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          w.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            shadows: const [
                                              Shadow(
                                                blurRadius: 4,
                                                color: Colors.black54,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Row(
                                          children: [
                                            Icon(Icons.my_location_rounded,
                                                size: 10.sp,
                                                color: Colors.white70),
                                            SizedBox(width: 3.w),
                                            Text(
                                              '${w.quickdeliveryRadiusKm.toStringAsFixed(1)} km radius',
                                              style: TextStyle(
                                                fontSize: 9.5.sp,
                                                color: Colors.white70,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // ── Selected checkmark ─────────────────────
                                  if (isSelected)
                                    Positioned(
                                      top: 8.h,
                                      left: 8.w,
                                      child: Container(
                                        padding: EdgeInsets.all(3.w),
                                        decoration: BoxDecoration(
                                          color: AppColors.brandSeed,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.check_rounded,
                                            size: 12.sp, color: Colors.white),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class OffersSliver extends ConsumerWidget {
  const OffersSliver({super.key});

  static const _cardWidth = 220.0;

  Color _bgColor(CouponType type) {
    switch (type) {
      case CouponType.percentage:
        return AppColors.accentPurple;
      case CouponType.flat:
        return AppColors.discount;
      case CouponType.bogo:
        return AppColors.infoBright;
      case CouponType.subscription:
        return AppColors.warningDark;
    }
  }

  String _discountLabel(CouponModel c) {
    switch (c.type) {
      case CouponType.percentage:
        return '${c.value?.toStringAsFixed(0)}% OFF';
      case CouponType.flat:
        return '₹${c.value?.toStringAsFixed(0)} OFF';
      case CouponType.bogo:
        return 'Buy ${c.buyQty} Get ${c.getQty} Free';
      case CouponType.subscription:
        return '${c.value?.toStringAsFixed(0)}% for Subs';
    }
  }

  String _typeLabel(CouponType type) {
    switch (type) {
      case CouponType.percentage:
        return '% OFF';
      case CouponType.flat:
        return 'FLAT';
      case CouponType.bogo:
        return 'BOGO';
      case CouponType.subscription:
        return 'SUB';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final couponsAsync = ref.watch(couponsStreamProvider);

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
      sliver: SliverToBoxAdapter(
        child: couponsAsync.when(
          loading: () => Column(
            children: [
              SectionHeader(
                title: 'Offers & Coupons',
                icon: Icons.local_offer_rounded,
                iconColor: AppColors.warning,
              ),
              SizedBox(
                height: 110.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(right: 16.w),
                  itemCount: 3,
                  separatorBuilder: (_, __) => SizedBox(width: 10.w),
                  itemBuilder: (_, __) => AppShimmer(
                    width: _cardWidth,
                    height: 110.h,
                    radius: 14,
                  ),
                ),
              ),
            ],
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (coupons) {
            final active = coupons
                .where((c) => c.isActive && !c.isExpired && c.isStarted)
                .toList();
            if (active.isEmpty) return const SizedBox.shrink();

            return Column(
              children: [
                SectionHeader(
                  title: 'Offers & Coupons',
                  icon: Icons.new_releases_rounded,
                  iconColor: AppColors.brandSeed,
                ),
                SizedBox(
                  height: 110.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(right: 16.w),
                    itemCount: active.length,
                    separatorBuilder: (_, __) => SizedBox(width: 10.w),
                    itemBuilder: (context, i) {
                      final coupon = active[i];
                      final bg = _bgColor(coupon.type);

                      return SizedBox(
                        width: _cardWidth,
                        child: GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: coupon.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Code "${coupon.code}" copied!'),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // ── Background gradient ───────────────────
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        bg,
                                        bg.withValues(alpha: 0.75),
                                      ],
                                    ),
                                  ),
                                ),

                                // ── Decorative circle ─────────────────────
                                Positioned(
                                  right: -20,
                                  top: -20,
                                  child: Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.onBrand
                                          .withValues(alpha: 0.08),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 30,
                                  bottom: -30,
                                  child: Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.onBrand
                                          .withValues(alpha: 0.06),
                                    ),
                                  ),
                                ),

                                // ── Left: coupon code + min order ─────────
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  width: _cardWidth * 0.6,
                                  child: Padding(
                                    padding: EdgeInsets.all(10.w),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6.w, vertical: 2.h),
                                          decoration: BoxDecoration(
                                            color: AppColors.onBrand
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(4.r),
                                          ),
                                          child: Text(
                                            _typeLabel(coupon.type),
                                            style: TextStyle(
                                              fontSize: 8.sp,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.onBrand,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              coupon.code,
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.onBrand,
                                                letterSpacing: 1.5,
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Text(
                                              coupon.minOrder > 0
                                                  ? 'Min order ₹${coupon.minOrder.toStringAsFixed(0)}'
                                                  : 'No min order',
                                              style: TextStyle(
                                                fontSize: 9.sp,
                                                color: AppColors.onBrand
                                                    .withValues(alpha: 0.85),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // ── Dashed divider ────────────────────────
                                Positioned(
                                  left: _cardWidth * 0.6,
                                  top: 8,
                                  bottom: 8,
                                  child: CustomPaint(
                                    painter: _DashedLinePainter(),
                                    size: const Size(1, double.infinity),
                                  ),
                                ),

                                // ── Right: discount value + expiry ────────
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  bottom: 0,
                                  width: _cardWidth * 0.4,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8.w, vertical: 8.h),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _discountLabel(coupon),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.onBrand,
                                            height: 1.2,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          'Expires\n${_formatDate(coupon.expiryDate)}',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 8.sp,
                                            color: AppColors.onBrand
                                                .withValues(alpha: 0.8),
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) => '${dt.day} ${_month(dt.month)} ${dt.year}';

  String _month(int m) => const [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ][m];
}

// ---------------------------------------------------------------------------
// Story Strip Sliver
// ---------------------------------------------------------------------------

class StoryStripSliver extends ConsumerWidget {
  const StoryStripSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(allStoriesProvider);

    return storiesAsync.when(
      loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      data: (stories) {
        // Group stories by categoryId — one bubble per category, preserving
        // the order of first appearance and using the first story's image.
        final Map<String, StoryItemModel> byCategory = {};
        for (final s in stories) {
          byCategory.putIfAbsent(s.categoryId, () => s);
        }
        final groups = byCategory.values.toList();
        if (groups.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: 95,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: groups.length,
                separatorBuilder: (_, __) => SizedBox(width: 14.w),
                itemBuilder: (context, i) {
                  final story = groups[i];
                  return _StoryBubble(story: story);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StoryBubble extends StatelessWidget {
  final StoryItemModel story;

  const _StoryBubble({required this.story});

  static const _ringPad = 2.5;
  static const _gapPad = 2.0;
  static const _radius = 31.0;

  @override
  Widget build(BuildContext context) {
    final imageUrl = story.hasMedia ? story.primaryMediaUrl : null;

    return GestureDetector(
      onTap: () => context.pushNamed(
        RouteNames.itemStory,
        pathParameters: {'docId': story.categoryId},
      ),
      child: SizedBox(
        width: 78.w,
        height: 20.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Gradient ring → white gap → image
            Container(
              padding: const EdgeInsets.all(_ringPad),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.brandSeed, AppColors.brand100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(_gapPad),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: CircleAvatar(
                  radius: _radius,
                  backgroundColor: AppColors.border,
                  backgroundImage:
                      imageUrl != null ? NetworkImage(imageUrl) : null,
                  onBackgroundImageError: imageUrl != null ? (_, __) {} : null,
                  child: imageUrl == null
                      ? Icon(Icons.shopping_bag_outlined,
                          size: 22.sp, color: AppColors.brandSeed)
                      : null,
                ),
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              story.title,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// New Arrivals Sliver
// ---------------------------------------------------------------------------

class NewProductsSliver extends ConsumerStatefulWidget {
  final List<String>? warehouseIds;

  const NewProductsSliver({super.key, this.warehouseIds});

  @override
  ConsumerState<NewProductsSliver> createState() => _NewProductsSliverState();
}

class _NewProductsSliverState extends ConsumerState<NewProductsSliver> {
  static const _cardWidth = 200.0;

  static const _cardHeight = 230.0;
  static const _maxItems = 10;

  ProductsParams get _params =>
      ProductsParams(warehouseIds: widget.warehouseIds);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      RemoteConfigService().checkForUpdate(context);
    });
    Future.microtask(
      () =>
          ref.read(paginatedProductsProvider(_params).notifier).loadProducts(),
    );
  }

  @override
  void didUpdateWidget(covariant NewProductsSliver old) {
    super.didUpdateWidget(old);
    if (old.warehouseIds != widget.warehouseIds) {
      Future.microtask(
        () => ref
            .read(paginatedProductsProvider(_params).notifier)
            .loadProducts(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paginatedProductsProvider(_params));
    final theme = Theme.of(context);

    if (state.isLoading && state.products.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
        sliver: SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(),
            child: Column(
              children: [
                SectionHeader(
                  title: AppStrings.newArrivals,
                  icon: Icons.new_releases_rounded,
                  iconColor: AppColors.brandSeed,
                ),
                SizedBox(
                  height: _cardHeight,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(right: 16.w),
                    itemCount: 4,
                    separatorBuilder: (_, __) => SizedBox(width: 12.w),
                    itemBuilder: (_, __) => AppShimmer.productSkeleton(
                      width: _cardWidth,
                      height: _cardHeight,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final sorted = [...state.products]..sort((a, b) {
        if (a.createdAt == null && b.createdAt == null) return 0;
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;
        return b.createdAt!.compareTo(a.createdAt!);
      });
    final items = sorted.take(_maxItems).toList();

    if (items.isEmpty)
      return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      sliver: SliverToBoxAdapter(
        child: Container(
          decoration: BoxDecoration(
              border: Border.all(color: AppColors.brandSeed),
              gradient: LinearGradient(colors: [
                AppColors.border,
                AppColors.priceStrikethrough,
              ]),
              borderRadius: BorderRadius.circular(20.r)),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                SectionHeader(
                  title: AppStrings.newArrivals,
                  icon: Icons.new_releases_rounded,
                  iconColor: AppColors.brandSeed,
                ),
                SizedBox(
                  height: 10.h,
                ),
                SizedBox(
                  height: _cardHeight,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(right: 16.w),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => SizedBox(width: 12.w),
                    itemBuilder: (context, i) {
                      final product = items[i];
                      final variant = product.activePackVariants.isNotEmpty
                          ? product.activePackVariants.first
                          : null;
                      final price = variant?.price;
                      final mrp = variant?.mrp;
                      final imageUrl = product.imageUrls.isNotEmpty
                          ? product.imageUrls.first
                          : null;

                      return GestureDetector(
                        onTap: () => context.goToProductDetails(product),
                        child: SizedBox(
                          width: _cardWidth,
                          child: Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    SizedBox(
                                      height: _cardHeight * .99,
                                      width: double.infinity,
                                      child: imageUrl != null
                                          ? Image.network(imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Icon(
                                                    Icons
                                                        .image_not_supported_outlined,
                                                    color: AppColors.border,
                                                    size: 32.sp,
                                                  ))
                                          : Icon(Icons.shopping_bag_outlined,
                                              color: AppColors.border,
                                              size: 32.sp),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.brandSeed,
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                        ),
                                        child: Text('NEW',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 9.sp,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.5)),
                                      ),
                                    ),
                                    Positioned(
                                      left: 6,
                                      bottom: 6,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.badge,
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                        ),
                                        child: price != null
                                            ? Row(
                                                children: [
                                                  Text(
                                                    '₹${price.toStringAsFixed(0)}',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.background,
                                                    ),
                                                  ),
                                                  // if (mrp != null &&
                                                  //     mrp > price) ...[
                                                  //   SizedBox(width: 4.w),
                                                  //   Text(
                                                  //     '₹${mrp.toStringAsFixed(0)}',
                                                  //     style: TextStyle(
                                                  //       fontSize: 10.sp,
                                                  //       color: AppColors
                                                  //           .colorBlack,
                                                  //       decoration:
                                                  //           TextDecoration
                                                  //               .lineThrough,
                                                  //     ),
                                                  //   ),
                                                  // ],
                                                ],
                                              )
                                            : SizedBox.shrink(),
                                      ),
                                    ),
                                    Positioned(
                                      left: 6,
                                      bottom: 6,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                          vertical: 4.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.badge,
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                        ),
                                        child: price != null
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '₹${price.toStringAsFixed(0)}',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.background,
                                                    ),
                                                  ),
                                                  if (mrp != null &&
                                                      mrp > price) ...[
                                                    SizedBox(width: 6.w),
                                                    Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                        horizontal: 4.w,
                                                        vertical: 1.h,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .background,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4.r),
                                                      ),
                                                      child: Text(
                                                        '${(((mrp - price) / mrp) * 100).round()}% OFF',
                                                        style: TextStyle(
                                                          fontSize: 9.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppColors.badge,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                  ],
                                ),
                                // Expanded(
                                //   child: Padding(
                                //     padding: EdgeInsets.all(8.w),
                                //     child: Column(
                                //       crossAxisAlignment:
                                //           CrossAxisAlignment.start,
                                //       children: [
                                //         Text(
                                //           product.name,
                                //           style: TextStyle(
                                //             fontSize: 11.sp,
                                //             fontWeight: FontWeight.w600,
                                //             color: AppColors.textPrimary,
                                //           ),
                                //           maxLines: 2,
                                //           overflow: TextOverflow.ellipsis,
                                //         ),
                                //         if (product.tags.isNotEmpty) ...[
                                //           SizedBox(height: 4.h),
                                //           Text(
                                //             product.tags.join(', '),
                                //             maxLines: 1,
                                //             overflow: TextOverflow.ellipsis,
                                //             style: TextStyle(
                                //               fontSize: 8.sp,
                                //               color: AppColors.brandSeed,
                                //               fontWeight: FontWeight.w600,
                                //             ),
                                //           ),
                                //         ],
                                //         const Spacer(),
                                //         if (price != null)
                                //           Row(
                                //             children: [
                                //               Text(
                                //                 '₹${price.toStringAsFixed(0)}',
                                //                 style: TextStyle(
                                //                   fontSize: 12.sp,
                                //                   fontWeight: FontWeight.w700,
                                //                   color: AppColors.price,
                                //                 ),
                                //               ),
                                //               if (mrp != null &&
                                //                   mrp > price) ...[
                                //                 SizedBox(width: 4.w),
                                //                 Text(
                                //                   '₹${mrp.toStringAsFixed(0)}',
                                //                   style: TextStyle(
                                //                     fontSize: 10.sp,
                                //                     color: AppColors
                                //                         .priceStrikethrough,
                                //                     decoration: TextDecoration
                                //                         .lineThrough,
                                //                   ),
                                //                 ),
                                //               ],
                                //             ],
                                //           ),
                                //       ],
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Discount / Best Deals Sliver
// ---------------------------------------------------------------------------

class DiscountSliver extends ConsumerStatefulWidget {
  final List<String>? warehouseIds;

  const DiscountSliver({super.key, this.warehouseIds});

  @override
  ConsumerState<DiscountSliver> createState() => _DiscountSliverState();
}

class _DiscountSliverState extends ConsumerState<DiscountSliver> {
  static const _cardWidth = 160.0;
  static const _cardHeight = 210.0;
  static const _maxItems = 12;

  ProductsParams get _params =>
      ProductsParams(warehouseIds: widget.warehouseIds);

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () =>
          ref.read(paginatedProductsProvider(_params).notifier).loadProducts(),
    );
  }

  @override
  void didUpdateWidget(covariant DiscountSliver old) {
    super.didUpdateWidget(old);
    if (old.warehouseIds != widget.warehouseIds) {
      Future.microtask(
        () => ref
            .read(paginatedProductsProvider(_params).notifier)
            .loadProducts(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paginatedProductsProvider(_params));
    final theme = Theme.of(context);

    if (state.isLoading && state.products.isEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [
              SizedBox(
                height: _cardHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(right: 16.w),
                  itemCount: 4,
                  separatorBuilder: (_, __) => SizedBox(width: 12.w),
                  itemBuilder: (_, __) => AppShimmer.productSkeleton(
                    width: _cardWidth,
                    height: _cardHeight,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Only products with a real discount, sorted best-deal first
    final discounted = state.products
        .where((p) => p.discountPercent != null && p.discountPercent! >= 1)
        .toList()
      ..sort(
          (a, b) => (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0));
    final items = discounted.take(_maxItems).toList();

    if (items.isEmpty) {
      return SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      sliver: SliverToBoxAdapter(
        child: Container(
          height: _cardHeight + 100.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.discount.withOpacity(0.12),
                AppColors.discount.withOpacity(0.04),
              ],
            ),
            border: Border.all(
              color: AppColors.discount.withOpacity(0.15),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                top: 20,
                right: 20,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        const Color.fromARGB(255, 75, 7, 221).withOpacity(0.12),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 20,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        const Color.fromARGB(255, 75, 7, 221).withOpacity(0.12),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SectionHeader(
                      title: 'Best Deals',
                      icon: Icons.local_fire_department_rounded,
                      iconColor: AppColors.discount,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(
                    height: _cardHeight,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.only(right: 16.w),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => SizedBox(width: 12.w),
                      itemBuilder: (context, i) {
                        final product = items[i];

                        final imageUrl = product.imageUrls.isNotEmpty
                            ? product.imageUrls.first
                            : null;

                        return GestureDetector(
                          onTap: () => context.goToProductDetails(product),
                          child: SizedBox(
                            width: _cardWidth,
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: AppColors.discount
                                      .withValues(alpha: 0.25),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.discount
                                        .withValues(alpha: 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ── Image with discount ribbon ──────────────
                                  SizedBox(
                                    height: 150.h,
                                    width: double.infinity,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        imageUrl != null
                                            ? Image.network(
                                                imageUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    Container(
                                                  color: AppColors.border
                                                      .withValues(alpha: 0.3),
                                                  child: Icon(
                                                      Icons
                                                          .image_not_supported_outlined,
                                                      color: AppColors.border,
                                                      size: 32.sp),
                                                ),
                                              )
                                            : Container(
                                                color: AppColors.border
                                                    .withValues(alpha: 0.3),
                                                child: Icon(
                                                    Icons.shopping_bag_outlined,
                                                    color: AppColors.border,
                                                    size: 32.sp),
                                              ),
                                        // Gradient overlay at bottom of image
                                      ],
                                    ),
                                  ),
                                  // ── Info ───────────────────────────────────
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                          9.w, 7.h, 9.w, 7.h),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.name,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (product.tags.isNotEmpty) ...[
                                            SizedBox(height: 4.h),
                                            Text(
                                              product.tags.join(', '),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 8.sp,
                                                color: AppColors.brandSeed,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                          const Spacer(),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '₹${product.price.toStringAsFixed(0)}',
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.price,
                                                ),
                                              ),
                                              if (product.mrp != null) ...[
                                                SizedBox(width: 5.w),
                                                Text(
                                                  '₹${product.mrp!.toStringAsFixed(0)}',
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    color: AppColors
                                                        .priceStrikethrough,
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// ---------------------------------------------------------------------------
// Featured Brands Sliver
// ---------------------------------------------------------------------------

class FeaturedBrandsSliver extends ConsumerWidget {
  const FeaturedBrandsSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandsAsync = ref.watch(brandsProvider);

    const cardCount = 5;

    return brandsAsync.when(
      loading: () => SliverPadding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
        sliver: SliverToBoxAdapter(
          child: SizedBox(
            height: 200.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cardCount,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (_, __) => _BrandLogoShimmer(),
            ),
          ),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(
        child: SizedBox.shrink(),
      ),
      data: (brands) {
        final active = brands.where((b) => b.isActive).toList();

        if (active.isEmpty) {
          return const SliverToBoxAdapter(
            child: SizedBox.shrink(),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
          sliver: SliverToBoxAdapter(
            child: Container(
              height: 280.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandSeed.withOpacity(0.08),
                    AppColors.brandSeed.withOpacity(0.02),
                  ],
                ),
                border: Border.all(
                  color: AppColors.brandSeed.withOpacity(0.12),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  children: [
                    SectionHeader(
                      title: 'Featured Brands',
                      icon: Icons.verified_rounded,
                      iconColor: AppColors.brandSeed,
                      onSeeAll: () => context.push(AppRoutes.brandScreen),
                    ),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: active.length,
                        separatorBuilder: (_, __) => SizedBox(width: 12.w),
                        itemBuilder: (context, index) {
                          return _BrandLogoChip(
                            brand: active[index],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Brand Logo Card
// ---------------------------------------------------------------------------

class _BrandLogoChip extends StatelessWidget {
  final BrandModel brand;

  const _BrandLogoChip({
    required this.brand,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.categoryItemsPath('all'),
        extra: {
          'brandId': brand.id,
          'brandName': brand.name,
          'categoryName': brand.name,
        },
      ),
      child: Container(
        width: 200.w,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 208, 89, 89),
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20.r),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 176.h,
                child: brand.logoUrl != null
                    ? ImageBuilder(
                        url: brand.logoUrl!,
                        fit: BoxFit.cover,
                        errorWidget: _BrandInitial(
                          name: brand.name,
                        ),
                      )
                    : _BrandInitial(
                        name: brand.name,
                      ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.statusPlaced,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20.r),
                ),
              ),
              child: Text(
                brand.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.badgeText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandInitial extends StatelessWidget {
  final String name;

  const _BrandInitial({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brandSeed.withValues(alpha: 0.1),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.brandSeed,
          ),
        ),
      ),
    );
  }
}

class _BrandLogoShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      width: 90.w,
      height: 100.h,
      radius: 14,
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.onBrand.withValues(alpha: 0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    const dashH = 5.0;
    const gap = 4.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, y + dashH), paint);
      y += dashH + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ---------------------------------------------------------------------------
// Flash Sale Sliver
// ---------------------------------------------------------------------------

class FlashSaleSliver extends ConsumerStatefulWidget {
  final List<String>? warehouseIds;

  const FlashSaleSliver({super.key, this.warehouseIds});

  @override
  ConsumerState<FlashSaleSliver> createState() => _FlashSaleSliverState();
}

class _FlashSaleSliverState extends ConsumerState<FlashSaleSliver> {
  static const _cardHeight = 205.0;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Tick every second to update the countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    // Pre-load products if not already loaded
    Future.microtask(() {
      ref
          .read(paginatedProductsProvider(
                  ProductsParams(warehouseIds: widget.warehouseIds))
              .notifier)
          .loadProducts();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _twoDigit(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final sale = ref.watch(liveFlashSaleProvider);
    if (sale == null) return const SliverToBoxAdapter(child: SizedBox.shrink());

    final remaining = sale.timeRemaining;
    if (remaining == Duration.zero) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final h = remaining.inHours;
    final m = remaining.inMinutes.remainder(60);
    final s = remaining.inSeconds.remainder(60);
    final countdownText = h > 0
        ? '${_twoDigit(h)}:${_twoDigit(m)}:${_twoDigit(s)}'
        : '${_twoDigit(m)}:${_twoDigit(s)}';

    final productState = ref.watch(
      paginatedProductsProvider(
          ProductsParams(warehouseIds: widget.warehouseIds)),
    );
    final saleProducts = productState.products
        .where((p) => sale.productIds.contains(p.id))
        .toList();

    if (saleProducts.isEmpty && !productState.isLoading) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FlashSaleHeader(
            title: sale.title,
            subtitle: sale.subtitle,
            countdownText: countdownText,
          ),
          SizedBox(
            height: _cardHeight,
            child: productState.isLoading && saleProducts.isEmpty
                ? ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: 4,
                    separatorBuilder: (_, __) => SizedBox(width: 12.w),
                    itemBuilder: (_, __) => AppShimmer.productSkeleton(
                      width: 140.w,
                      height: _cardHeight,
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                    itemCount: saleProducts.length,
                    separatorBuilder: (_, __) => SizedBox(width: 12.w),
                    itemBuilder: (context, i) => _FlashSaleCard(
                      product: saleProducts[i],
                      saleDiscountPercent: sale.discountPercent,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FlashSaleHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String countdownText;

  const _FlashSaleHeader({
    required this.title,
    required this.subtitle,
    required this.countdownText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.errorDeep, AppColors.errorLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.errorLight.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Lightning icon badge
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bolt_rounded, color: Colors.white, size: 20.sp),
          ),
          SizedBox(width: 10.w),
          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 10.sp,
                    ),
                  ),
              ],
            ),
          ),
          // Countdown chip
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ENDS IN',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 8.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3), width: 1),
                ),
                child: Text(
                  countdownText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlashSaleCard extends StatelessWidget {
  final ProductModel product;
  final double? saleDiscountPercent;

  const _FlashSaleCard({
    required this.product,
    this.saleDiscountPercent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variant = product.activePackVariants.isNotEmpty
        ? product.activePackVariants.first
        : null;
    final price = variant?.price;
    final mrp = variant?.mrp;
    final imageUrl =
        product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

    final displayDiscount =
        saleDiscountPercent?.round() ?? product.discountPercent?.round();

    return GestureDetector(
      onTap: () => context.goToProductDetails(product),
      child: SizedBox(
        width: 150,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColors.discount.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.discount.withValues(alpha: 0.07),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image area
              SizedBox(
                height: 110.h,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageUrl != null
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppColors.border.withValues(alpha: 0.3),
                              child: Icon(Icons.image_not_supported_outlined,
                                  color: AppColors.border, size: 28.sp),
                            ),
                          )
                        : Container(
                            color: AppColors.border.withValues(alpha: 0.3),
                            child: Icon(Icons.shopping_bag_outlined,
                                color: AppColors.border, size: 28.sp),
                          ),
                    // Flash badge top-left
                    Positioned(
                      top: 7,
                      left: 7,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.errorDeep, AppColors.errorLight],
                          ),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt_rounded,
                                color: Colors.white, size: 9.sp),
                            SizedBox(width: 2.w),
                            Text(
                              displayDiscount != null
                                  ? '$displayDiscount% OFF'
                                  : 'FLASH',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Info
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(9.w, 7.h, 9.w, 7.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      if (price != null)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${price.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.price,
                              ),
                            ),
                            if (mrp != null && mrp > price) ...[
                              SizedBox(width: 5.w),
                              Text(
                                '₹${mrp.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: AppColors.priceStrikethrough,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buy Again Sliver
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// HomeScreen
// ---------------------------------------------------------------------------

// class HomeScreen extends ConsumerStatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   ConsumerState<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends ConsumerState<HomeScreen> {
//   final ScrollController _scrollController = ScrollController();
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _searchFocusNode = FocusNode();
//   bool _isSearchActive = false;
//   Timer? _debounce;
//   int _selectedTab = 0;

//   // ── Lifecycle ─────────────────────────────────────────────────────────────

//   @override
//   void initState() {
//     super.initState();
//     _searchFocusNode.addListener(() {
//       if (_searchFocusNode.hasFocus && !_isSearchActive) {
//         setState(() => _isSearchActive = true);
//       }
//     });
//   }

//   // @override
//   // void dispose() {
//   //   _scrollController.dispose();
//   //   _searchController.dispose();
//   //   _searchFocusNode.dispose();
//   //   _debounce?.cancel();
//   //   super.dispose();
//   // }

//   Future<void> _onSearchChanged(String query) async {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(const Duration(milliseconds: 400), () {
//       final trimmed = query.trim();
//       ref.read(productSearchQueryProvider.notifier).state = trimmed;
//     });
//     final active = query.isNotEmpty;
//     if (active != _isSearchActive) {
//       setState(() => _isSearchActive = active);
//     }
//   }

//   void _clearSearch() {
//     _searchController.clear();
//     _searchFocusNode.unfocus();
//     ref.read(productSearchQueryProvider.notifier).state = '';
//     setState(() => _isSearchActive = false);
//   }

//   // ── Build ─────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final selectedWarehouses = ref.watch(resolvedWarehouseProvider);
//     final cart = ref.watch(cartProvider).value;
//     final categoriesAsync = ref.watch(categoryProvider);
//     final rootCategories = ref.watch(categoryTreeProvider);
//     final nearestWarehouseAsync = ref.watch(nearestWarehouseProvider);

//     ref.listen<AsyncValue<Warehouse?>>(nearestWarehouseProvider, (_, next) {
//       next.whenData((warehouse) {
//         if (warehouse != null &&
//             ref.read(resolvedWarehouseProvider).isNotEmpty) {
//           final ids = ref.read(resolvedWarehouseProvider);
//           ref
//               .read(cartProvider.notifier)
//               .setActiveWarehouse(ids.isNotEmpty ? ids.first : null);
//         }

//         if (warehouse == null) {
//           debugPrint('[Home] No nearest warehouse detected');
//         }
//       });
//     });

//     final cartItemCount = cart?.items
//             .where((i) => !i.isSubscription)
//             .fold<int>(0, (sum, i) => sum + i.quantity) ??
//         0;

//     // Keep selected tab in bounds as categories load/change
//     final maxTab = rootCategories.length;
//     final safeTab = _selectedTab.clamp(0, maxTab);
//     if (safeTab != _selectedTab) {
//       WidgetsBinding.instance
//           .addPostFrameCallback((_) => setState(() => _selectedTab = safeTab));
//     }

//     return PopScope(
//       canPop: !_isSearchActive,
//       onPopInvokedWithResult: (didPop, _) {
//         if (!didPop) _clearSearch();
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.surfaceSecondary,
//         body: Stack(
//           children: [
//             CustomScrollView(
//               controller: _isSearchActive ? null : _scrollController,
//               physics: _isSearchActive
//                   ? const NeverScrollableScrollPhysics()
//                   : const BouncingScrollPhysics(),
//               slivers: [
//                 // ── App bar + search ──────────────────────────────
//                 SliverAppBar(
//                   pinned: true,
//                   stretch: false,
//                   elevation: 0,
//                   toolbarHeight: 68.h,
//                   centerTitle: false,
//                   backgroundColor:
//                       AppTheme.lightTheme.appBarTheme.backgroundColor,
//                   surfaceTintColor: Colors.transparent,
//                   clipBehavior: Clip.antiAlias,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.only(
//                       bottomLeft: Radius.circular(20.r),
//                       bottomRight: Radius.circular(20.r),
//                     ),
//                   ),
//                   title: const _AppBarContent(),
//                   actions: [
//                     IconButton(
//                       icon: const Icon(Icons.notifications_none_rounded,
//                           color: AppColors.onBrand),
//                       onPressed: () =>
//                           context.push(AppRoutes.notificationScreen),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.inventory_2_outlined,
//                           color: AppColors.onBrand),
//                       onPressed: () => context.push(AppRoutes.stockAlertScreen),
//                     ),
//                     SizedBox(width: 4.w),
//                   ],
//                   bottom: PreferredSize(
//                     preferredSize: Size.fromHeight(56.h),
//                     child: Container(
//                       padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
//                       child: TextField(
//                         controller: _searchController,
//                         focusNode: _searchFocusNode,
//                         onChanged: _onSearchChanged,
//                         textInputAction: TextInputAction.search,
//                         style: TextStyle(
//                             fontSize: 13.sp, color: AppColors.textPrimary),
//                         decoration: InputDecoration(
//                           hintText: 'Search products, brands...',
//                           hintStyle: TextStyle(
//                               color: AppColors.textHint, fontSize: 13.sp),
//                           prefixIcon: Icon(Icons.search_rounded,
//                               color: AppColors.brandSeed, size: 20.sp),
//                           suffixIcon: _isSearchActive
//                               ? Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: AppActionChip(
//                                       label: "Clear",
//                                       icon: Icons.clear,
//                                       onTap: _clearSearch),
//                                 )
//                               : null,
//                           filled: true,
//                           fillColor: AppColors.surface,
//                           contentPadding: EdgeInsets.zero,
//                           isDense: true,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(25.r),
//                             borderSide: BorderSide.none,
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(25.r),
//                             borderSide: const BorderSide(
//                                 color: AppColors.border, width: 1.5),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(25.r),
//                             borderSide: const BorderSide(
//                                 color: AppColors.brandSeed, width: 1.0),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),

//                 // ── Category tab bar (pinned) ─────────────────────
//                 // if (!_isSearchActive)
//                 //   SliverPersistentHeader(
//                 //     pinned: false,
//                 //     delegate: CategoryTabBarDelegate(
//                 //       rootCategories: rootCategories,
//                 //       isLoading: categoriesAsync.isLoading,
//                 //       selectedIndex: safeTab,
//                 //       onTabSelected: (i) => setState(() => _selectedTab = i),
//                 //     ),
//                 //   ),

//                 // ── Search results ────────────────────────────────
//                 if (_isSearchActive) ...[
//                   _SearchResultsSliver(
//                     warehouseIds: selectedWarehouses,
//                     onClear: _clearSearch,
//                   ),
//                 ] else ...[
//                   // ── Warehouses ──────────────────────────────────
//                   // const WarehouseSliver(),

// // for testing
//                   if (nearestWarehouseAsync.hasValue &&
//                       nearestWarehouseAsync.value == null)
//                     const SliverFillRemaining(
//                       hasScrollBody: true,
//                       child: NotReachableArea(),
//                     )
//                   else ...[
//                     // ── Hero banner slider ──────────────────────────
//                     SliverToBoxAdapter(child: SliderWidget()),

//                     // ── Story strip ─────────────────────────────────
//                     const StoryStripSliver(),

//                     // ── Quick Actions ───────────────────────────────
//                     SliverToBoxAdapter(
//                       child: Padding(
//                         padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 4.h),
//                         child: Text(
//                           'What are you looking for?',
//                           style: TextStyle(
//                             fontSize: 16.sp,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                             letterSpacing: -0.3,
//                           ),
//                         ),
//                       ),
//                     ),
//                     QuickActionsSliver(),

//                     // ── Flash Sale ───────────────────────────────────
//                     FlashSaleSliver(warehouseIds: selectedWarehouses),

//                     // ── Buy Again ────────────────────────────────────
//                     const BuyAgainSliver(),
//                     // ── Offers / Coupons ────────────────────────────
//                     SectionHeader(
//                       title: 'Offers & Coupons',
//                       icon: Icons.local_offer_rounded,
//                       iconColor: AppColors.warning,
//                     ),
//                     const OffersSliver(),

//                     // ── Best Deals ──────────────────────────────────
//                     SectionHeader(
//                       title: 'Best Deals',
//                       icon: Icons.local_fire_department_rounded,
//                       iconColor: AppColors.discount,
//                     ),

//                     DiscountSliver(warehouseIds: selectedWarehouses),

//                     // // ── Quick Delivery ──────────────────────────────
//                     // SliverToBoxAdapter(
//                     //   child: HorizontalProductStrip(
//                     //     title: 'Quick Delivery',
//                     //     icon: Icons.electric_bolt_rounded,
//                     //     iconColor: AppColors.warningDark,
//                     //     onSeeAll: () => context.push(AppRoutes.quickDelivery),
//                     //     deliveryType: DeliveryType.quick,
//                     //     warehouseIds: selectedWarehouses,
//                     //     maxItems: 8,
//                     //   ),
//                     // ),

//                     // ── New Arrivals ─────────────────────────────────
//                     SectionHeader(
//                       title: AppStrings.newArrivals,
//                       icon: Icons.new_releases_rounded,
//                       iconColor: AppColors.brandSeed,
//                     ),
//                     NewProductsSliver(warehouseIds: selectedWarehouses),

//                     // ── Featured Brands ──────────────────────────────
//                     SectionHeader(
//                       title: 'Featured Brands',
//                       icon: Icons.verified_rounded,
//                       iconColor: AppColors.brandSeed,
//                       onSeeAll: () => context.push(AppRoutes.brandScreen),
//                     ),
//                     const FeaturedBrandsSliver(),

//                     // ── Subscribe & Save ────────────────────────────

//                     // ── Category grid (driven by selected tab) ──────
//                     if (categoriesAsync.isLoading)
//                       SliverToBoxAdapter(child: _buildCategoryShimmer())
//                     else if (rootCategories.isNotEmpty) ...[
//                       if (safeTab == 0)
//                         ...rootCategories.map(
//                           (cat) => SliverToBoxAdapter(
//                               child: _CategorySection(
//                                   category: cat, showTitle: true)),
//                         )
//                       else
//                         SliverToBoxAdapter(
//                           child: _CategorySection(
//                             category: rootCategories[safeTab - 1],
//                             showTitle: false,
//                           ),
//                         ),
//                     ],
//                   ],

//                   SliverToBoxAdapter(
//                     child: SizedBox(height: cartItemCount > 0 ? 88.h : 24.h),
//                   ),
//                 ],
//               ],
//             ),

//             // // ── Floating cart bar ─────────────────────────────────
//             // if (cartItemCount > 0)
//             //   Positioned(
//             //     bottom: 12.h,
//             //     left: 16.w,
//             //     right: 16.w,
//             //     child: _buildCartBar(cartItemCount),
//             //   ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Loading shimmer placeholder ───────────────────────────────────────────

//   Widget _buildCategoryShimmer() {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 4.h),
//       child: GridView.builder(
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         itemCount: 8,
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 4,
//           crossAxisSpacing: 8.w,
//           mainAxisSpacing: 8.h,
//           childAspectRatio: 0.78,
//         ),
//         itemBuilder: (_, __) => AppShimmer(
//           height: 100,
//           width: 100,
//           radius: 14,
//         ),
//       ),
//     );
//   }

//   // ── Floating cart bar ─────────────────────────────────────────────────────

//   Widget _buildCartBar(int itemCount) {
//     return GestureDetector(
//       onTap: () => context.push(AppRoutes.cart),
//       child: Container(
//         height: 60.h,
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [AppColors.brandSeed, AppColors.brand100],
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//           ),
//           borderRadius: BorderRadius.circular(16.r),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.brandSeed.withValues(alpha: 0.45),
//               blurRadius: 14,
//               offset: const Offset(0, 5),
//             ),
//           ],
//         ),
//         padding: EdgeInsets.symmetric(horizontal: 16.w),
//         child: Row(
//           children: [
//             Icon(Icons.shopping_cart_rounded,
//                 color: Colors.white70, size: 20.sp),
//             SizedBox(width: 10.w),
//             Expanded(
//               child: RichText(
//                 text: TextSpan(
//                   style: TextStyle(
//                       fontSize: 13.sp, color: Colors.white, height: 1.4),
//                   children: [
//                     TextSpan(
//                       text:
//                           '$itemCount ${itemCount == 1 ? 'item' : 'items'} in cart',
//                       style: TextStyle(
//                           fontWeight: FontWeight.w700, fontSize: 13.sp),
//                     ),
//                     const TextSpan(text: '\n'),
//                     TextSpan(
//                       text: 'Tap to view cart',
//                       style: TextStyle(color: Colors.white70, fontSize: 11.sp),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             Container(
//                 width: 1,
//                 height: 30.h,
//                 color: Colors.white.withValues(alpha: 0.25)),
//             SizedBox(width: 14.w),
//             Text(
//               'VIEW\nCART',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 12.sp,
//                 letterSpacing: 0.5,
//               ),
//             ),
//             SizedBox(width: 8.w),
//             Icon(Icons.arrow_forward_ios_rounded,
//                 color: Colors.white, size: 14.sp),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // Category Section — uses subcategoriesProvider as fallback
// // ---------------------------------------------------------------------------

// class _CategorySection extends ConsumerWidget {
//   final CategoryModel category;
//   final bool showTitle;

//   const _CategorySection({required this.category, required this.showTitle});

//   int _crossAxisCount(BuildContext context) {
//     final w = MediaQuery.of(context).size.width;
//     if (w < 360) return 2;
//     if (w < 600) return 3;
//     return 4;
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final children = category.children?.isNotEmpty == true
//         ? category.children!
//         : ref.watch(subcategoriesProvider(category.docId));

//     if (children.isEmpty) return const SizedBox.shrink();

//     return Padding(
//       padding: EdgeInsets.only(
//         top: showTitle ? 16.h : 10.h,
//         bottom: 6.h,
//         left: 16.w,
//         right: 16.w,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (showTitle) _buildHeader(context, category),
//           GridView.builder(
//             padding: EdgeInsets.fromLTRB(0, 10.h, 0, 0),
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: children.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: _crossAxisCount(context),
//               crossAxisSpacing: 8.w,
//               mainAxisSpacing: 5.h,
//               mainAxisExtent: 118.h,
//             ),
//             itemBuilder: (ctx, i) => _CategoryTile(
//               category: children[i],
//               parentCategoryId: category.docId,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _CategoryTile extends StatelessWidget {
//   final CategoryModel category;
//   final String parentCategoryId;

//   const _CategoryTile({
//     required this.category,
//     required this.parentCategoryId,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(14.r),
//       onTap: () => context.push(
//         '/category-items/$parentCategoryId',
//         extra: {
//           'categoryName': category.name,
//           'subcategoryId': category.id,
//         },
//       ),
//       child: Column(
//         children: [
//           Expanded(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(10.r),
//               child: category.imageUrl != null
//                   ? ImageBuilder(url: category.imageUrl, fit: BoxFit.cover)
//                   : Icon(Icons.category_outlined,
//                       size: 26.sp, color: AppColors.statusDelayed),
//             ),
//           ),
//           SizedBox(height: 5.h),
//           Text(
//             category.name,
//             textAlign: TextAlign.center,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: TextStyle(
//               fontSize: 10.sp,
//               fontWeight: FontWeight.w700,
//               height: 1.15,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// Widget _buildHeader(BuildContext context, CategoryModel category) {
//   return Row(
//     children: [
//       Expanded(
//         child: Text(
//           category.name,
//           style: TextStyle(
//             fontSize: 16.sp,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//       InkWell(
//         onTap: () => context.push(
//           AppRoutes.categoryItemsPath(category.docId),
//           extra: {'categoryName': category.name},
//         ),
//         borderRadius: BorderRadius.circular(8),
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
//           child: Text(
//             'See all',
//             style: TextStyle(
//               fontSize: 12.sp,
//               fontWeight: FontWeight.w600,
//               color: AppColors.brandSeed,
//             ),
//           ),
//         ),
//       ),
//     ],
//   );
// }
// // ---------------------------------------------------------------------------
// // Category tab bar delegate — real Firestore categories
// // ---------------------------------------------------------------------------

// // ── Tab icon widgets ──────────────────────────────────────────────────────────

// // ---------------------------------------------------------------------------
// // Search Results Sliver
// // ---------------------------------------------------------------------------

// class _SearchResultsSliver extends ConsumerWidget {
//   final List<String>? warehouseIds;
//   final VoidCallback onClear;

//   const _SearchResultsSliver({
//     required this.warehouseIds,
//     required this.onClear,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;

//     final results = ref.watch(searchedProductsProvider);
//     final query = ref.watch(productSearchQueryProvider);

//     // Log only when results come back empty — actionable product-gap data.
//     ref.listen(searchedProductsProvider, (_, next) {
//       next.whenData((products) {
//         final q = ref.read(productSearchQueryProvider);
//         if (products.isEmpty && q.isNotEmpty) {
//           ref.read(submitSearchLogProvider)(
//             keyword: q,
//             hubId: warehouseIds?.join(',') ?? '',
//             serviceArea: ref
//                     .read(loc.currentLocationProvider)
//                     .asData
//                     ?.value
//                     ?.fullAddress ??
//                 'Unknown Location',
//           );
//         }
//       });
//     });
// // Fetch trending searches for empty state (could be optimized to avoid refetching on every keystroke, but generally fast and not a big deal)
//     final popularSearches = ref.watch(fetchTrendingSearchesProvider);

//     if (query.isEmpty) {
//       return SliverFillRemaining(
//         hasScrollBody: true,
//         child: Padding(
//           padding: EdgeInsets.symmetric(
//             horizontal: 18.w,
//             vertical: 10.h,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               /// Popular Searches
//               Text(
//                 "Popular Searches",
//                 style: theme.textTheme.titleSmall?.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),

//               SizedBox(height: 14.h),

//               popularSearches.when(
//                 loading: () => const AppLoader(size: 24),
//                 error: (e, __) {
//                   print('Error loading popular searches: $e');
//                   return Text(
//                     'Failed to load',
//                     style: theme.textTheme.bodyMedium?.copyWith(
//                       color: scheme.error,
//                     ),
//                   );
//                 },
//                 data: (searches) => Wrap(
//                   spacing: 10.w,
//                   runSpacing: 10.h,
//                   children: searches
//                       .map((s) => AppActionChip(
//                             label: s.keyword,
//                             icon: Icons.trending_up_rounded,
//                             onTap: () {
//                               ref
//                                   .read(productSearchQueryProvider.notifier)
//                                   .state = s.keyword;
//                               // increment search count for this term
//                               ref.read(incrementSearchCount)(s.keyword);
//                             },
//                           ))
//                       .toList(),
//                 ),
//               ),

//               SizedBox(height: 40.h),

//               /// Empty Search Illustration
//               Expanded(
//                 child: Center(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Container(
//                         height: 110.w,
//                         width: 110.w,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: scheme.primary.withOpacity(0.08),
//                         ),
//                         child: Icon(
//                           Icons.search_rounded,
//                           size: 52.sp,
//                           color: scheme.primary,
//                         ),
//                       ),
//                       SizedBox(height: 24.h),
//                       Text(
//                         'Search Products',
//                         style: theme.textTheme.titleMedium?.copyWith(
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: 8.h),
//                       Padding(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 30.w,
//                         ),
//                         child: Text(
//                           'Find groceries, daily essentials and more instantly',
//                           textAlign: TextAlign.center,
//                           style: theme.textTheme.bodyMedium?.copyWith(
//                             color: scheme.onSurfaceVariant,
//                             height: 1.4,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return results.when(
//       loading: () => const SliverFillRemaining(
//         child: Center(
//           child: AppLoader(),
//         ),
//       ),
//       error: (_, __) => SliverFillRemaining(
//         child: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 Icons.error_outline_rounded,
//                 size: 54.sp,
//                 color: scheme.error,
//               ),
//               SizedBox(height: 12.h),
//               Text(
//                 'Something went wrong',
//                 style: theme.textTheme.bodyMedium?.copyWith(
//                   color: scheme.onSurfaceVariant,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       data: (products) {
//         if (products.isEmpty) {
//           return SliverFillRemaining(
//             child: Center(
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 30.w),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       height: 110.w,
//                       width: 110.w,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: scheme.error.withOpacity(0.08),
//                       ),
//                       child: Icon(
//                         Icons.search_off_rounded,
//                         size: 52.sp,
//                         color: scheme.error,
//                       ),
//                     ),
//                     SizedBox(height: 22.h),
//                     Text(
//                       'No products found',
//                       style: theme.textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 8.h),
//                     Text(
//                       'We couldn’t find anything for "$query"',
//                       textAlign: TextAlign.center,
//                       style: theme.textTheme.bodyMedium?.copyWith(
//                         color: scheme.onSurfaceVariant,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         return SliverPadding(
//           padding: EdgeInsets.symmetric(
//             horizontal: 14.w,
//             vertical: 8.h,
//           ),
//           sliver: SliverList(
//             delegate: SliverChildBuilderDelegate(
//               (context, index) {
//                 return Padding(
//                   padding: EdgeInsets.only(bottom: 10.h),
//                   child: _SearchResultTile(
//                     product: products[index],
//                     onTap: onClear,
//                   ),
//                 );
//               },
//               childCount: products.length,
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _SearchResultTile extends StatelessWidget {
//   final ProductModel product;
//   final VoidCallback onTap;

//   const _SearchResultTile({
//     required this.product,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;

//     final firstVariant =
//         product.packVariants.isNotEmpty ? product.packVariants.first : null;

//     final price = firstVariant?.price;
//     final mrp = firstVariant?.mrp;

//     final imageUrl =
//         product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

//     return InkWell(
//       borderRadius: BorderRadius.circular(24.r),
//       onTap: () {
//         onTap();
//         context.goToProductDetails(product);
//       },
//       child: Container(
//         padding: EdgeInsets.all(14.w),
//         decoration: BoxDecoration(
//           color: scheme.surface,
//           borderRadius: BorderRadius.circular(24.r),
//           border: Border.all(
//             color: scheme.outlineVariant.withOpacity(0.12),
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             /// Product Image
//             Hero(
//               tag: product.id!,
//               child: Container(
//                 width: 78.w,
//                 height: 78.w,
//                 decoration: BoxDecoration(
//                   color: scheme.surfaceContainerHighest,
//                   borderRadius: BorderRadius.circular(20.r),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(20.r),
//                   child: imageUrl != null
//                       ? Image.network(
//                           imageUrl,
//                           fit: BoxFit.cover,
//                           errorBuilder: (_, __, ___) => Icon(
//                             Icons.image_not_supported_outlined,
//                             color: scheme.primary,
//                             size: 26.sp,
//                           ),
//                         )
//                       : Icon(
//                           Icons.shopping_bag_outlined,
//                           color: scheme.primary,
//                           size: 28.sp,
//                         ),
//                 ),
//               ),
//             ),

//             SizedBox(width: 14.w),

//             /// Product Info
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   /// Product Name
//                   Text(
//                     product.name,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                     style: theme.textTheme.titleSmall?.copyWith(
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),

//                   /// Brand
//                   if (product.brandName != null) ...[
//                     SizedBox(height: 4.h),
//                     Text(
//                       product.brandName!,
//                       style: theme.textTheme.bodySmall?.copyWith(
//                         color: scheme.onSurfaceVariant,
//                       ),
//                     ),
//                   ],

//                   SizedBox(height: 10.h),

//                   /// Price Section
//                   Row(
//                     children: [
//                       if (price != null)
//                         Text(
//                           '${AppConfig.currencySymbol}${price.toStringAsFixed(0)}',
//                           style: theme.textTheme.titleMedium?.copyWith(
//                             fontWeight: FontWeight.bold,
//                             color: scheme.primary,
//                           ),
//                         ),
//                       if (mrp != null && price != null && mrp > price) ...[
//                         SizedBox(width: 8.w),
//                         Text(
//                           '${AppConfig.currencySymbol}${mrp.toStringAsFixed(0)}',
//                           style: theme.textTheme.bodySmall?.copyWith(
//                             decoration: TextDecoration.lineThrough,
//                             color: scheme.onSurfaceVariant,
//                           ),
//                         ),
//                         SizedBox(width: 8.w),
//                         Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 8.w,
//                             vertical: 3.h,
//                           ),
//                           decoration: BoxDecoration(
//                             color: AppColors.successLight,
//                             borderRadius: BorderRadius.circular(999.r),
//                           ),
//                           child: Text(
//                             '${(((mrp - price) / mrp) * 100).round()}% OFF',
//                             style: theme.textTheme.labelSmall?.copyWith(
//                               color: AppColors.successDark,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ],
//               ),
//             ),

//             SizedBox(width: 8.w),

//             /// Arrow
//             Container(
//               height: 36.w,
//               width: 36.w,
//               decoration: BoxDecoration(
//                 color: scheme.primary.withOpacity(0.10),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.arrow_forward_ios_rounded,
//                 size: 14.sp,
//                 color: scheme.primary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// // ---------------------------------------------------------------------------
// // App Bar Content
// // ---------------------------------------------------------------------------

// class _AppBarContent extends ConsumerWidget {
//   const _AppBarContent();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final location = ref.watch(loc.currentLocationProvider).asData?.value;
//     final warehouse = ref.watch(nearestWarehouseProvider).asData?.value;

//     final address = location != null && location.fullAddress.isNotEmpty
//         ? location.fullAddress
//         : 'Detecting location...';

//     String? etaText;
//     if (location != null && warehouse != null) {
//       final roadDistance = ref
//           .watch(loc.roadDistanceBetweenCoordinatesProvider(
//             Tuple2(LatLng(location.latitude, location.longitude),
//                 LatLng(warehouse.latitude, warehouse.longitude)),
//           ))
//           .asData
//           ?.value;

//       // if (roadDistance != null) {
//       //   final km = roadDistance / 1000;
//       //   etaText = '${(km * 5).toStringAsFixed(0)} min';
//       // }
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Row(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(5.0),
//               child: Text(
//                 AppConfig.appName,
//                 style: TextStyle(
//                     fontSize: 25.sp,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.onBrand),
//               ),
//             ),
//             if (etaText != null) ...[
//               SizedBox(width: 8.w),
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
//                 decoration: BoxDecoration(
//                   color: AppColors.onBrand.withValues(alpha: 0.2),
//                   borderRadius: BorderRadius.circular(20.r),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.electric_bolt_rounded,
//                         color: AppColors.statusDelayed, size: 10.sp),
//                     SizedBox(width: 2.w),
//                     Text(etaText,
//                         style: TextStyle(
//                             fontSize: 10.sp,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.onBrand)),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//         Text(address,
//             style: TextStyle(
//                 fontSize: 11.sp,
//                 color: AppColors.onBrand.withValues(alpha: 0.8)),
//             overflow: TextOverflow.ellipsis),
//       ],
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // Quick Actions
// // ---------------------------------------------------------------------------
// class QuickActionsSliver extends StatelessWidget {
//   const QuickActionsSliver({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final actions = [
//       QuickAction(
//         icon: Icons.category_rounded,
//         title: 'Categories',
//         subtitle: 'Shop by categories',
//         bgColor: AppColors.warningBg,
//         iconColor: AppColors.warningDark,
//         route: AppRoutes.category,
//         imageUrl:
//             'https://images.unsplash.com/photo-1441986300917-64674bd600d8',
//       ),
//       QuickAction(
//         icon: Icons.shopping_bag_rounded,
//         title: 'New Arrivals',
//         subtitle: 'Latest products',
//         bgColor: AppColors.infoLight,
//         iconColor: AppColors.infoBright,
//         route: AppRoutes.brandScreen,
//         imageUrl: 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d',
//       ),
//       QuickAction(
//         icon: Icons.local_offer_rounded,
//         title: 'Offers',
//         subtitle: 'Save more today',
//         bgColor: AppColors.successLight,
//         iconColor: AppColors.successDark,
//         route: AppRoutes.offers,
//         imageUrl:
//             'https://images.unsplash.com/photo-1607083206968-13611e3d76db',
//       ),
//     ];
//     return SliverToBoxAdapter(
//       child: CarouselSlider.builder(
//         itemCount: actions.length,
//         itemBuilder: (context, index, realIndex) {
//           return Padding(
//             padding: EdgeInsets.symmetric(horizontal: 6.w),
//             child: QuickActionCard(
//               item: actions[index],
//             ),
//           );
//         },
//         options: CarouselOptions(
//           height: 150.h,
//           viewportFraction: 0.48, // shows ~2 items
//           enlargeCenterPage: false,
//           enableInfiniteScroll: true,
//           autoPlay: true,
//           autoPlayInterval: const Duration(seconds: 3),
//         ),
//       ),
//     );
//   }
// }

// class QuickActionCard extends StatelessWidget {
//   final QuickAction item;
//   const QuickActionCard({super.key, required this.item});

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return InkWell(
//       borderRadius: BorderRadius.circular(20.r),
//       onTap: () => context.push(item.route),
//       child: Ink(
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(20.r),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withValues(alpha: 0.06),
//               blurRadius: 12,
//               offset: const Offset(0, 6),
//             ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(20.r),
//               child: Image.network(item.imageUrl,
//                   width: double.infinity,
//                   height: double.infinity,
//                   fit: BoxFit.cover,
//                   errorBuilder: (_, __, ___) => const SizedBox.shrink()),
//             ),
//             Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(20.r),
//                 gradient: LinearGradient(
//                   begin: Alignment.bottomCenter,
//                   end: Alignment.topCenter,
//                   colors: [
//                     Colors.black.withValues(alpha: 0.55),
//                     Colors.transparent,
//                   ],
//                 ),
//               ),
//             ),
//             Padding(
//               padding: EdgeInsets.all(14.w),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(6.w),
//                     decoration: BoxDecoration(
//                       color: AppColors.onBrand.withValues(alpha: 0.9),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(item.icon, size: 18.sp, color: item.iconColor),
//                   ),
//                   const Spacer(),
//                   Text(item.title,
//                       style: theme.textTheme.titleMedium?.copyWith(
//                           color: AppColors.onBrand,
//                           fontWeight: FontWeight.w700)),
//                   SizedBox(height: 2.h),
//                   Text(item.subtitle,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: theme.textTheme.labelSmall?.copyWith(
//                           color: AppColors.onBrand.withValues(alpha: 0.85))),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class QuickAction {
//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final Color bgColor;
//   final Color iconColor;
//   final String route;
//   final String imageUrl;

//   const QuickAction({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     required this.bgColor,
//     required this.iconColor,
//     required this.route,
//     required this.imageUrl,
//   });
// }

// // ---------------------------------------------------------------------------
// // Section Header
// // ---------------------------------------------------------------------------

// class SectionHeader extends StatelessWidget {
//   final String title;
//   final IconData icon;
//   final Color iconColor;
//   final VoidCallback? onSeeAll;

//   const SectionHeader({
//     super.key,
//     required this.title,
//     required this.icon,
//     required this.iconColor,
//     this.onSeeAll,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return SliverPadding(
//       padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
//       sliver: SliverToBoxAdapter(
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: iconColor.withValues(alpha: 0.12),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, color: iconColor, size: 18),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(title,
//                   style: theme.textTheme.titleLarge?.copyWith(
//                       fontWeight: FontWeight.w700, letterSpacing: -0.2)),
//             ),
//             if (onSeeAll != null)
//               InkWell(
//                 borderRadius: BorderRadius.circular(20),
//                 onTap: onSeeAll,
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   child: Text('See all',
//                       style: theme.textTheme.labelMedium?.copyWith(
//                           color: theme.colorScheme.primary,
//                           fontWeight: FontWeight.w600)),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class WarehouseSliver extends ConsumerWidget {
//   const WarehouseSliver({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final warehousesAsync = ref.watch(warehousesInRangeProvider);
//     final selectedId = ref.watch(selectedWarehousesProvider).firstOrNull;

//     return SliverPadding(
//       padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//       sliver: SliverToBoxAdapter(
//         child: warehousesAsync.when(
//           loading: () => SizedBox(
//             height: 130.h,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               padding: EdgeInsets.only(right: 16.w),
//               itemCount: 3,
//               separatorBuilder: (_, __) => SizedBox(width: 10.w),
//               itemBuilder: (_, __) => AppShimmer(
//                 width: 170.w,
//                 height: 130.h,
//                 radius: 16,
//               ),
//             ),
//           ),
//           error: (_, __) => const SizedBox.shrink(),
//           data: (warehouseDistances) {
//             if (warehouseDistances.isEmpty) return const SizedBox.shrink();
//             return Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(16.r),
//                 color: Colors.white,
//               ),
//               margin: EdgeInsets.only(top: 8.h),
//               height: 170.h,
//               child: Column(
//                 children: [
//                   warehouseDistances.length == 1
//                       ? SizedBox.shrink()
//                       : Padding(
//                           padding: const EdgeInsets.all(8.0),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   'Reachable Warehouses',
//                                   style: TextStyle(
//                                     fontSize: 16.sp,
//                                     fontWeight: FontWeight.w700,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                   Expanded(
//                     child: ListView.separated(
//                       scrollDirection: Axis.horizontal,
//                       padding: EdgeInsets.only(right: 16.w),
//                       itemCount: warehouseDistances.length,
//                       separatorBuilder: (_, __) => SizedBox(width: 10.w),
//                       itemBuilder: (context, i) {
//                         final wd = warehouseDistances[i];
//                         final w = wd.warehouse;
//                         final isSelected = w.id == selectedId;
//                         final hasImage = w.imageUrl?.isNotEmpty ?? false;

//                         return GestureDetector(
//                           onTap: () {
//                             if (w.id != null) {
//                               ref
//                                   .read(selectedWarehousesProvider.notifier)
//                                   .state = [w.id!];
//                               ref
//                                   .read(cartProvider.notifier)
//                                   .setActiveWarehouse(w.id);
//                             }
//                           },
//                           child: AnimatedContainer(
//                             duration: const Duration(milliseconds: 200),
//                             width: 170.w,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(16.r),
//                               border: Border.all(
//                                 color: isSelected
//                                     ? AppColors.brandSeed
//                                     : Colors.transparent,
//                                 width: 2.5,
//                               ),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: isSelected
//                                       ? AppColors.brandSeed
//                                           .withValues(alpha: 0.25)
//                                       : Colors.black.withValues(alpha: 0.08),
//                                   blurRadius: 10,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(14.r),
//                               child: Stack(
//                                 fit: StackFit.expand,
//                                 children: [
//                                   // ── Background image / colour ──────────────
//                                   hasImage
//                                       ? ImageBuilder(
//                                           url: w.imageUrl!,
//                                           fit: BoxFit.cover,
//                                         )
//                                       : Container(
//                                           decoration: BoxDecoration(
//                                             gradient: LinearGradient(
//                                               begin: Alignment.topLeft,
//                                               end: Alignment.bottomRight,
//                                               colors: [
//                                                 AppColors.brandSeed,
//                                                 AppColors.brand100,
//                                               ],
//                                             ),
//                                           ),
//                                           child: Icon(
//                                             Icons.storefront_rounded,
//                                             size: 48.sp,
//                                             color: Colors.white
//                                                 .withValues(alpha: 0.15),
//                                           ),
//                                         ),

//                                   // ── Dark gradient overlay ──────────────────
//                                   DecoratedBox(
//                                     decoration: BoxDecoration(
//                                       gradient: LinearGradient(
//                                         begin: Alignment.topCenter,
//                                         end: Alignment.bottomCenter,
//                                         colors: [
//                                           Colors.transparent,
//                                           Colors.black.withValues(alpha: 0.65),
//                                         ],
//                                         stops: const [0.35, 1.0],
//                                       ),
//                                     ),
//                                   ),

//                                   // ── Top-right: status badge ────────────────
//                                   Positioned(
//                                     top: 8.h,
//                                     right: 8.w,
//                                     child: Container(
//                                       padding: EdgeInsets.symmetric(
//                                           horizontal: 7.w, vertical: 3.h),
//                                       decoration: BoxDecoration(
//                                         color: w.isActive
//                                             ? AppColors.success
//                                             : AppColors.error,
//                                         borderRadius:
//                                             BorderRadius.circular(20.r),
//                                       ),
//                                       child: Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           Container(
//                                             width: 5,
//                                             height: 5,
//                                             decoration: const BoxDecoration(
//                                               color: Colors.white,
//                                               shape: BoxShape.circle,
//                                             ),
//                                           ),
//                                           SizedBox(width: 4.w),
//                                           Text(
//                                             w.isActive ? 'Open' : 'Closed',
//                                             style: TextStyle(
//                                               fontSize: 9.sp,
//                                               fontWeight: FontWeight.w700,
//                                               color: Colors.white,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),

//                                   // ── Bottom: name + radius ──────────────────
//                                   Positioned(
//                                     left: 10.w,
//                                     right: 10.w,
//                                     bottom: 10.h,
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Text(
//                                           w.name,
//                                           maxLines: 2,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: TextStyle(
//                                             fontSize: 13.sp,
//                                             fontWeight: FontWeight.w700,
//                                             color: Colors.white,
//                                             shadows: const [
//                                               Shadow(
//                                                 blurRadius: 4,
//                                                 color: Colors.black54,
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         SizedBox(height: 2.h),
//                                         Row(
//                                           children: [
//                                             Icon(Icons.my_location_rounded,
//                                                 size: 10.sp,
//                                                 color: Colors.white70),
//                                             SizedBox(width: 3.w),
//                                             Text(
//                                               '${w.quickdeliveryRadiusKm.toStringAsFixed(1)} km radius',
//                                               style: TextStyle(
//                                                 fontSize: 9.5.sp,
//                                                 color: Colors.white70,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),

//                                   // ── Selected checkmark ─────────────────────
//                                   if (isSelected)
//                                     Positioned(
//                                       top: 8.h,
//                                       left: 8.w,
//                                       child: Container(
//                                         padding: EdgeInsets.all(3.w),
//                                         decoration: BoxDecoration(
//                                           color: AppColors.brandSeed,
//                                           shape: BoxShape.circle,
//                                         ),
//                                         child: Icon(Icons.check_rounded,
//                                             size: 12.sp, color: Colors.white),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// class OffersSliver extends ConsumerWidget {
//   const OffersSliver({super.key});

//   static const _cardWidth = 220.0;

//   Color _bgColor(CouponType type) {
//     switch (type) {
//       case CouponType.percentage:
//         return AppColors.accentPurple;
//       case CouponType.flat:
//         return AppColors.discount;
//       case CouponType.bogo:
//         return AppColors.infoBright;
//       case CouponType.subscription:
//         return AppColors.warningDark;
//     }
//   }

//   String _discountLabel(CouponModel c) {
//     switch (c.type) {
//       case CouponType.percentage:
//         return '${c.value?.toStringAsFixed(0)}% OFF';
//       case CouponType.flat:
//         return '₹${c.value?.toStringAsFixed(0)} OFF';
//       case CouponType.bogo:
//         return 'Buy ${c.buyQty} Get ${c.getQty} Free';
//       case CouponType.subscription:
//         return '${c.value?.toStringAsFixed(0)}% for Subs';
//     }
//   }

//   String _typeLabel(CouponType type) {
//     switch (type) {
//       case CouponType.percentage:
//         return '% OFF';
//       case CouponType.flat:
//         return 'FLAT';
//       case CouponType.bogo:
//         return 'BOGO';
//       case CouponType.subscription:
//         return 'SUB';
//     }
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final couponsAsync = ref.watch(couponsStreamProvider);

//     return SliverPadding(
//       padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//       sliver: SliverToBoxAdapter(
//         child: couponsAsync.when(
//           loading: () => SizedBox(
//             height: 110.h,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               padding: EdgeInsets.only(right: 16.w),
//               itemCount: 3,
//               separatorBuilder: (_, __) => SizedBox(width: 10.w),
//               itemBuilder: (_, __) => AppShimmer(
//                 width: _cardWidth,
//                 height: 110.h,
//                 radius: 14,
//               ),
//             ),
//           ),
//           error: (_, __) => const SizedBox.shrink(),
//           data: (coupons) {
//             final active = coupons
//                 .where((c) => c.isActive && !c.isExpired && c.isStarted)
//                 .toList();
//             if (active.isEmpty) return const SizedBox.shrink();

//             return SizedBox(
//               height: 110.h,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 padding: EdgeInsets.only(right: 16.w),
//                 itemCount: active.length,
//                 separatorBuilder: (_, __) => SizedBox(width: 10.w),
//                 itemBuilder: (context, i) {
//                   final coupon = active[i];
//                   final bg = _bgColor(coupon.type);

//                   return SizedBox(
//                     width: _cardWidth,
//                     child: GestureDetector(
//                       onTap: () {
//                         Clipboard.setData(ClipboardData(text: coupon.code));
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(
//                             content: Text('Code "${coupon.code}" copied!'),
//                             duration: const Duration(seconds: 2),
//                             behavior: SnackBarBehavior.floating,
//                           ),
//                         );
//                       },
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(14.r),
//                         child: Stack(
//                           fit: StackFit.expand,
//                           children: [
//                             // ── Background gradient ───────────────────
//                             DecoratedBox(
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   begin: Alignment.topLeft,
//                                   end: Alignment.bottomRight,
//                                   colors: [
//                                     bg,
//                                     bg.withValues(alpha: 0.75),
//                                   ],
//                                 ),
//                               ),
//                             ),

//                             // ── Decorative circle ─────────────────────
//                             Positioned(
//                               right: -20,
//                               top: -20,
//                               child: Container(
//                                 width: 90,
//                                 height: 90,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color:
//                                       AppColors.onBrand.withValues(alpha: 0.08),
//                                 ),
//                               ),
//                             ),
//                             Positioned(
//                               right: 30,
//                               bottom: -30,
//                               child: Container(
//                                 width: 70,
//                                 height: 70,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color:
//                                       AppColors.onBrand.withValues(alpha: 0.06),
//                                 ),
//                               ),
//                             ),

//                             // ── Left: coupon code + min order ─────────
//                             Positioned(
//                               left: 0,
//                               top: 0,
//                               bottom: 0,
//                               width: _cardWidth * 0.6,
//                               child: Padding(
//                                 padding: EdgeInsets.all(10.w),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Container(
//                                       padding: EdgeInsets.symmetric(
//                                           horizontal: 6.w, vertical: 2.h),
//                                       decoration: BoxDecoration(
//                                         color: AppColors.onBrand
//                                             .withValues(alpha: 0.2),
//                                         borderRadius:
//                                             BorderRadius.circular(4.r),
//                                       ),
//                                       child: Text(
//                                         _typeLabel(coupon.type),
//                                         style: TextStyle(
//                                           fontSize: 8.sp,
//                                           fontWeight: FontWeight.w800,
//                                           color: AppColors.onBrand,
//                                           letterSpacing: 1,
//                                         ),
//                                       ),
//                                     ),
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           coupon.code,
//                                           style: TextStyle(
//                                             fontSize: 15.sp,
//                                             fontWeight: FontWeight.w800,
//                                             color: AppColors.onBrand,
//                                             letterSpacing: 1.5,
//                                           ),
//                                         ),
//                                         SizedBox(height: 2.h),
//                                         Text(
//                                           coupon.minOrder > 0
//                                               ? 'Min order ₹${coupon.minOrder.toStringAsFixed(0)}'
//                                               : 'No min order',
//                                           style: TextStyle(
//                                             fontSize: 9.sp,
//                                             color: AppColors.onBrand
//                                                 .withValues(alpha: 0.85),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),

//                             // ── Dashed divider ────────────────────────
//                             Positioned(
//                               left: _cardWidth * 0.6,
//                               top: 8,
//                               bottom: 8,
//                               child: CustomPaint(
//                                 painter: _DashedLinePainter(),
//                                 size: const Size(1, double.infinity),
//                               ),
//                             ),

//                             // ── Right: discount value + expiry ────────
//                             Positioned(
//                               right: 0,
//                               top: 0,
//                               bottom: 0,
//                               width: _cardWidth * 0.4,
//                               child: Padding(
//                                 padding: EdgeInsets.symmetric(
//                                     horizontal: 8.w, vertical: 8.h),
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Text(
//                                       _discountLabel(coupon),
//                                       textAlign: TextAlign.center,
//                                       maxLines: 2,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: TextStyle(
//                                         fontSize: 11.sp,
//                                         fontWeight: FontWeight.w800,
//                                         color: AppColors.onBrand,
//                                         height: 1.2,
//                                       ),
//                                     ),
//                                     SizedBox(height: 4.h),
//                                     Text(
//                                       'Expires\n${_formatDate(coupon.expiryDate)}',
//                                       textAlign: TextAlign.center,
//                                       style: TextStyle(
//                                         fontSize: 8.sp,
//                                         color: AppColors.onBrand
//                                             .withValues(alpha: 0.8),
//                                         height: 1.3,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   String _formatDate(DateTime dt) => '${dt.day} ${_month(dt.month)} ${dt.year}';

//   String _month(int m) => const [
//         '',
//         'Jan',
//         'Feb',
//         'Mar',
//         'Apr',
//         'May',
//         'Jun',
//         'Jul',
//         'Aug',
//         'Sep',
//         'Oct',
//         'Nov',
//         'Dec'
//       ][m];
// }

// // ---------------------------------------------------------------------------
// // Story Strip Sliver
// // ---------------------------------------------------------------------------

// class StoryStripSliver extends ConsumerWidget {
//   const StoryStripSliver({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final storiesAsync = ref.watch(allStoriesProvider);

//     return storiesAsync.when(
//       loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
//       error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
//       data: (stories) {
//         // Group stories by categoryId — one bubble per category, preserving
//         // the order of first appearance and using the first story's image.
//         final Map<String, StoryItemModel> byCategory = {};
//         for (final s in stories) {
//           byCategory.putIfAbsent(s.categoryId, () => s);
//         }
//         final groups = byCategory.values.toList();
//         if (groups.isEmpty) {
//           return const SliverToBoxAdapter(child: SizedBox.shrink());
//         }

//         return SliverPadding(
//           padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
//           sliver: SliverToBoxAdapter(
//             child: SizedBox(
//               height: 95,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 physics: const BouncingScrollPhysics(),
//                 itemCount: groups.length,
//                 separatorBuilder: (_, __) => SizedBox(width: 14.w),
//                 itemBuilder: (context, i) {
//                   final story = groups[i];
//                   return _StoryBubble(story: story);
//                 },
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _StoryBubble extends StatelessWidget {
//   final StoryItemModel story;
//   const _StoryBubble({required this.story});

//   static const _ringPad = 2.5;
//   static const _gapPad = 2.0;
//   static const _radius = 31.0;

//   @override
//   Widget build(BuildContext context) {
//     final imageUrl = story.hasMedia ? story.primaryMediaUrl : null;

//     return GestureDetector(
//       onTap: () => context.pushNamed(
//         RouteNames.itemStory,
//         pathParameters: {'docId': story.categoryId},
//       ),
//       child: SizedBox(
//         width: 78.w,
//         height: 20.w,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Gradient ring → white gap → image
//             Container(
//               padding: const EdgeInsets.all(_ringPad),
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: LinearGradient(
//                   colors: [AppColors.brandSeed, AppColors.brand100],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//               child: Container(
//                 padding: const EdgeInsets.all(_gapPad),
//                 decoration: const BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.white,
//                 ),
//                 child: CircleAvatar(
//                   radius: _radius,
//                   backgroundColor: AppColors.border,
//                   backgroundImage:
//                       imageUrl != null ? NetworkImage(imageUrl) : null,
//                   onBackgroundImageError: imageUrl != null ? (_, __) {} : null,
//                   child: imageUrl == null
//                       ? Icon(Icons.shopping_bag_outlined,
//                           size: 22.sp, color: AppColors.brandSeed)
//                       : null,
//                 ),
//               ),
//             ),
//             SizedBox(height: 5.h),
//             Text(
//               story.title,
//               style: TextStyle(
//                 fontSize: 10.sp,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textPrimary,
//               ),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // New Arrivals Sliver
// // ---------------------------------------------------------------------------

// class NewProductsSliver extends ConsumerStatefulWidget {
//   final List<String>? warehouseIds;
//   const NewProductsSliver({super.key, this.warehouseIds});

//   @override
//   ConsumerState<NewProductsSliver> createState() => _NewProductsSliverState();
// }

// class _NewProductsSliverState extends ConsumerState<NewProductsSliver> {
//   static const _cardWidth = 140.0;

//   static const _cardHeight = 200.0;
//   static const _maxItems = 10;

//   ProductsParams get _params =>
//       ProductsParams(warehouseIds: widget.warehouseIds);

//   @override
//   void initState() {
//     super.initState();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       RemoteConfigService().checkForUpdate(context);
//     });
//     Future.microtask(
//       () =>
//           ref.read(paginatedProductsProvider(_params).notifier).loadProducts(),
//     );
//   }

//   @override
//   void didUpdateWidget(covariant NewProductsSliver old) {
//     super.didUpdateWidget(old);
//     if (old.warehouseIds != widget.warehouseIds) {
//       Future.microtask(
//         () => ref
//             .read(paginatedProductsProvider(_params).notifier)
//             .loadProducts(),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(paginatedProductsProvider(_params));
//     final theme = Theme.of(context);

//     if (state.isLoading && state.products.isEmpty) {
//       return SliverPadding(
//         padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//         sliver: SliverToBoxAdapter(
//           child: SizedBox(
//             height: _cardHeight,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               padding: EdgeInsets.only(right: 16.w),
//               itemCount: 4,
//               separatorBuilder: (_, __) => SizedBox(width: 12.w),
//               itemBuilder: (_, __) => AppShimmer.productSkeleton(
//                 width: _cardWidth,
//                 height: _cardHeight,
//               ),
//             ),
//           ),
//         ),
//       );
//     }

//     final sorted = [...state.products]..sort((a, b) {
//         if (a.createdAt == null && b.createdAt == null) return 0;
//         if (a.createdAt == null) return 1;
//         if (b.createdAt == null) return -1;
//         return b.createdAt!.compareTo(a.createdAt!);
//       });
//     final items = sorted.take(_maxItems).toList();

//     if (items.isEmpty)
//       return const SliverToBoxAdapter(child: SizedBox.shrink());

//     return SliverPadding(
//       padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//       sliver: SliverToBoxAdapter(
//         child: SizedBox(
//           height: _cardHeight,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: EdgeInsets.only(right: 16.w),
//             itemCount: items.length,
//             separatorBuilder: (_, __) => SizedBox(width: 12.w),
//             itemBuilder: (context, i) {
//               final product = items[i];
//               final variant = product.activePackVariants.isNotEmpty
//                   ? product.activePackVariants.first
//                   : null;
//               final price = variant?.price;
//               final mrp = variant?.mrp;
//               final imageUrl =
//                   product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

//               return GestureDetector(
//                 onTap: () => context.goToProductDetails(product),
//                 child: SizedBox(
//                   width: _cardWidth,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: theme.colorScheme.surface,
//                       borderRadius: BorderRadius.circular(16.r),
//                       border: Border.all(
//                         color: theme.colorScheme.outlineVariant
//                             .withValues(alpha: 0.5),
//                       ),
//                     ),
//                     clipBehavior: Clip.antiAlias,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Stack(
//                           children: [
//                             SizedBox(
//                               height: 110.h,
//                               width: double.infinity,
//                               child: imageUrl != null
//                                   ? Image.network(imageUrl,
//                                       fit: BoxFit.cover,
//                                       errorBuilder: (_, __, ___) => Icon(
//                                             Icons.image_not_supported_outlined,
//                                             color: AppColors.border,
//                                             size: 32.sp,
//                                           ))
//                                   : Icon(Icons.shopping_bag_outlined,
//                                       color: AppColors.border, size: 32.sp),
//                             ),
//                             Positioned(
//                               top: 6,
//                               left: 6,
//                               child: Container(
//                                 padding: EdgeInsets.symmetric(
//                                     horizontal: 6.w, vertical: 2.h),
//                                 decoration: BoxDecoration(
//                                   color: AppColors.brandSeed,
//                                   borderRadius: BorderRadius.circular(6.r),
//                                 ),
//                                 child: Text('NEW',
//                                     style: TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 9.sp,
//                                         fontWeight: FontWeight.w700,
//                                         letterSpacing: 0.5)),
//                               ),
//                             ),
//                           ],
//                         ),
//                         Expanded(
//                           child: Padding(
//                             padding: EdgeInsets.all(8.w),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   product.name,
//                                   style: TextStyle(
//                                     fontSize: 11.sp,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 if (product.tags.isNotEmpty) ...[
//                                   SizedBox(height: 4.h),
//                                   Text(
//                                     product.tags.join(', '),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: TextStyle(
//                                       fontSize: 8.sp,
//                                       color: AppColors.brandSeed,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ],
//                                 const Spacer(),
//                                 if (price != null)
//                                   Row(
//                                     children: [
//                                       Text(
//                                         '₹${price.toStringAsFixed(0)}',
//                                         style: TextStyle(
//                                           fontSize: 12.sp,
//                                           fontWeight: FontWeight.w700,
//                                           color: AppColors.price,
//                                         ),
//                                       ),
//                                       if (mrp != null && mrp > price) ...[
//                                         SizedBox(width: 4.w),
//                                         Text(
//                                           '₹${mrp.toStringAsFixed(0)}',
//                                           style: TextStyle(
//                                             fontSize: 10.sp,
//                                             color: AppColors.priceStrikethrough,
//                                             decoration:
//                                                 TextDecoration.lineThrough,
//                                           ),
//                                         ),
//                                       ],
//                                     ],
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // Discount / Best Deals Sliver
// // ---------------------------------------------------------------------------

// class DiscountSliver extends ConsumerStatefulWidget {
//   final List<String>? warehouseIds;
//   const DiscountSliver({super.key, this.warehouseIds});

//   @override
//   ConsumerState<DiscountSliver> createState() => _DiscountSliverState();
// }

// class _DiscountSliverState extends ConsumerState<DiscountSliver> {
//   static const _cardWidth = 160.0;
//   static const _cardHeight = 210.0;
//   static const _maxItems = 12;

//   ProductsParams get _params =>
//       ProductsParams(warehouseIds: widget.warehouseIds);

//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(
//       () =>
//           ref.read(paginatedProductsProvider(_params).notifier).loadProducts(),
//     );
//   }

//   @override
//   void didUpdateWidget(covariant DiscountSliver old) {
//     super.didUpdateWidget(old);
//     if (old.warehouseIds != widget.warehouseIds) {
//       Future.microtask(
//         () => ref
//             .read(paginatedProductsProvider(_params).notifier)
//             .loadProducts(),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(paginatedProductsProvider(_params));
//     final theme = Theme.of(context);

//     if (state.isLoading && state.products.isEmpty) {
//       return SliverPadding(
//         padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//         sliver: SliverToBoxAdapter(
//           child: SizedBox(
//             height: _cardHeight,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               padding: EdgeInsets.only(right: 16.w),
//               itemCount: 4,
//               separatorBuilder: (_, __) => SizedBox(width: 12.w),
//               itemBuilder: (_, __) => AppShimmer.productSkeleton(
//                 width: _cardWidth,
//                 height: _cardHeight,
//               ),
//             ),
//           ),
//         ),
//       );
//     }

//     // Only products with a real discount, sorted best-deal first
//     final discounted = state.products
//         .where((p) => p.discountPercent != null && p.discountPercent! >= 1)
//         .toList()
//       ..sort(
//           (a, b) => (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0));
//     final items = discounted.take(_maxItems).toList();

//     if (items.isEmpty) {
//       return SliverToBoxAdapter(child: SizedBox.shrink());
//     }

//     return SliverPadding(
//       padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//       sliver: SliverToBoxAdapter(
//         child: SizedBox(
//           height: _cardHeight,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: EdgeInsets.only(right: 16.w),
//             itemCount: items.length,
//             separatorBuilder: (_, __) => SizedBox(width: 12.w),
//             itemBuilder: (context, i) {
//               final product = items[i];
//               final discount = product.discountPercent!.round();
//               final imageUrl =
//                   product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

//               return GestureDetector(
//                 onTap: () => context.goToProductDetails(product),
//                 child: SizedBox(
//                   width: _cardWidth,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: theme.colorScheme.surface,
//                       borderRadius: BorderRadius.circular(16.r),
//                       border: Border.all(
//                         color: AppColors.discount.withValues(alpha: 0.25),
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppColors.discount.withValues(alpha: 0.08),
//                           blurRadius: 8,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     clipBehavior: Clip.antiAlias,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ── Image with discount ribbon ──────────────
//                         SizedBox(
//                           height: 115.h,
//                           width: double.infinity,
//                           child: Stack(
//                             fit: StackFit.expand,
//                             children: [
//                               imageUrl != null
//                                   ? Image.network(
//                                       imageUrl,
//                                       fit: BoxFit.cover,
//                                       errorBuilder: (_, __, ___) => Container(
//                                         color: AppColors.border
//                                             .withValues(alpha: 0.3),
//                                         child: Icon(
//                                             Icons.image_not_supported_outlined,
//                                             color: AppColors.border,
//                                             size: 32.sp),
//                                       ),
//                                     )
//                                   : Container(
//                                       color: AppColors.border
//                                           .withValues(alpha: 0.3),
//                                       child: Icon(Icons.shopping_bag_outlined,
//                                           color: AppColors.border, size: 32.sp),
//                                     ),
//                               // Gradient overlay at bottom of image
//                               Positioned(
//                                 bottom: 0,
//                                 left: 0,
//                                 right: 0,
//                                 child: Container(
//                                   height: 36.h,
//                                   decoration: BoxDecoration(
//                                     gradient: LinearGradient(
//                                       begin: Alignment.topCenter,
//                                       end: Alignment.bottomCenter,
//                                       colors: [
//                                         Colors.transparent,
//                                         Colors.black.withValues(alpha: 0.45),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               // Discount badge top-right
//                               Positioned(
//                                 top: 8,
//                                 right: 8,
//                                 child: Container(
//                                   padding: EdgeInsets.symmetric(
//                                       horizontal: 7.w, vertical: 3.h),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.discount,
//                                     borderRadius: BorderRadius.circular(8.r),
//                                   ),
//                                   child: Text(
//                                     '$discount% OFF',
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 10.sp,
//                                       fontWeight: FontWeight.w800,
//                                       letterSpacing: 0.3,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         // ── Info ───────────────────────────────────
//                         Expanded(
//                           child: Padding(
//                             padding: EdgeInsets.fromLTRB(9.w, 7.h, 9.w, 7.h),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   product.name,
//                                   style: TextStyle(
//                                     fontSize: 11.sp,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 if (product.tags.isNotEmpty) ...[
//                                   SizedBox(height: 4.h),
//                                   Text(
//                                     product.tags.join(', '),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: TextStyle(
//                                       fontSize: 8.sp,
//                                       color: AppColors.brandSeed,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ],
//                                 const Spacer(),
//                                 Row(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   children: [
//                                     Text(
//                                       '₹${product.price.toStringAsFixed(0)}',
//                                       style: TextStyle(
//                                         fontSize: 13.sp,
//                                         fontWeight: FontWeight.w800,
//                                         color: AppColors.price,
//                                       ),
//                                     ),
//                                     if (product.mrp != null) ...[
//                                       SizedBox(width: 5.w),
//                                       Text(
//                                         '₹${product.mrp!.toStringAsFixed(0)}',
//                                         style: TextStyle(
//                                           fontSize: 10.sp,
//                                           color: AppColors.priceStrikethrough,
//                                           decoration:
//                                               TextDecoration.lineThrough,
//                                         ),
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // Featured Brands Sliver
// // ---------------------------------------------------------------------------

// class FeaturedBrandsSliver extends ConsumerWidget {
//   const FeaturedBrandsSliver({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final brandsAsync = ref.watch(brandsProvider);

//     return brandsAsync.when(
//       loading: () => SliverPadding(
//         padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//         sliver: SliverToBoxAdapter(
//           child: SizedBox(
//             height: 150.h,
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               padding: EdgeInsets.only(right: 16.w),
//               itemCount: 5,
//               separatorBuilder: (_, __) => SizedBox(width: 10.w),
//               itemBuilder: (_, __) => _BrandLogoShimmer(),
//             ),
//           ),
//         ),
//       ),
//       error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
//       data: (brands) {
//         final active = brands.where((b) => b.isActive).toList();
//         if (active.isEmpty) {
//           return const SliverToBoxAdapter(child: SizedBox.shrink());
//         }

//         return SliverPadding(
//           padding: EdgeInsets.fromLTRB(16.w, 0, 0, 8.h),
//           sliver: SliverToBoxAdapter(
//             child: SizedBox(
//               height: 150.h,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 physics: const BouncingScrollPhysics(),
//                 itemCount: active.length,
//                 separatorBuilder: (_, __) => SizedBox(width: 10.w),
//                 itemBuilder: (context, i) => _BrandLogoChip(brand: active[i]),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _BrandLogoChip extends StatelessWidget {
//   final BrandModel brand;
//   const _BrandLogoChip({required this.brand});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => context.push(
//         AppRoutes.categoryItemsPath('all'),
//         extra: {
//           'brandId': brand.id,
//           'brandName': brand.name,
//           'categoryName': brand.name,
//         },
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(14.r),
//             child: SizedBox(
//               width: 100.w,
//               height: 100.w,
//               child: brand.logoUrl != null
//                   ? ImageBuilder(
//                       url: brand.logoUrl!,
//                       fit: BoxFit.cover,
//                       errorWidget: _BrandInitial(name: brand.name),
//                     )
//                   : _BrandInitial(name: brand.name),
//             ),
//           ),
//           SizedBox(height: 5.h),
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 4.w),
//             child: Text(
//               brand.name,
//               style: TextStyle(
//                 fontSize: 9.5.sp,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _BrandInitial extends StatelessWidget {
//   final String name;
//   const _BrandInitial({required this.name});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.brandSeed.withValues(alpha: 0.1),
//       child: Center(
//         child: Text(
//           name.isNotEmpty ? name[0].toUpperCase() : '?',
//           style: TextStyle(
//             fontSize: 20.sp,
//             fontWeight: FontWeight.w800,
//             color: AppColors.brandSeed,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _BrandLogoShimmer extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return AppShimmer(
//       width: 90.w,
//       height: 100.h,
//       radius: 14,
//     );
//   }
// }

// class _DashedLinePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = AppColors.onBrand.withValues(alpha: 0.4)
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//     const dashH = 5.0;
//     const gap = 4.0;
//     double y = 0;
//     while (y < size.height) {
//       canvas.drawLine(Offset(0, y), Offset(0, y + dashH), paint);
//       y += dashH + gap;
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter old) => false;
// }

// // ---------------------------------------------------------------------------
// // Flash Sale Sliver
// // ---------------------------------------------------------------------------

// class FlashSaleSliver extends ConsumerStatefulWidget {
//   final List<String>? warehouseIds;
//   const FlashSaleSliver({super.key, this.warehouseIds});

//   @override
//   ConsumerState<FlashSaleSliver> createState() => _FlashSaleSliverState();
// }

// class _FlashSaleSliverState extends ConsumerState<FlashSaleSliver> {
//   static const _cardHeight = 205.0;

//   Timer? _timer;

//   @override
//   void initState() {
//     super.initState();
//     // Tick every second to update the countdown
//     _timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       if (mounted) setState(() {});
//     });
//     // Pre-load products if not already loaded
//     Future.microtask(() {
//       ref
//           .read(paginatedProductsProvider(
//                   ProductsParams(warehouseIds: widget.warehouseIds))
//               .notifier)
//           .loadProducts();
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   String _twoDigit(int n) => n.toString().padLeft(2, '0');

//   @override
//   Widget build(BuildContext context) {
//     final sale = ref.watch(liveFlashSaleProvider);
//     if (sale == null) return const SliverToBoxAdapter(child: SizedBox.shrink());

//     final remaining = sale.timeRemaining;
//     if (remaining == Duration.zero) {
//       return const SliverToBoxAdapter(child: SizedBox.shrink());
//     }

//     final h = remaining.inHours;
//     final m = remaining.inMinutes.remainder(60);
//     final s = remaining.inSeconds.remainder(60);
//     final countdownText = h > 0
//         ? '${_twoDigit(h)}:${_twoDigit(m)}:${_twoDigit(s)}'
//         : '${_twoDigit(m)}:${_twoDigit(s)}';

//     final productState = ref.watch(
//       paginatedProductsProvider(
//           ProductsParams(warehouseIds: widget.warehouseIds)),
//     );
//     final saleProducts = productState.products
//         .where((p) => sale.productIds.contains(p.id))
//         .toList();

//     if (saleProducts.isEmpty && !productState.isLoading) {
//       return const SliverToBoxAdapter(child: SizedBox.shrink());
//     }

//     return SliverToBoxAdapter(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _FlashSaleHeader(
//             title: sale.title,
//             subtitle: sale.subtitle,
//             countdownText: countdownText,
//           ),
//           SizedBox(
//             height: _cardHeight,
//             child: productState.isLoading && saleProducts.isEmpty
//                 ? ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     padding: EdgeInsets.symmetric(horizontal: 16.w),
//                     itemCount: 4,
//                     separatorBuilder: (_, __) => SizedBox(width: 12.w),
//                     itemBuilder: (_, __) => AppShimmer.productSkeleton(
//                       width: 140.w,
//                       height: _cardHeight,
//                     ),
//                   )
//                 : ListView.separated(
//                     scrollDirection: Axis.horizontal,
//                     padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
//                     itemCount: saleProducts.length,
//                     separatorBuilder: (_, __) => SizedBox(width: 12.w),
//                     itemBuilder: (context, i) => _FlashSaleCard(
//                       product: saleProducts[i],
//                       saleDiscountPercent: sale.discountPercent,
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _FlashSaleHeader extends StatelessWidget {
//   final String title;
//   final String? subtitle;
//   final String countdownText;

//   const _FlashSaleHeader({
//     required this.title,
//     required this.subtitle,
//     required this.countdownText,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 12.h),
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [AppColors.errorDeep, AppColors.errorLight],
//           begin: Alignment.centerLeft,
//           end: Alignment.centerRight,
//         ),
//         borderRadius: BorderRadius.circular(16.r),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.errorLight.withValues(alpha: 0.35),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Lightning icon badge
//           Container(
//             padding: EdgeInsets.all(6.w),
//             decoration: BoxDecoration(
//               color: Colors.white.withValues(alpha: 0.2),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(Icons.bolt_rounded, color: Colors.white, size: 20.sp),
//           ),
//           SizedBox(width: 10.w),
//           // Title + subtitle
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   title.toUpperCase(),
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 15.sp,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 1.2,
//                   ),
//                 ),
//                 if (subtitle != null)
//                   Text(
//                     subtitle!,
//                     style: TextStyle(
//                       color: Colors.white.withValues(alpha: 0.85),
//                       fontSize: 10.sp,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           // Countdown chip
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'ENDS IN',
//                 style: TextStyle(
//                   color: Colors.white.withValues(alpha: 0.75),
//                   fontSize: 8.sp,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 1,
//                 ),
//               ),
//               SizedBox(height: 2.h),
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: 0.18),
//                   borderRadius: BorderRadius.circular(8.r),
//                   border: Border.all(
//                       color: Colors.white.withValues(alpha: 0.3), width: 1),
//                 ),
//                 child: Text(
//                   countdownText,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 16.sp,
//                     fontWeight: FontWeight.w800,
//                     fontFeatures: const [FontFeature.tabularFigures()],
//                     letterSpacing: 1.5,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _FlashSaleCard extends StatelessWidget {
//   final ProductModel product;
//   final double? saleDiscountPercent;

//   const _FlashSaleCard({
//     required this.product,
//     this.saleDiscountPercent,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final variant = product.activePackVariants.isNotEmpty
//         ? product.activePackVariants.first
//         : null;
//     final price = variant?.price;
//     final mrp = variant?.mrp;
//     final imageUrl =
//         product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

//     final displayDiscount =
//         saleDiscountPercent?.round() ?? product.discountPercent?.round();

//     return GestureDetector(
//       onTap: () => context.goToProductDetails(product),
//       child: SizedBox(
//         width: 150,
//         child: Container(
//           decoration: BoxDecoration(
//             color: theme.colorScheme.surface,
//             borderRadius: BorderRadius.circular(16.r),
//             border: Border.all(
//               color: AppColors.discount.withValues(alpha: 0.3),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.discount.withValues(alpha: 0.07),
//                 blurRadius: 8,
//                 offset: const Offset(0, 3),
//               ),
//             ],
//           ),
//           clipBehavior: Clip.antiAlias,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Image area
//               SizedBox(
//                 height: 110.h,
//                 width: double.infinity,
//                 child: Stack(
//                   fit: StackFit.expand,
//                   children: [
//                     imageUrl != null
//                         ? Image.network(
//                             imageUrl,
//                             fit: BoxFit.cover,
//                             errorBuilder: (_, __, ___) => Container(
//                               color: AppColors.border.withValues(alpha: 0.3),
//                               child: Icon(Icons.image_not_supported_outlined,
//                                   color: AppColors.border, size: 28.sp),
//                             ),
//                           )
//                         : Container(
//                             color: AppColors.border.withValues(alpha: 0.3),
//                             child: Icon(Icons.shopping_bag_outlined,
//                                 color: AppColors.border, size: 28.sp),
//                           ),
//                     // Flash badge top-left
//                     Positioned(
//                       top: 7,
//                       left: 7,
//                       child: Container(
//                         padding: EdgeInsets.symmetric(
//                             horizontal: 6.w, vertical: 3.h),
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                             colors: [AppColors.errorDeep, AppColors.errorLight],
//                           ),
//                           borderRadius: BorderRadius.circular(6.r),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(Icons.bolt_rounded,
//                                 color: Colors.white, size: 9.sp),
//                             SizedBox(width: 2.w),
//                             Text(
//                               displayDiscount != null
//                                   ? '$displayDiscount% OFF'
//                                   : 'FLASH',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 9.sp,
//                                 fontWeight: FontWeight.w800,
//                                 letterSpacing: 0.3,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               // Info
//               Expanded(
//                 child: Padding(
//                   padding: EdgeInsets.fromLTRB(9.w, 7.h, 9.w, 7.h),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         product.name,
//                         style: TextStyle(
//                           fontSize: 11.sp,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const Spacer(),
//                       if (price != null)
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             Text(
//                               '₹${price.toStringAsFixed(0)}',
//                               style: TextStyle(
//                                 fontSize: 13.sp,
//                                 fontWeight: FontWeight.w800,
//                                 color: AppColors.price,
//                               ),
//                             ),
//                             if (mrp != null && mrp > price) ...[
//                               SizedBox(width: 5.w),
//                               Text(
//                                 '₹${mrp.toStringAsFixed(0)}',
//                                 style: TextStyle(
//                                   fontSize: 10.sp,
//                                   color: AppColors.priceStrikethrough,
//                                   decoration: TextDecoration.lineThrough,
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ---------------------------------------------------------------------------
// // Buy Again Sliver
// // ---------------------------------------------------------------------------
