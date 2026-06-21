import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:sure_wholesaler/core/routing/app_routes.dart';
import 'package:sure_wholesaler/core/routing/app_router.dart';
import 'package:sure_wholesaler/features/business_kyc/models/business_kyc_model.dart';
import 'package:sure_wholesaler/features/business_kyc/providers/business_kyc_providers.dart';
import 'package:sure_wholesaler/notifiers/user_notifier.dart';

import 'package:sure_wholesaler/models/cart_model.dart';
import 'package:sure_wholesaler/models/pack_variant_model.dart';
import 'package:sure_wholesaler/models/product_model.dart';
import 'package:sure_wholesaler/notifiers/cart_notifier.dart';
import 'package:sure_wholesaler/notifiers/variant_notifier.dart';
import 'package:sure_wholesaler/screens/orders/Order_Screen.dart';
import 'package:sure_wholesaler/services/warehouse_service.dart';
import 'package:sure_wholesaler/core/constants/asset_constants.dart';
import 'package:sure_wholesaler/widgets/app_loader.dart';
import 'package:sure_wholesaler/widgets/Product_Card_Widget.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({
    super.key,
    this.subscriptionOnly = false,
    this.embedded = false,
  });

  final bool subscriptionOnly;
  // When true, skips Scaffold/AppBar â€” for embedding inside another tab screen.
  final bool embedded;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final Set<String> _itemsPendingDeletion = {};

  @override
  void initState() {
    super.initState();
  }

  /// Unique key for a cart item (warehouse + product + variant)
  String _itemKey(CartItem item) =>
      '${item.warehouseId}_${item.productId}_${item.packVariantId}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subscriptionOnly = widget.subscriptionOnly;

    final productsAsync = ref.watch(cartItemsProvider);
    final cartAsync = ref.watch(cartProvider);

    final tabContent = productsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: AppLoader()),
      error: (e, stacktrace) {
        print("Error loading products for cart: $e");
        print(stacktrace);
        return Center(child: Text("Something went wrong"));
      },
      data: (products) {
        final CartItemModel? cartItemModel = cartAsync.value;
        if (cartItemModel == null) {
          return const Center(child: AppLoader());
        }
        return _buildTabContent(
          warehouseItems: cartItemModel.warehouseItems,
          products: products,
          deliveryType: DeliveryType.scheduled,
          subscriptionOnly: subscriptionOnly,
          emptyTitle: subscriptionOnly
              ? 'No scheduled subscription items'
              : 'No  delivery items',
          emptySubtitle: subscriptionOnly
              ? 'Add scheduled subscription products to see them here'
              : 'Add  delivery products to see them here',
        );
      },
    );

    if (widget.embedded) {
      return Column(
        children: [
          Expanded(child: tabContent),
        ],
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(RouteNames.offers),
        backgroundColor: scheme.primary,
        elevation: 4,
        icon: const Icon(Icons.local_offer_rounded, color: Colors.white),
        label: const Text("OFFERS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
      ),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        automaticallyImplyActions: false,
        title: Text(
          subscriptionOnly ? 'Subscription Cart' : 'Your Cart',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900,

          color: Colors.white

          ),
        ),
      ),
      body: tabContent,
    );
  }

  Widget _buildTabContent({
    required Map<String, List<CartItem>> warehouseItems,
    required Map<String, ProductModel> products,
    required DeliveryType deliveryType,
    required bool subscriptionOnly,
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    final sections = <String, List<CartItem>>{};
    for (final entry in warehouseItems.entries) {
      final filtered = entry.value.where((item) {
        if (!_itemsPendingDeletion.contains(_itemKey(item))) {
          final matchesDelivery = deliveryType == DeliveryType.quick
              ? item.selectedDeliveryType == null ||
                  item.selectedDeliveryType == DeliveryType.quick
              : item.selectedDeliveryType == DeliveryType.scheduled;

          if (subscriptionOnly) {
            return item.isSubscription && matchesDelivery;
          }
          return !item.isSubscription && matchesDelivery;
        }
        return false;
      }).toList();
      if (filtered.isNotEmpty) sections[entry.key] = filtered;
    }

    if (sections.isEmpty) {
      return _EmptyCartState(title: emptyTitle, subtitle: emptySubtitle);
    }

    return ListView(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      children: sections.entries
          .map((e) => _WarehouseSection(
                warehouseId: e.key,
                items: e.value,
                products: products,
                deliveryType: deliveryType,
                subscriptionOnly: subscriptionOnly,
                onRemove: _onRemoveItem,
                embedded: widget.embedded,
              ))
          .toList(),
    );
  }

  void _onRemoveItem(CartItem item) {
    final key = _itemKey(item);
    if (_itemsPendingDeletion.contains(key)) return;

    debugPrint('Removing item from UI: $key');
    setState(() {
      _itemsPendingDeletion.add(key);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: const Text("Item removed from your cart"),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: "UNDO",
              onPressed: () {
                debugPrint('Undo removal: $key');
                setState(() {
                  _itemsPendingDeletion.remove(key);
                });
              },
            ),
          ),
        )
        .closed
        .then((reason) {
      if (reason != SnackBarClosedReason.action &&
          mounted &&
          _itemsPendingDeletion.contains(key)) {
        debugPrint('Actually removing from Firestore: $key');
        ref.read(cartProvider.notifier).removeFromCart(item);
        setState(() {
          _itemsPendingDeletion.remove(key);
        });
      }
    });
  }
}

