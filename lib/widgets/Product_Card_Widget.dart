import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ag_mall/core/constants/app_constants.dart';
import 'package:ag_mall/core/routing/app_router.dart';
import 'package:ag_mall/models/pack_variant_model.dart';
import 'package:ag_mall/models/product_model.dart';
import 'package:ag_mall/widgets/image_builder.dart';

enum ProductCardLayout { grid, list }

class ProductCardWidget extends StatelessWidget {
  static double get gridWidth => 145.w;

  static double get gridHeight => 240.w;

  static double get listMinHeight => 100.h;

  const ProductCardWidget({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.layout = ProductCardLayout.grid,
    this.variant,
    this.quantity,
    this.subtitle,
    this.footer,
    this.trailing,
    this.heroTag,
    this.showDeliveryChips = true,
    this.showDiscountBadge = true,
    this.showPrice = true,
    this.padding,
    this.removeButton,
    this.onTierSelected,
    this.customBadge,
    this.attributes,
    this.pointsEarned,
    this.showPoints = true,
    this.showTiers = true,
  });

  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final void Function(PricingTier)? onTierSelected;
  final ProductCardLayout layout;
  final PackVariant? variant;
  final int? quantity;
  final String? subtitle;
  final Widget? footer;
  final Widget? removeButton;
  final Widget? trailing;
  final Object? heroTag;
  final bool showDeliveryChips;
  final bool showDiscountBadge;
  final bool showPrice;
  final EdgeInsetsGeometry? padding;
  final Widget? customBadge;
  final Map<String, String>? attributes;
  final int? pointsEarned;
  final bool showPoints;
  final bool showTiers;

  @override
  Widget build(BuildContext context) {
    final card = layout == ProductCardLayout.grid
        ? _GridProductCard(
            product: product,
            onTap: onTap,
            showDiscountBadge: showDiscountBadge,
            customBadge: customBadge,
            onAddToCart: onAddToCart,
            heroTag: heroTag,
            subtitle: subtitle,
            pointsEarned: pointsEarned,
            showPoints: showPoints,
          )
        : _ListProductCard(
            product: product,
            onTap: onTap,
            variant: variant,
            quantity: quantity,
            removeButton: removeButton,
            subtitle: subtitle,
            footer: footer,
            trailing: trailing,
            heroTag: heroTag,
            showPrice: showPrice,
            padding: padding,
            onTierSelected: onTierSelected,
            customBadge: customBadge,
            onAddToCart: onAddToCart,
            attributes: attributes,
            pointsEarned: pointsEarned,
            showPoints: showPoints,
            showTiers: showTiers,
          );

    return card;
  }
}

class _GridProductCard extends StatelessWidget {
  const _GridProductCard({
    required this.product,
    required this.onTap,
    required this.showDiscountBadge,
    this.customBadge,
    this.onAddToCart,
    this.heroTag,
    this.subtitle,
    this.pointsEarned,
    required this.showPoints,
  });

  final ProductModel product;
  final VoidCallback? onTap;
  final bool showDiscountBadge;
  final Widget? customBadge;
  final VoidCallback? onAddToCart;
  final String? subtitle;
  final Object? heroTag;
  final int? pointsEarned;
  final bool showPoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final discountPercent = product.discountPercent;
    final firstVariant = product.packVariants.isNotEmpty ? product.packVariants.first : null;
    final price = firstVariant?.price ?? product.price;
    final mrp = firstVariant?.mrp ?? product.mrp;
    final imageUrl = product.imageUrls.isNotEmpty ? product.imageUrls.first : null;

    final actualPoints = pointsEarned ?? (firstVariant != null ? firstVariant.pointsForQuantity(1) : 0);

