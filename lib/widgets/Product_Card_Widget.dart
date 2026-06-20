import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sure_wholesaler/core/constants/app_constants.dart';
import 'package:sure_wholesaler/core/routing/app_router.dart';
import 'package:sure_wholesaler/models/pack_variant_model.dart';
import 'package:sure_wholesaler/models/product_model.dart';
import 'package:sure_wholesaler/widgets/Product_Image_Slider.dart';
import 'package:sure_wholesaler/widgets/image_builder.dart';

enum ProductCardLayout { grid, list }

class ProductCardWidget extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    return layout == ProductCardLayout.grid
        ? _GridProductCard(
            product: product,
            onTap: onTap,
            showDeliveryChips: showDeliveryChips,
            showDiscountBadge: showDiscountBadge,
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
            showDeliveryChips: showDeliveryChips,
            showPrice: showPrice,
            padding: padding,
            onTierSelected: onTierSelected,
          );
  }
}

class _GridProductCard extends StatelessWidget {
  const _GridProductCard({
    required this.product,
    required this.onTap,
    required this.showDeliveryChips,
    required this.showDiscountBadge,
  });

  final ProductModel product;
  final VoidCallback? onTap;
  final bool showDeliveryChips;
  final bool showDiscountBadge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final discountPercent = product.discountPercent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final imageHeight = constraints.maxWidth * 0.75;

