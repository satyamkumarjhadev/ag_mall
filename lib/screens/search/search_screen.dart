import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:ag_mall/core/constants/app_constants.dart';
import 'package:ag_mall/core/theme/app_theme.dart';
import 'package:ag_mall/features/searchLog/providers/popular_search_provider.dart';
import 'package:ag_mall/features/searchLog/providers/search_log_provider.dart';
import 'package:ag_mall/notifiers/cart_notifier.dart';
import 'package:ag_mall/notifiers/product_notifier.dart';
import 'package:ag_mall/services/warehouse_service.dart';
import 'package:ag_mall/utils/locationProviders.dart' as loc;
import 'package:ag_mall/widgets/app_loader.dart';
import 'package:ag_mall/widgets/components.dart';
import 'package:ag_mall/utils/app_toast.dart';
import 'package:ag_mall/models/cart_model.dart';
import 'package:ag_mall/models/delivery_model.dart';
import 'package:ag_mall/widgets/Product_Card_Widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;

  // Voice Search variables
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    final query = ref.read(productSearchQueryProvider);
    if (query.isNotEmpty) {
      _searchController.text = query;
    } else {
      _searchFocusNode.requestFocus();
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final trimmed = query.trim();
      ref.read(productSearchQueryProvider.notifier).state = trimmed;
    });
    setState(() {});
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(productSearchQueryProvider.notifier).state = '';
    _searchFocusNode.requestFocus();
    setState(() {});
  }

  void _listen() async {
    if (!_isListening) {
      // Dismiss keyboard when voice search starts
      _searchFocusNode.unfocus();

      bool available = await _speech.initialize(
        onStatus: (val) {
          debugPrint('Speech status: $val');
          if (val == 'done' || val == 'notListening') {
            setState(() => _isListening = false);
          }
        },
        onError: (val) {
          debugPrint('Speech error: $val');
          setState(() => _isListening = false);
          // AppToast.error(context, "Voice search failed. Please try again.");
        },
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          listenMode: stt.ListenMode.search,
          cancelOnError: true,
          partialResults: true,
          onResult: (val) {
            setState(() {
              _searchController.text = val.recognizedWords;
            });

            if (val.finalResult) {
              // Final result recognized, commit search immediately
              final query = val.recognizedWords.trim();
              if (query.isNotEmpty) {
                ref.read(productSearchQueryProvider.notifier).state = query;
                ref.read(incrementSearchCount)(query);
              }
              setState(() => _isListening = false);
              _speech.stop();
            } else {
              // Still listening, update preview with debounce
              _onSearchChanged(val.recognizedWords);
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ref.read(productSearchQueryProvider.notifier).state = '';
        }
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: AppColors.surface, // Modern soft background
            appBar: AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0.5,
              shadowColor: Colors.black12,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 20.sp, color: AppColors.textPrimary),
                onPressed: () {
                  ref.read(productSearchQueryProvider.notifier).state = '';
                  context.pop();
                },
              ),
              titleSpacing: 0,
              title: Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: Container(
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.5)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: 'Search for groceries, brands...',
                      hintStyle: TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.normal),
                      prefixIcon: Icon(Icons.search_rounded,
                          color: AppColors.brandSeed, size: 22.sp),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: Icon(Icons.cancel_rounded,
                                  color: AppColors.textHint, size: 20.sp),
                              onPressed: _clearSearch,
                            ),
                          IconButton(
                            icon: Icon(
                              _isListening
                                  ? Icons.mic_rounded
                                  : Icons.mic_none_rounded,
                              color: _isListening
                                  ? AppColors.brandSeed
                                  : AppColors.textHint,
                              size: 22.sp,
                            ),
                            onPressed: _listen,
                          ),
                        ],
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                      isDense: true,
                    ),
                  ),
                ),
              ),
            ),
            body: Container(
              color: Colors.white,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                slivers: [
                  SearchResultsSliver(
                    onClear: () {
                      _searchController.text =
                          ref.read(productSearchQueryProvider);
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_isListening) _buildListeningOverlay(),
        ],
      ),
    );
  }

  Widget _buildListeningOverlay() {
    return Material(
      color: Colors.transparent,
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulseMic(),
              SizedBox(height: 40.h),
              Text(
                "Listening...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                "Tell us what you're looking for",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_searchController.text.isNotEmpty) ...[
                SizedBox(height: 30.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    '"${_searchController.text}"',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              SizedBox(height: 60.h),
              IconButton(
                onPressed: () {
                  setState(() => _isListening = false);
                  _speech.stop();
                },
                icon: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close_rounded, color: Colors.black, size: 24.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchResultsSliver extends ConsumerWidget {
  final VoidCallback onClear;

  const SearchResultsSliver({super.key, required this.onClear});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final warehouseIds = ref.watch(resolvedWarehouseProvider);
    final results = ref.watch(searchedProductsProvider);
    final query = ref.watch(productSearchQueryProvider);

    ref.listen(searchedProductsProvider, (_, next) {
      next.whenData((products) {
        final q = ref.read(productSearchQueryProvider);
        if (products.isEmpty && q.isNotEmpty) {
          ref.read(submitSearchLogProvider)(
            keyword: q,
            hubId: warehouseIds.join(','),
            serviceArea: ref.read(loc.effectiveLocationProvider)?.fullAddress ??
                'Unknown Location',
          );
        }
      });
    });

    final popularSearches = ref.watch(fetchTrendingSearchesProvider);

    if (query.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_fire_department_rounded,
                      color: Colors.orange, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text("Trending Searches",
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary)),
                ],
              ),
              SizedBox(height: 16.h),
              popularSearches.when(
                loading: () => const AppLoader(size: 24),
                error: (e, __) {
                  debugPrint('Error loading popular searches: $e');
                  return const Text('Failed to load trending searches');
                },
                data: (searches) => Wrap(
                  spacing: 12.w,
                  runSpacing: 12.h,
                  children: searches
                      .map((s) => InkWell(
                            onTap: () {
                              ref
                                  .read(productSearchQueryProvider.notifier)
                                  .state = s.keyword;
                              ref.read(incrementSearchCount)(s.keyword);
                              onClear();
                            },
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                    color: AppColors.border
                                        .withValues(alpha: 0.6)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.search_rounded,
                                      size: 14.sp, color: AppColors.textHint),
                                  SizedBox(width: 6.w),
                                  Text(
                                    s.keyword,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(24.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary.withValues(alpha: 0.05),
                        ),
                        child: Icon(Icons.shopping_basket_outlined,
                            size: 64.sp,
                            color: scheme.primary.withValues(alpha: 0.8)),
                      ),
                      SizedBox(height: 24.h),
                      Text('What are you looking for?',
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5)),
                      SizedBox(height: 12.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32.w),
                        child: Text(
                          'Search for daily essentials, fresh groceries, and your favorite brands instantly.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5.h,
                              fontSize: 14.sp),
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
      loading: () =>
          const SliverFillRemaining(child: Center(child: AppLoader())),
      error: (_, __) => SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 54.sp, color: scheme.error),
              SizedBox(height: 12.h),
              Text('Something went wrong',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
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
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.error.withValues(alpha: 0.05),
                      ),
                      child: Icon(Icons.search_off_rounded,
                          size: 64.sp,
                          color: scheme.error.withValues(alpha: 0.8)),
                    ),
                    SizedBox(height: 24.h),
                    Text('No Products Found',
                        style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                    SizedBox(height: 12.h),
                    Text(
                      'We couldn’t find any matches for\n"$query"',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.5.h,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: ProductCardWidget(
                    product: products[index],
                    layout: ProductCardLayout.list,
                    onTap: () {
                      context.push('/product/${products[index].id}',
                          extra: products[index]);
                    },
                    onAddToCart: () {
                      final product = products[index];
                      final activeVariants = product.activePackVariants;
                      if (activeVariants.isEmpty) return;
                      final variant = activeVariants.first;
                      final deliveryType =
                          variant.availableDeliveryTypes.isNotEmpty
                              ? variant.availableDeliveryTypes.first
                              : DeliveryType.quick;
                      final warehouseId = variant.inventory?.warehouseId ??
                          ref.read(cartProvider).value?.warehouseId ??
                          ref.read(resolvedWarehouseProvider).firstOrNull ??
                          'default';
                      ref.read(cartProvider.notifier).addToCart(
                          CartItem.fromVariant(
                              variant: variant,
                              deliveryType: deliveryType,
                              warehouseId: warehouseId));

                      AppToast.success(
                        context,
                        '${product.name} added to cart',
                        buttonLabel: 'VIEW',
                        onButtonTap: () => context.push('/cart'),
                      );
                    },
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

class _PulseMic extends StatefulWidget {
  const _PulseMic();
  @override
  __PulseMicState createState() => __PulseMicState();
}

class __PulseMicState extends State<_PulseMic>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: EdgeInsets.all(28.w),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.brandSeed.withValues(alpha: 0.35 * _controller.value),
                blurRadius: 25 * _controller.value,
                spreadRadius: 15 * _controller.value,
              ),
            ],
          ),
          child: Icon(
            Icons.mic_rounded,
            size: 75.sp,
            color: AppColors.brandSeed,
          ),
        );
      },
    );
  }
}
