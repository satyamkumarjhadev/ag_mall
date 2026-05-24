import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sure_wholesaler/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:sure_wholesaler/core/routing/app_routes.dart';

import 'package:sure_wholesaler/firebase/variant_firestore_ds.dart';
import 'package:sure_wholesaler/models/cart_model.dart';
import 'package:sure_wholesaler/models/coupon_model.dart';
import 'package:sure_wholesaler/models/pack_variant_model.dart';
import 'package:sure_wholesaler/models/product_model.dart';
import 'package:sure_wholesaler/notifiers/cart_notifier.dart';
import 'package:sure_wholesaler/notifiers/coupon_notifier.dart';
import 'package:sure_wholesaler/notifiers/favorites_notifier.dart';
import 'package:sure_wholesaler/notifiers/product_notifier.dart';
import 'package:sure_wholesaler/notifiers/stock_alert_notifier.dart';
import 'package:sure_wholesaler/screens/favorite_products/favorite_products.dart';
import 'package:sure_wholesaler/screens/product/product_review_widget.dart';
import 'package:sure_wholesaler/widgets/Product_Card_Widget.dart';
import 'package:sure_wholesaler/widgets/components.dart';
import 'package:sure_wholesaler/widgets/product_image_slider.dart';
import 'package:sure_wholesaler/widgets/app_loader.dart';

final isExpandedProvider = StateProvider<bool>((ref) => false);

/// Fetches and attaches variants for a product by its ID.
/// Used by product details screen to ensure variants are always loaded.
final productWithVariantsProvider =
    FutureProvider.family<ProductModel, ProductModel>((ref, product) async {
  // Already has variants loaded (e.g. came from a screen that attached them)
  if (product.packVariants.isNotEmpty) return product;
  if (product.id == null) return product;
  final warehouseIds = ref.watch(resolvedWarehouseProvider);
  final variants = warehouseIds.isEmpty
      ? await VariantFirestoreDsImpl().getVariantsByProduct(product.id!).first
      : await VariantFirestoreDsImpl()
          .getVariantsByProductAndWarehouses(product.id!, warehouseIds)
          .first;
  return product.withVariants(variants);
});

class ProductSelectionState {
  final PackVariant? selectedVariant;
  final DeliveryType? selectedDeliveryType;

  const ProductSelectionState({
    this.selectedVariant,
    this.selectedDeliveryType,
  });

  ProductSelectionState copyWith({
    PackVariant? selectedVariant,
    DeliveryType? selectedDeliveryType,
  }) {
    return ProductSelectionState(
      selectedVariant: selectedVariant ?? this.selectedVariant,
      selectedDeliveryType: selectedDeliveryType ?? this.selectedDeliveryType,
    );
  }
}

class ProductSelectionNotifier extends StateNotifier<ProductSelectionState> {
  ProductSelectionNotifier() : super(const ProductSelectionState());

  /// Select variant
  void selectVariant(PackVariant variant) {
    // 🔥 auto reset delivery
    DeliveryType? autoDelivery;

    if (variant.availableDeliveryTypes.length == 1) {
      autoDelivery = variant.availableDeliveryTypes.first;
    }

    state = ProductSelectionState(
      selectedVariant: variant,
      selectedDeliveryType: autoDelivery,
    );
  }

  /// Select delivery
  void selectDelivery(DeliveryType type) {
    state = state.copyWith(selectedDeliveryType: type);
  }
}

class ProductDetails extends ConsumerStatefulWidget {
  final ProductModel product;
  const ProductDetails({super.key, required this.product});

  @override
  ConsumerState<ProductDetails> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetails> {
  PackVariant? _selectedVariant;
  DeliveryType? _selectedDeliveryType;
  // Tracks the product ID we last initialized variants for
  String? _initializedForId;

  void _initVariants(ProductModel product) {
    final id = product.id;
    if (id == _initializedForId) return;
    _initializedForId = id;
    final activeVariants = product.activePackVariants;
    if (activeVariants.isNotEmpty) {
      _selectedVariant = activeVariants.first;
      _autoSelectDelivery(_selectedVariant!);
    }
  }

  void _autoSelectDelivery(PackVariant variant) {
    final types = variant.availableDeliveryTypes;
    // Auto-select only when there's exactly one option
    _selectedDeliveryType = types.length == 1 ? types.first : null;
  }

  void _addSelectedVariantToCart(ProductModel product) {
    if (_selectedVariant == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pack size')),
      );
      return;
    }

    if (kDebugMode) {
      if (kDebugMode == true) {
        if (kDebugMode == true) {
          debugPrint(
            'Adding ${product.name} (Pack of ${_selectedVariant!.packSize}) to cart',
          );
        }
      }
    }

    final types = _selectedVariant!.availableDeliveryTypes;
    if (types.length > 1 && _selectedDeliveryType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a delivery type')),
      );
      return;
    }
    final deliveryType = _selectedDeliveryType ??
        (types.isNotEmpty ? types.first : DeliveryType.quick);
    final warehouseId = _selectedVariant?.inventory?.warehouseId ??
        ref.read(cartProvider).value?.warehouseId ??
        ref.read(resolvedWarehouseProvider).firstOrNull ??
        'default';
    final cartItem = CartItem.fromVariant(
      variant: _selectedVariant!,
      deliveryType: deliveryType,
      warehouseId: warehouseId,
    );