        return GestureDetector(
          onTap: onTap ?? () => context.goToProductDetails(product),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceBright,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    ProductImageSlider(
                      imageUrls: product.imageUrls,
                      height: imageHeight,
                      borderRadius: 0,
                    ),
                    if (showDiscountBadge &&
                        discountPercent != null &&
                        discountPercent > 0)
                      Positioned(
                        top: 12.h,
                        left: 12.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.discount,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            '${discountPercent.toStringAsFixed(0)}% OFF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(15.w, 6.h, 5.w, 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                              height: 1.3,
                            ),
                          ),
                          if (product.unit.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              product.unit,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 6.h),
                      // if (showDeliveryChips) ...[
                      //   if (hasQuick || hasScheduled) ...[
                      //     Wrap(
                      //       spacing: 10.w,
                      //       runSpacing: 2.h,
                      //       children: [
                      //         if (hasQuick)
                      //           const _DeliveryChip(type: DeliveryType.quick),
                      //         if (hasScheduled)
                      //           const _DeliveryChip(
                      //             type: DeliveryType.scheduled,
                      //           ),
                      //       ],
                      //     ),
                      //   ] else ...[
                      //     Container(
                      //       padding: EdgeInsets.symmetric(
                      //         horizontal: 5.w,
                      //         vertical: 2.h,
                      //       ),
                      //       decoration: BoxDecoration(
                      //         color: scheme.errorContainer,
                      //         borderRadius: BorderRadius.circular(25.r),
                      //       ),
                      //       child: Text(
                      //         'Out of Reach',
                      //         style: TextStyle(
                      //           fontSize: 9.sp,
                      //           color: scheme.onErrorContainer,
                      //           fontWeight: FontWeight.w600,
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      //   SizedBox(height: 6.h),
                      // ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (product.mrp != null &&
                              product.mrp! > product.price) ...[
                            Flexible(
                              child: Text(
                                product.formattedMRP,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: scheme.onSurfaceVariant,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                          ],
                          Expanded(
                            child: Text(
                              product.formattedPrice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.price,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ListProductCard extends StatelessWidget {
  const _ListProductCard({
    required this.product,
    required this.onTap,
    required this.variant,
    this.removeButton,
    required this.quantity,
    required this.subtitle,
    required this.footer,
    required this.trailing,
    required this.heroTag,
    required this.showDeliveryChips,
    required this.showPrice,
    required this.padding,
    this.onTierSelected,
  });

  final ProductModel product;
  final VoidCallback? onTap;
  final PackVariant? variant;
  final int? quantity;
  final String? subtitle;
  final Widget? removeButton;

  final Widget? footer;
  final Widget? trailing;
  final Object? heroTag;
  final bool showDeliveryChips;
  final bool showPrice;
  final EdgeInsetsGeometry? padding;
  final void Function(PricingTier)? onTierSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Use tier pricing if quantity is provided
    final price = (variant != null && quantity != null)
        ? variant!.priceForQuantity(quantity!)
        : (variant?.price ?? product.price);

    final mrp = variant?.mrp ?? product.mrp ?? price;
    final packLabel =
        variant != null ? 'Pack of ${variant!.packSize}' : product.unit;
    final lineTotal = quantity != null ? price * quantity! : null;
    final hasQuick = product.packVariants.any((v) => v.isQuickAvailable);
    final hasScheduled =
        product.packVariants.any((v) => v.isScheduledAvailable);

    return InkWell(
      borderRadius: BorderRadius.circular(24.r),
      onTap: onTap ?? () => context.goToProductDetails(product),
      child: Container(
        padding: padding ?? EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: theme.canvasColor,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Column(
                    children: [
                      Hero(
                        tag: heroTag ?? product.id ?? product.name,
                        child: Container(
                          width: 90.w,
                          height: 90.w,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: product.imageUrls.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: ImageBuilder(
                                    url: product.imageUrls.first,
                                    width: 90.w,
                                    height: 90.w,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Icon(
                                  Icons.image_outlined,
                                  color: scheme.onSurfaceVariant,
                                ),
                        ),
                      ),
                      // if (trailing != null) ...[
                      //   SizedBox(height: 8.w),
                      //   trailing!,
                      // ],
                    ],
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (packLabel.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(999.r),
                            ),
                            child: Text(
                              packLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        if (subtitle != null) ...[
                          SizedBox(height: 8.h),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (showDeliveryChips && (hasQuick || hasScheduled)) ...[
                          SizedBox(height: 8.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 4.h,
                            children: [
                              if (hasQuick)
                                const _DeliveryChip(type: DeliveryType.quick),
                              if (hasScheduled)
                                const _DeliveryChip(type: DeliveryType.scheduled),
                            ],
                          ),
                        ],
                        if (showPrice) ...[
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              Text(
                                '₹${price.toStringAsFixed(2)}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scheme.primary,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              if (mrp > price)
                                Text(
                                  '₹${mrp.toStringAsFixed(2)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ],

                        if (lineTotal != null) ...[
                          SizedBox(height: 6.h),
                          Text(
                            'Total: ₹${lineTotal.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        // if (footer != null) ...[
                        //   SizedBox(height: 10.h),
                        //   footer!,
                        // ],


                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.end,
                        //   children: <Widget>[removeButton!],
                        // )
                      ],
                    ),
                  ),
                  // if (trailing != null) ...[
                  //   SizedBox(width: 8.w),
                  //   trailing!,
                  // ],
                ],
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[trailing!, removeButton!],
            ),

            SizedBox(height: 10,),

            if (variant != null && variant!.pricingTiers.isNotEmpty)
              PricingTierList(
                pricingTiers: variant!.pricingTiers,
                quantity: quantity ?? 0,
                onTierSelected: onTierSelected,
              )

          ],
        ),
      ),
    );
  }

 }


class PricingTierList extends StatefulWidget {
  final List<PricingTier> pricingTiers;
  final int quantity;
  final void Function(PricingTier tier)? onTierSelected;

  const PricingTierList({
    super.key,
    required this.pricingTiers,
    required this.quantity,
    this.onTierSelected,
  });

  @override
  State<PricingTierList> createState() => _PricingTierListState();
}


class _PricingTierListState extends State<PricingTierList> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Find the current active tier based on quantity
    PricingTier? activeTier;
    for (var tier in widget.pricingTiers) {
      if (widget.quantity >= tier.minQty) {
        if (activeTier == null || tier.minQty > activeTier.minQty) {
          activeTier = tier;
        }
      }
    }

    return Wrap(
      spacing: 10,
      runSpacing: 15,
      children: widget.pricingTiers.map((tier) {
        final isSelected = activeTier == tier;

        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            widget.onTierSelected?.call(tier);
          },
          child: Container(
            padding:  EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 5.w,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20.w),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${tier.minQty}+",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? theme.colorScheme.onPrimaryContainer : null,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "₹${tier.price}",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isSelected ? theme.colorScheme.onPrimaryContainer : null,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DeliveryChip extends StatelessWidget {
  final DeliveryType type;

  const _DeliveryChip({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: type.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(type.icon, size: 12.sp, color: type.color),
          SizedBox(width: 4.w),
          Text(
            type.label,
            style: TextStyle(
              fontSize: 9.sp,
              color: type.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class DeliveryBadge extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  const DeliveryBadge({
    super.key,
    required this.text,
    required this.background,
    required this.foreground,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.sp, color: foreground),
            SizedBox(width: 3.w),
          ],
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