    return GestureDetector(
      onTap: onTap ?? () => context.goToProductDetails(product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Hero(
                        tag: heroTag ?? 'grid_${product.id}_${identityHashCode(this)}_${DateTime.now().microsecondsSinceEpoch}',
                        child: imageUrl != null
                            ? ImageBuilder(url: imageUrl, fit: BoxFit.contain)
                            : Icon(Icons.shopping_bag_outlined, color: scheme.primary, size: 36.sp),
                      ),
                    ),
                  ),
                ),
                if (customBadge != null)
                  Positioned(top: 8.h, left: 8.w, child: customBadge!)
                else if (showDiscountBadge && discountPercent != null && discountPercent >= 1)
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Text(
                        '${discountPercent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                if (onAddToCart != null)
                  Positioned(
                    bottom: 8.h,
                    right: 8.w,
                    child: GestureDetector(
                      onTap: onAddToCart,
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppColors.brandSeed,
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandSeed.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Icon(Icons.add_rounded, color: Colors.white, size: 18.sp),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          // Content Section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      AppConfig.formatPrice(price),
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.brandSeed,
                      ),
                    ),
                    if (mrp != null && mrp > price) ...[
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          AppConfig.formatPrice(mrp),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.textHint,
                            decoration: TextDecoration.lineThrough,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (showPoints && actualPoints > 0) ...[
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(color: Colors.amber.withValues(alpha: 0.3), width: 0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stars_rounded, size: 12.sp, color: Colors.amber[800]),
                        SizedBox(width: 4.w),
                        Text(
                          'Earn $actualPoints Pts',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.amber[900],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListProductCard extends StatelessWidget {
  const _ListProductCard({
    required this.product,
    required this.onTap,
    this.variant,
    this.removeButton,
    this.quantity,
    this.subtitle,
    this.footer,
    this.trailing,
    this.heroTag,
    required this.showPrice,
    this.padding,
    this.onTierSelected,
    this.customBadge,
    this.onAddToCart,
    this.attributes,
    this.pointsEarned,
    required this.showPoints,
    required this.showTiers,
  });

  final ProductModel product;
  final VoidCallback? onTap;
  final PackVariant? variant;
  final int? quantity;
  final String? subtitle;
  final Widget? removeButton;
  final Widget? customBadge;
  final Widget? footer;
  final Widget? trailing;
  final Object? heroTag;
  final bool showPrice;
  final EdgeInsetsGeometry? padding;
  final void Function(PricingTier)? onTierSelected;
  final VoidCallback? onAddToCart;
  final Map<String, String>? attributes;
  final int? pointsEarned;
  final bool showPoints;
  final bool showTiers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final firstVariant = variant ?? (product.packVariants.isNotEmpty ? product.packVariants.first : null);
    final price =
        (firstVariant != null && quantity != null) ? firstVariant.priceForQuantity(quantity!) : (firstVariant?.price ?? product.price);

    final mrp = firstVariant?.mrp ?? product.mrp;

    // Enhanced Label logic to show both Size/Attributes AND Pack Size
    String unitLabel = product.unit;
    final Map<String, String> mergedAttributes = {...?variant?.attributes, ...?attributes};

    if (firstVariant != null || mergedAttributes.isNotEmpty) {
      final attrPart = mergedAttributes.values.join(' / ');
      final packPart = (firstVariant != null && firstVariant.packSize > 1) ? 'Pack of ${firstVariant.packSize}' : '';
      if (attrPart.isNotEmpty && packPart.isNotEmpty) {
        unitLabel = '$attrPart · $packPart';
      } else if (attrPart.isNotEmpty) {
        unitLabel = attrPart;
      } else if (packPart.isNotEmpty) {
        unitLabel = packPart;
      }
    }

    final imageUrl = product.imageUrls.isNotEmpty ? product.imageUrls.first : null;
    final discountPercent = product.discountPercent;

    final actualPoints = pointsEarned ?? (firstVariant != null ? firstVariant.pointsForQuantity(quantity ?? 1) * (quantity ?? 1) : 0);

    return InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap ?? () => context.goToProductDetails(product),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: scheme.surface,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image — made bigger: 64.w -> 84.w
                      Hero(
                        tag: heroTag ?? 'list_${product.id}',
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 84.w,
                              height: 84.w,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14.r),
                                child: imageUrl != null
                                    ? ImageBuilder(
                                        url: imageUrl, fit: BoxFit.cover)
                                    : Icon(Icons.shopping_bag_outlined,
                                        color: scheme.primary, size: 26.sp),
                              ),
                            ),
                            if (customBadge != null)
                              Positioned(
                                  top: -4.h, left: -4.w, child: customBadge!)
                            else if (discountPercent != null &&
                                discountPercent >= 1)
                              Positioned(
                                top: -4.h,
                                left: -4.w,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.successLight,
                                    borderRadius: BorderRadius.circular(999.r),
                                  ),
                                  child: Text(
                                    '${discountPercent.round()}%',
                                    style: TextStyle(
                                      color: AppColors.successDark,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 8.sp,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.w),
                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                  right: removeButton != null ? 24.w : 0),
                              child: Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (product.brandName != null) ...[
                              SizedBox(height: 1.h),
                              Text(
                                product.brandName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            SizedBox(height: 4.h),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6.w,
                              runSpacing: 2.h,
                              children: [
                                if (showPrice) ...[
                                  Text(
                                    AppConfig.formatPrice(price),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.brandSeed,
                                    ),
                                  ),
                                  if (mrp != null && mrp > price)
                                    Text(
                                      AppConfig.formatPrice(mrp),
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        decoration: TextDecoration.lineThrough,
                                        color: AppColors.textHint,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                                if (unitLabel.isNotEmpty)
                                  Text(
                                    unitLabel,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                            if (showPoints && actualPoints > 0) ...[
                              SizedBox(height: 8.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6.r),
                                  border: Border.all(
                                    color: Colors.amber.withValues(alpha: 0.4),
                                    width: 0.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.stars_rounded,
                                        size: 12.sp, color: Colors.amber[800]),
                                    SizedBox(width: 4.w),
                                    Text(
                                      "Earn $actualPoints Pts",
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.amber[900],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      if (trailing != null)
                        trailing!
                      else if (onAddToCart != null)
                        SizedBox(
                          height: 32.h,
                          width: 32.w,
                          child: IconButton.filled(
                            padding: EdgeInsets.zero,
                            onPressed: onAddToCart,
                            icon: Icon(Icons.add_rounded, size: 18.sp),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.brandSeed,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 28.h,
                          width: 28.w,
                          decoration: BoxDecoration(
                            color: AppColors.brandSeed.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.arrow_forward_ios_rounded,
                              size: 12.sp, color: AppColors.brandSeed),
                        ),
                    ],
                  ),
                  if (showTiers &&
                      variant != null &&
                      variant!.pricingTiers.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: PricingTierList(
                        pricingTiers: variant!.pricingTiers,
                        quantity: quantity ?? 0,
                        onTierSelected: onTierSelected,
                        basePoints: variant!.productPoint,
                      ),
                    ),
                  if (footer != null)
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: footer!,
                    ),
                ],
              ),
              if (removeButton != null)
                Positioned(
                  bottom: 3.h,
                  right: -8.w,
                  child: removeButton!,
                ),
            ],
          ),
        ));
  }
}

