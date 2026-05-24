import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:sure_wholesaler/models/cart_model.dart';
import 'package:sure_wholesaler/models/pack_variant_model.dart';
import 'package:sure_wholesaler/models/product_model.dart';
import 'package:sure_wholesaler/widgets/NoProductWidget.dart';
import 'package:sure_wholesaler/notifiers/cart_notifier.dart';
import 'package:sure_wholesaler/notifiers/product_notifier.dart';
import 'package:sure_wholesaler/widgets/Product_Card_Widget.dart';
import 'package:sure_wholesaler/widgets/app_loader.dart';

class CategoryItems extends ConsumerStatefulWidget {
  final String categoryId;
  final String categoryName;
  final String? subcategoryId;
  final String? brandId;
  final String? brandName;

  const CategoryItems({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.subcategoryId,
    this.brandName,
    this.brandId,
  });

  @override
  ConsumerState<CategoryItems> createState() => _CategoryItemsState();
}

class _CategoryItemsState extends ConsumerState<CategoryItems> {
  String _sortBy = 'Popular';
  bool _isGridView = true;

  @override
  Widget build(BuildContext context) {

    if (kDebugMode) {
      debugPrint(
          'CategoryItems → brandId: ${widget.brandId}, categoryId: ${widget.categoryId}');
    }

    final productsAsync = widget.brandId != null
        ? ref.watch(productsByBrandStreamProvider(widget.brandId!))
        : widget.subcategoryId != null
            ? ref.watch(
                productsBySubcategoryStreamProvider(
                  SubcategoryParams(
                    categoryId: widget.categoryId,
                    subcategoryId: widget.subcategoryId!,
                  ),
                ),
              )
            : ref.watch(productsByCategoryStreamProvider(widget.categoryId));

    return Scaffold(
      body: productsAsync.when(
        loading: () => const Center(child: AppLoader()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (products) {
          final sortedProducts = _sortProducts(products);
          if (sortedProducts.isEmpty) {
            return const NoProductWidget();
          }

          return CustomScrollView(
            slivers: [
              _buildAppBar(context),
              _buildFilterBar(context, sortedProducts.length),
              SliverPadding(
                padding: EdgeInsets.all(12.w),
                sliver: _isGridView
                    ? _buildGridView(sortedProducts)
                    : _buildListView(sortedProducts),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
            ],
          );
        },
      ),
    );
  }

  // ================= APP BAR =================
  SliverAppBar _buildAppBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SliverAppBar(
      title: Text(
        widget.brandName ?? widget.categoryName,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: scheme.onPrimary,
        ),
      ),
      backgroundColor: scheme.primary,
      floating: true,
      pinned: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: scheme.onPrimary),
        onPressed: () => context.pop(),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.search, color: scheme.onPrimary),
          onPressed: () {
            context.push('/search');
          },
        ),
        IconButton(
          icon: Icon(
            _isGridView ? Icons.list : Icons.grid_view,
            color: scheme.onPrimary,
          ),
          onPressed: () => setState(() => _isGridView = !_isGridView),
        ),
      ],
    );
  }

  // ================= FILTER BAR =================
  SliverToBoxAdapter _buildFilterBar(BuildContext context, int count) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        color: scheme.surface,
        child: Row(
          children: [
            Text(
              '$count Products',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            _buildSortDropdown(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSortDropdown(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          isDense: true,
          icon: Icon(Icons.keyboard_arrow_down, size: 20.sp),
          items: const [
            'Popular',
            'Price: Low to High',
            'Price: High to Low',
            'Newest',
          ]
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _sortBy = value);
            }
          },
        ),
      ),
    );
  }

  // ================= GRID VIEW =================
  Widget _buildGridView(List<ProductModel> products) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: 0.72,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final product = products[index];
          return ProductCardWidget(
            product: product,
            onTap: () => _onProductTap(product),
            onAddToCart: () => _onAddToCart(product),
          );
        },
        childCount: products.length,
      ),
    );
  }

  // ================= LIST VIEW =================
  Widget _buildListView(List<ProductModel> products) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final product = products[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ProductCardWidget(
              product: product,
              onTap: () => _onProductTap(product),
              onAddToCart: () => _onAddToCart(product),
            ),
          );
        },
        childCount: products.length,
      ),
    );
  }

  // ================= SORT =================
  List<ProductModel> _sortProducts(List<ProductModel> products) {
    final list = List<ProductModel>.from(products);

    if (_sortBy == 'Price: Low to High') {
      list.sort((a, b) => a.displayPrice.compareTo(b.displayPrice));
    } else if (_sortBy == 'Price: High to Low') {
      list.sort((a, b) => b.displayPrice.compareTo(a.displayPrice));
    }

    return list;
  }

  // ================= ACTIONS =================
  void _onProductTap(ProductModel product) {
    context.push('/product/${product.id}', extra: product);
  }

  void _onAddToCart(ProductModel product) {
    final activeVariants = product.activePackVariants;
    if (activeVariants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pack variants available')),
      );
      return;
    }

    final variant = activeVariants.first;
    if (variant.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This product is out of stock')),
      );
      return;
    }

    final deliveryType = variant.availableDeliveryTypes.isNotEmpty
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
              warehouseId: warehouseId),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('${product.name} (Pack of ${variant.packSize}) added to cart'),
        action: SnackBarAction(
          label: 'VIEW CART',
          onPressed: () {
            final tab = deliveryType == DeliveryType.scheduled ? 1 : 0;
            context.push('/cart?tab=$tab');
          },
        ),
      ),
    );
  }
}