    ref.read(cartProvider.notifier).addToCart(
          cartItem,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${product.name} (Pack of ${_selectedVariant!.packSize}) added to cart',
        ),
        action: SnackBarAction(
          label: 'VIEW CART',
          onPressed: () {
            final tab = deliveryType == DeliveryType.scheduled ? 1 : 0;
            context.pushReplacement('${AppRoutes.cart}?tab=$tab');
          },
        ),
      ),
    );
  }

  void _onAddToCart(ProductModel product) {
    _addSelectedVariantToCart(product);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExpanded = ref.watch(isExpandedProvider);
    final productAsync = ref.watch(productWithVariantsProvider(widget.product));

    return productAsync.when(
      loading: () => Scaffold(
        appBar: _buildAppBar(theme),
        body: const Center(child: AppLoader()),
      ),
      error: (e, _) => Scaffold(
        appBar: _buildAppBar(theme),
        body: Center(child: Text('Failed to load product: $e')),
      ),
      data: (product) {
        _initVariants(product);
        return Scaffold(
          appBar: _buildAppBar(theme),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImageSection(theme),
                      Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPrimaryInfo(theme, product),
                            SizedBox(height: 16.h),
                            _buildPackVariantSelector(theme, product),
                            SizedBox(height: 20.h),
                            _buildDetailTable(theme, isExpanded, product),
                            SizedBox(height: 10.h),
                          ],
                        ),
                      ),
                      RelatedProductsSection(product: product),

// product review widget
                    ],
                  ),
                ),
              ),
              _buildBottomActionPanel(theme, product),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageSection(ThemeData theme) {
    return SizedBox(
      height: 320.h,
      child: ProductImageSlider(imageUrls: widget.product.imageUrls ?? []),
    );
  }

  Widget _buildPrimaryInfo(ThemeData theme, ProductModel product) {
    final displayPrice = _selectedVariant?.price ?? product.price;
    final displayMrp = _selectedVariant?.mrp ?? product.mrp;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.brandName?.toUpperCase() ?? '',
            style: theme.textTheme.labelSmall,
          ),
          Text(product.name, style: theme.textTheme.headlineSmall),
          SizedBox(height: 8.h),
          Row(
            children: [
              Text(
                '₹${displayPrice.toStringAsFixed(2)}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 10.w),
              if (displayMrp != null)
                Text(
                  '₹${displayMrp.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              const Spacer(),
              _buildDiscountBadge(theme, product),
            ],
          ),
          SizedBox(height: 6.h),
          if (_selectedVariant != null)
            Text(
              'Pack of ${_selectedVariant!.packSize} ${product.unit}',
              style: theme.textTheme.bodySmall,
            )
          else
            Text('Unit: ${product.unit}', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildPackVariantSelector(ThemeData theme, ProductModel product) {
    final variants = product.activePackVariants;
    if (variants.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(16.w),
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Pack Size',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: variants.map((variant) {
              final isSelected = _selectedVariant?.id == variant.id;
              final isOutOfStock = variant.stock <= 0;

              return Opacity(
                opacity: isOutOfStock ? 0.5 : 1,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10.r),
                    onTap: isOutOfStock
                        ? null
                        : () => setState(() {
                              _selectedVariant = variant;
                              _autoSelectDelivery(variant);
                            }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary.withOpacity(0.08)
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Pack of ${variant.packSize}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            '₹${variant.price.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (isOutOfStock) ...[
                            SizedBox(height: 4.h),
                            Text(
                              'Out of Stock',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 12.h),
          _buildStockStatus(theme, product),
        ],
      ),
    );
  }

  Widget _buildStockStatus(ThemeData theme, ProductModel product) {
    final stock = _selectedVariant?.stock ?? product.currentStock;
    final minAlert = _selectedVariant?.minStockAlert ?? product.minStockAlert;
    final isLowStock = stock <= minAlert;
    final isOutOfStock = stock <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(25.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inventory_2,
                size: 16.sp,
                color: isOutOfStock
                    ? theme.colorScheme.error
                    : isLowStock
                        ? AppColors.warningDark
                        : theme.colorScheme.surface,
              ),
              SizedBox(width: 8.w),
              Text(
                isOutOfStock
                    ? 'Out of Stock'
                    : isLowStock
                        ? 'Only $stock packs left'
                        : 'In Stock ($stock packs)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                  color: isOutOfStock
                      ? theme.colorScheme.error
                      : isLowStock
                          ? AppColors.warningDark
                          : theme.colorScheme.surface,
                ),
              ),
            ],
          ),
        ),
        if (isOutOfStock) ...[
          SizedBox(height: 12.h),
          _buildStockAlertButton(theme, product),
        ],
      ],
    );
  }

  Widget _buildStockAlertButton(ThemeData theme, ProductModel product) {
    final productId = product.id ?? '';
    final subscriptionState = ref.watch(isSubscribedProvider(productId));

    return subscriptionState.when(
      loading: () => SizedBox(
        height: 40.h,
        child: const Center(child: AppLoader(strokeWidth: 2)),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (isSubscribed) {
        return SizedBox(
          width: double.infinity,
          height: 44.h,
          child: OutlinedButton.icon(
            onPressed: () => _toggleStockAlert(
              isSubscribed,
              productId: productId,
              productName: product.name,
            ),
            icon: Icon(
              isSubscribed
                  ? Icons.notifications_active
                  : Icons.notifications_none,
              size: 20.sp,
            ),
            label: Text(
              isSubscribed
                  ? 'Alert Set - Tap to Remove'
                  : 'Notify When Available',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: isSubscribed
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
              side: BorderSide(
                color: isSubscribed
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleStockAlert(
    bool isCurrentlySubscribed, {
    required String productId,
    required String productName,
  }) async {
    final notifier = ref.read(userStockAlertsProvider.notifier);

    bool success;
    if (isCurrentlySubscribed) {
      success = await notifier.unsubscribe(productId: productId);
    } else {
      success = await notifier.subscribe(
        productId: productId,
        productName: productName,
      );
    }

    // Refresh the subscription state
    ref.invalidate(isSubscribedProvider(productId));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? (isCurrentlySubscribed
                    ? 'Stock alert removed'
                    : 'You\'ll be notified when $productName is back in stock')
                : 'Something went wrong. Please try again.',
          ),
        ),
      );
    }
  }

  Widget _buildDetailTable(
    ThemeData theme,
    bool isExpanded,
    ProductModel product,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 18.sp,
                color: theme.colorScheme.primary,
              ),
              SizedBox(width: 8.w),
              Text(
                'Product Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildDetailRow(theme, 'SKU', product.sku),
          _buildDivider(theme),
          _buildDetailRow(
            theme,
            'Category',
            product.subCategoryId,
          ),
          _buildDivider(theme),
          _buildDetailRow(
            theme,
            'Supplier',
            product.supplier,
          ),
          if (isExpanded) ...[
            SizedBox(height: 18.h),
            Text(
              'Description',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            _buildDescriptionSection(theme, product),
          ],
          SizedBox(height: 6.h),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                ref.read(isExpandedProvider.notifier).state = !isExpanded;
              },
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
              ),
              label: Text(
                isExpanded ? 'View Less' : 'View More',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Divider(
        height: 1,
        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
      ),
    );
  }

  Widget _buildDetailRow(
    ThemeData theme,
    String label,
    String? value,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110.w,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              ':',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.trim().isNotEmpty == true ? value! : 'N/A',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionPanel(ThemeData theme, ProductModel product) {
    final displayPrice = _selectedVariant?.price ?? product.price;
    final types = _selectedVariant?.availableDeliveryTypes ?? [];
    final visibleTypes = types;
    final effectiveSelectedDeliveryType =
        visibleTypes.contains(_selectedDeliveryType)
            ? _selectedDeliveryType
            : null;
    final isReachable =
        _selectedVariant?.inventory != null && visibleTypes.isNotEmpty;
    ref.watch(isFavoriteProvider(product.id!));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final nextSelection = visibleTypes.length == 1
          ? visibleTypes.first
          : (visibleTypes.contains(_selectedDeliveryType)
              ? _selectedDeliveryType
              : null);

      if (nextSelection != _selectedDeliveryType) {
        setState(() => _selectedDeliveryType = nextSelection);
      }
    });

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Delivery type selector row
          if (visibleTypes.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: visibleTypes.map((type) {
                    final isSelected = effectiveSelectedDeliveryType == type;
                    final isOnly = visibleTypes.length == 1;
                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: GestureDetector(
                        onTap: isOnly
                            ? null
                            : () =>
                                setState(() => _selectedDeliveryType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? type.color.withValues(alpha: 0.12)
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(25.r),
                            border: Border.all(
                              color: isSelected
                                  ? type.color
                                  : theme.colorScheme.outlineVariant,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                type.icon,
                                size: 14.sp,
                                color: isSelected
                                    ? type.color
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                type.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? type.color
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (isOnly) ...[
                                SizedBox(width: 4.w),
                                Icon(
                                  Icons.check_circle,
                                  size: 13.sp,
                                  color: type.color,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // check if the product is already in favorite list

                Consumer(
                  builder: (context, ref, child) {
                    return IconButton(
                      icon: FavoriteButton(
                        productId: product.id!,
                        size: 28.sp,
                      ),
                      onPressed: () {
                        ref
                            .read(favoritesNotifierProvider.notifier)
                            .toggle(product.id!);
                      },
                    );
                  },
                ),

                // add a toggle button for mark favorite product
              ],
            ),
            SizedBox(height: 10.h),
          ],
          // Price + button row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '₹${displayPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.titleLarge,
                    ),
                    if (_selectedVariant != null)
                      Text(
                        'Pack of ${_selectedVariant!.packSize}',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              SizedBox(
                height: 50.h,
                child: ElevatedButton(
                  onPressed: (isReachable &&
                          _selectedVariant != null &&
                          _selectedVariant!.stock > 0)
                      ? () => _onAddToCart(product)
                      : null,
                  child: Text(!isReachable ? 'Out of Reach' : 'ADD TO CART'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountBadge(ThemeData theme, ProductModel product) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        '${product.discountPercent?.toStringAsFixed(0) ?? '0'}% OFF',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onPrimary,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      backgroundColor: theme.primaryColor,
      title: const Text('Store Explorer'),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: ActionChip(
            label: Text("Reviews"),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: theme.scaffoldBackgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20.r)),
                ),
                builder: (context) => DraggableScrollableSheet(
                  initialChildSize: 0.7,
                  minChildSize: 0.5,
                  maxChildSize: 0.95,
                  expand: false,
                  builder: (context, scrollController) => Column(
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 12.h),
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: ProductReviewWidget(
                                productId: widget.product.id!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
      ],
    );
  }

  Column _buildDescriptionSection(ThemeData theme, ProductModel product) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            product.description ?? 'No description available.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(height: 12.h),
      ],
    );
  }
}

class OfferWidget extends ConsumerWidget {
  final List<String>? offers;

  const OfferWidget({super.key, this.offers});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (offers == null || offers!.isEmpty) return const SizedBox();

    final couponsAsync = ref.watch(couponsByCodesProvider(offers!));

    return couponsAsync.when(
      data: (coupons) {
        if (coupons.isEmpty) return const SizedBox();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'Available Offers',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              children: <Widget>[
                ...coupons.map(
                  (coupon) => Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: CouponChip(coupon: coupon),
                  ),
                ),
              ],
            ),
          ],
        );
      },
      loading: () => Padding(
        padding: EdgeInsets.all(16.w),
        child: const Center(child: AppLoader()),
      ),
      error: (e, _) => const SizedBox(),
    );
  }
}

class CouponChip extends ConsumerWidget {
  final CouponModel coupon;

  const CouponChip({super.key, required this.coupon});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActionChip(
      onPressed: () {
        // the coupon
      },
      label: Text(coupon.code),
    );
  }
}

class RelatedProductsSection extends ConsumerWidget {
  final ProductModel product;

  const RelatedProductsSection({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sameCategoryAsync = ref.watch(relatedProductsProvider(product));
    final sameWarehouseAsync = ref.watch(
      sameWarehouseProductsProvider(product),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProductRow(
          title: 'More from this category',
          asyncProducts: sameCategoryAsync,
        ),
        _ProductRow(
          title: 'More from this store',
          asyncProducts: sameWarehouseAsync,
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  final String title;
  final AsyncValue<List<ProductModel>> asyncProducts;

  const _ProductRow({required this.title, required this.asyncProducts});

  @override
  Widget build(BuildContext context) {
    return asyncProducts.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (products) {
        if (products.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            SizedBox(
              height: 240.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: products.length,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder: (context, index) => SizedBox(
                  width: 160.w,
                  child: ProductCardWidget(product: products[index]),
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        );
      },
    );
  }
}