class PricingTierList extends StatelessWidget {
  final List<PricingTier> pricingTiers;
  final int quantity;
  final void Function(PricingTier tier)? onTierSelected;
  final int basePoints;

  const PricingTierList({
    super.key,
    required this.pricingTiers,
    required this.quantity,
    this.onTierSelected,
    this.basePoints = 0,
  });

  @override
  Widget build(BuildContext context) {
    PricingTier? activeTier;
    for (var tier in pricingTiers) {
      if (quantity >= tier.minQty) {
        if (activeTier == null || tier.minQty > activeTier.minQty) {
          activeTier = tier;
        }
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: pricingTiers.map((tier) {
          final isSelected = activeTier == tier;
          final displayPoints = tier.productPoint > 0 ? tier.productPoint : basePoints;

          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: InkWell(
              onTap: () => onTierSelected?.call(tier),
              borderRadius: BorderRadius.circular(8.r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.brandSeed.withValues(alpha: 0.1) : AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isSelected ? AppColors.brandSeed : AppColors.border.withValues(alpha: 0.5),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.brandSeed : AppColors.textHint.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        "${tier.minQty}+",
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w900,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppConfig.formatPrice(tier.price, decimals: 0),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? AppColors.brandSeed : AppColors.textPrimary,
                          ),
                        ),
                        if (displayPoints > 0)
                          Text(
                            "$displayPoints pts",
                            style: TextStyle(
                              fontSize: 7.sp,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.brandSeed.withValues(alpha: 0.8) : AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