class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState({
    this.title = 'Your cart is empty',
    this.subtitle = 'Add items to get started',
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 26.w,
            vertical: 32.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetConstants.illuShoppingCart,
                height: 140.h,
                fit: BoxFit.contain,
              ),

              SizedBox(height: 24.h),

              /// Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 10.h),

              /// Subtitle
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),

              SizedBox(height: 28.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _WarehouseSection extends ConsumerWidget {
  const _WarehouseSection({
    required this.warehouseId,
    required this.items,
    required this.products,
    required this.deliveryType,
    required this.subscriptionOnly,
    required this.onRemove,
    required this.embedded,
  });

  final String warehouseId;
  final List<CartItem> items;
  final Map<String, ProductModel> products;
  final DeliveryType deliveryType;
  final bool subscriptionOnly;
  final void Function(CartItem) onRemove;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = Theme.of(context).colorScheme;

    final warehouses = ref.watch(activeWarehousesProvider).asData?.value ?? [];
    final warehouse = warehouses.where((w) => w.id == warehouseId).firstOrNull;
    final label = warehouse?.name ??
        (warehouseId == 'default'
            ? 'Main Store'
            : 'Store #${warehouseId.length > 6 ? warehouseId.substring(warehouseId.length - 6) : warehouseId}');

    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.warehouse_rounded, size: 18.sp, color: scheme.primary),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${items.length} item${items.length == 1 ? '' : 's'}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Column(
              children: items.map((item) {
                final product = products[item.productId];
                if (product == null) return const SizedBox.shrink();
                return _CartItemTile(
                  item: item,
                  product: product,
                  onRemove: () => onRemove(item),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          Builder(
            builder: (context) {
              double total = 0;
              final checkoutProducts = <ProductModel>[];
              for (final item in items) {
                final product = products[item.productId];
                if (product == null) continue;
                final variant = product.getPackVariant(item.packVariantId);
                final price = variant != null
                    ? variant.priceForQuantity(item.quantity)
                    : product.price;
                total += price * item.quantity;
                if (!checkoutProducts.any((p) => p.id == product.id)) {
                  checkoutProducts.add(product);
                }
              }

              if (checkoutProducts.isEmpty) return const SizedBox.shrink();

              return _CheckoutBar(
                total: total,
                products: checkoutProducts,
                warehouseId: warehouseId,
                deliveryType: deliveryType,
                subscriptionOnly: subscriptionOnly,
                embedded: embedded,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  const _CartItemTile({
    required this.item,
    required this.product,
    required this.onRemove,
  });

  final CartItem item;
  final ProductModel product;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final cartNotifier = ref.read(cartProvider.notifier);
    final variantsAsync = ref.watch(
      variantsByWarehouseProvider(
        (productId: item.productId, warehouseId: item.warehouseId),
      ),
    );
    final warehouseVariant = variantsAsync.asData?.value.firstWhere(
          (variant) => variant.id == item.packVariantId,
          orElse: () =>
              product.getPackVariant(item.packVariantId) ??
              PackVariant.placeholder(item.productId),
        ) ??
        product.getPackVariant(item.packVariantId);
    final variant = warehouseVariant;

    final stock = variant?.stock ?? 0;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ProductCardWidget(
        product: product,
        layout: ProductCardLayout.list,
        removeButton: InkWell(
          borderRadius: BorderRadius.circular(999.r),
          onTap: onRemove,
          child: Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: scheme.errorContainer.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.close_rounded,
              size: 18.sp,
              color: scheme.error,
            ),
          ),
        ),
        variant: variant,
        quantity: item.quantity,
        heroTag: product.id,
        showDeliveryChips: false,
        onTierSelected: (tier) {
          // Set quantity to the minimum required for this tier
          cartNotifier.updateQuantity(item.copyWith(quantity: tier.minQty));
        },
        footer: item.isSubscription
            ? Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.autorenew_rounded,
                      size: 14.sp,
                      color: scheme.onPrimaryContainer,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'Subscription Item',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            : null,
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(999.r),
                    onTap: item.quantity == 1
                        ? null
                        : () => cartNotifier.decrementQuantity(item),
                    child: Icon(
                      Icons.remove_circle_outline_rounded,
                      size: 22.sp,
                      color:
                          item.quantity == 1 ? scheme.outline : scheme.primary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    item.quantity.toString(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  InkWell(
                    borderRadius: BorderRadius.circular(999.r),
                    onTap: () {
                      if (item.quantity < stock) {
                        cartNotifier.incrementQuantity(item);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            behavior: SnackBarBehavior.floating,
                            content: Text('Only available stock can be added'),
                          ),
                        );
                      }
                    },
                    child: Icon(
                      Icons.add_circle_rounded,
                      size: 22.sp,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutBar extends ConsumerWidget {
  const _CheckoutBar({
    required this.total,
    required this.products,
    required this.warehouseId,
    required this.deliveryType,
    required this.subscriptionOnly,
    required this.embedded,
  });

  final double total;
  final List<ProductModel> products;
  final String warehouseId;
  final DeliveryType deliveryType;
  final bool subscriptionOnly;
  final bool embedded;

  void _onCheckoutPressed(BuildContext context, WidgetRef ref) {
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to continue.')),
      );
      return;
    }

    // final kycAsync = ref.read(businessKycByUserIdProvider(uid));

    // // Handle provider states synchronously in this callback.
    // if (kycAsync.isLoading) {
    //   print(
    //       "KYC status is still loading for user $uid. Please wait before checking out.");
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Checking KYC status...')),
    //   );
    //   return;
    // }

    // if (kycAsync.hasError) {
    //   print("Error loading KYC status for user $uid: ${kycAsync.error}");
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text('Error loading KYC status: ${kycAsync.error}')),
    //   );
    //   return;
    // }

    // final kyc = kycAsync.asData?.value;
    // final status = kyc?.verification.kycStatus;
    // if (status != KycStatus.approved) {
    //   showDialog(
    //     context: context,
    //     builder: (ctx) => AlertDialog(
    //       title: const Text('KYC Verification Required'),
    //       content: Text(
    //         status == KycStatus.pending
    //             ? 'Your KYC is under review. You can place orders once it is approved.'
    //             : status == KycStatus.rejected
    //                 ? 'Your KYC was rejected. Please resubmit your documents to continue.'
    //                 : 'Please complete your KYC verification before placing an order.',
    //       ),
    //       actions: [
    //         TextButton(
    //           onPressed: () => Navigator.of(ctx).pop(),
    //           child: const Text('Cancel'),
    //         ),
    //         TextButton(
    //           onPressed: () {
    //             Navigator.of(ctx).pop();
    //             context.pushNamed(RouteNames.kycStatus);
    //           },
    //           child: const Text('Go to KYC'),
    //         ),
    //       ],
    //     ),
    //   );
    //   return;
    // }

    context.pushNamed(
      RouteNames.checkoutScreen,
      queryParameters: {
        'warehouseId': warehouseId,
        'deliveryType': deliveryType.name,
        'isSubscription': subscriptionOnly.toString(),
      },
      extra: products,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    // Pre-subscribe so the stream is loaded before the user taps checkout.
    final uid = ref.watch(currentUserIdProvider);
    if (uid != null) ref.watch(businessKycByUserIdProvider(uid));

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ORDER TOTAL',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  '₹${total.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          ElevatedButton(
            onPressed: () => _onCheckoutPressed(context, ref),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              'CHECKOUT',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
