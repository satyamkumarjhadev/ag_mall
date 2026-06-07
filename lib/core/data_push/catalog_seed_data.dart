import 'package:sure_wholesaler/models/inventory_model.dart';
import 'package:sure_wholesaler/models/pack_variant_model.dart';
import 'package:sure_wholesaler/models/product_model.dart';
import 'package:sure_wholesaler/models/stock_alert_model.dart';
import 'package:sure_wholesaler/models/warehouse_model.dart';

// ---------------------------------------------------------------------------
// CatalogSeedData  —  fashion catalog: 2 products, 48 variants total
//
//  1. Men's Sports Running Shoes  (prod_shoes)
//       Colours : Black | White | Navy Blue | Brown
//       Sizes   : 6 | 7 | 8 | 9 | 10 | 11  (UK)
//       Variants: 24  (4 colours x 6 sizes)
//
//  2. Men's Classic Slim Fit Jeans (prod_jeans)
//       Colours : Dark Blue | Black | Grey | Light Blue
//       Sizes   : 28 | 30 | 32 | 34 | 36 | 38  (inches waist)
//       Variants: 24  (4 colours x 6 sizes)
//
// Every variant has a unique:
//   id, sku, attributes (colour+size), price, mrp, pricingTiers,
//   weight (size-specific), stock, minStockAlert, imageUrl (colour-specific)
// ---------------------------------------------------------------------------

class CatalogSeedData {
  CatalogSeedData._();

  static final DateTime _now = DateTime.now();
  static DateTime get now => _now;

  // ── Warehouse ──────────────────────────────────────────────────────────────

  static const String whPurnia = 'wh_purnia';
  static const _scheduledOnlyDelivery = [DeliveryType.scheduled];
  static const Map<String, List<DeliveryType>> _warehouseDeliveryTypes = {
    whPurnia: _scheduledOnlyDelivery,
  };

  // ── Delivery configs ───────────────────────────────────────────────────────

  static const _quickDeliveryProfile = DeliveryChargeProfile(
    deliveryTypeApplied: 'KM',
    baseDeliveryCharge: 0,
    deliveryChargePerKm: 0,
    fixedDeliveryCharge: 0,
    fixedDeliveryChargeForKm: 0,
    freeDeliveryThreshold: 0,
    freeDeliveryDays: 0,
  );

  static const _scheduledDeliveryProfile = DeliveryChargeProfile(
    deliveryTypeApplied: 'KM',
    baseDeliveryCharge: 10,
    deliveryChargePerKm: 3,
    fixedDeliveryCharge: 20,
    fixedDeliveryChargeForKm: 12,
    freeDeliveryThreshold: 999,
    freeDeliveryDays: 0,
  );

  static const _deliveryConfig = WarehouseDeliveryConfig(
    scheduled: _scheduledDeliveryProfile,
    quick: _quickDeliveryProfile,
  );

  static const _quickDeliveryBoyProfile = DeliveryBoyChargeProfile(
    baseDeliveryCharge: 0,
    deliveryChargePerKm: 0,
    fixedDeliveryCharge: 0,
    fixedDeliveryChargeForKm: 0,
    deliveryCharge: 0,
    estimatedDeliveryBoyPayout: 0,
  );

  static const _scheduledDeliveryBoyProfile = DeliveryBoyChargeProfile(
    baseDeliveryCharge: 10,
    deliveryChargePerKm: 2,
    fixedDeliveryCharge: 20,
    fixedDeliveryChargeForKm: 10,
    deliveryCharge: 20,
    estimatedDeliveryBoyPayout: 18,
  );

  static const _deliveryBoyConfig = WarehouseDeliveryBoyConfig(
    scheduled: _scheduledDeliveryBoyProfile,
    quick: _quickDeliveryBoyProfile,
  );

  static const _taxConfig = WarehouseTaxConfig(
    gstPercentage: 5,
    handlingCharge: 10,
    paymentGatewayChargePercentage: 2,
    platformCharge: 5,
  );

  // ── Warehouses ─────────────────────────────────────────────────────────────

  static final List<Warehouse> warehouses = [
    _w(
      id: whPurnia,
      name: 'Purnia Hub',
      latitude: 25.7771,
      longitude: 87.4753,
      scheduledDeliveryRadius: 5000,
      quickdeliveryRadiusKm: 570,
    ),
  ];

  // ── Lookup tables ──────────────────────────────────────────────────────────

  // Weight in grams per shoe UK size (heavier sole for larger sizes)
  static const Map<String, double> _shoeWeightBySize = {
    '6': 460,
    '7': 480,
    '8': 500,
    '9': 522,
    '10': 546,
    '11': 572,
  };

  // Weight in grams per jean waist size (more fabric for larger waists)
  static const Map<String, double> _jeanWeightBySize = {
    '28': 560,
    '30': 585,
    '32': 610,
    '34': 635,
    '36': 662,
    '38': 690,
  };

  // Colour-specific image per shoe colour
  static const Map<String, String> _shoeImageByColor = {
    'Black':
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&w=400&q=75',
    'White':
        'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?auto=format&w=400&q=75',
    'Navy Blue':
        'https://images.unsplash.com/photo-1608231387042-66d1773070a5?auto=format&w=400&q=75',
    'Brown':
        'https://images.unsplash.com/photo-1614252235316-8c857196f400?auto=format&w=400&q=75',
  };

  // Colour-specific image per jean colour
  static const Map<String, String> _jeanImageByColor = {
    'Light Blue':
        'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&w=400&q=75',
    'Dark Blue':
        'https://images.unsplash.com/photo-1598554747436-c9293d6a588f?auto=format&w=400&q=75',
    'Grey':
        'https://images.unsplash.com/photo-1604176424472-17cd740f2f8c?auto=format&w=400&q=75',
    'Black':
        'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?auto=format&w=400&q=75',
  };

  // ── Pack Variants ──────────────────────────────────────────────────────────

  // MOQ per shoe UK size — popular mid-sizes need lower minimums
  // id, color, size, price, mrp, stock, minStock, moq
  static final List<PackVariant> variants = [
    // SHOES — Black  (base ₹749; each size +₹30 price, +₹50 MRP)
    _sv('shoes_blk_6', 'Black', '6', 749, 1199, 120, 20, 10),
    _sv('shoes_blk_7', 'Black', '7', 779, 1249, 150, 25, 8),
    _sv('shoes_blk_8', 'Black', '8', 809, 1299, 200, 30, 6),
    _sv('shoes_wht_9', 'White', '9', 889, 1449, 140, 20, 6),
    _sv('shoes_wht_10', 'White', '10', 919, 1499, 80, 12, 8),
    _sv('shoes_wht_11', 'White', '11', 949, 1549, 40, 8, 12),

    // JEANS — Light Blue  (base ₹599; each size +₹30 price, +₹50 MRP)
    _jv('jeans_lbl_28', 'Light Blue', '28', 599, 999, 120, 18, 10),
    _jv('jeans_lbl_30', 'Light Blue', '30', 629, 1049, 150, 20, 8),
    _jv('jeans_lbl_32', 'Light Blue', '32', 659, 1099, 170, 25, 6),
    _jv('jeans_dbl_34', 'Dark Blue', '34', 749, 1249, 200, 30, 6),
    _jv('jeans_dbl_36', 'Dark Blue', '36', 789, 1299, 130, 20, 8),
    _jv('jeans_dbl_38', 'Dark Blue', '38', 829, 1349, 80, 12, 12),
  ];

  // ── Shoe variant builder ───────────────────────────────────────────────────

  static PackVariant _sv(
    String id,
    String color,
    String size,
    double price,
    double mrp,
    int stock,
    int minStock,
    int moq,
  ) =>
      PackVariant(
        id: id,
        productId: 'prod_shoes',
        sku: 'SHOE-${color.replaceAll(' ', '-').toUpperCase()}-$size',
        attributes: {'color': color, 'size': size},
        imageUrls: [_shoeImageByColor[color]!],
        price: price,
        mrp: mrp,
        weight: _shoeWeightBySize[size]!,
        weightUnit: 'g',
        pricingTiers: [
          PricingTier(minQty: moq, price: price),
          PricingTier(minQty: moq * 2, price: (price * 0.95).floorToDouble()),
          PricingTier(minQty: moq * 4, price: (price * 0.90).floorToDouble()),
        ],
        moq: moq,
        isActive: true,
        inventory: null,
        packSize: 1,
        stock: stock,
        minStockAlert: minStock,
        createdAt: _now,
        updatedAt: _now,
      );

  // ── Jean variant builder ───────────────────────────────────────────────────

  static PackVariant _jv(
    String id,
    String color,
    String size,
    double price,
    double mrp,
    int stock,
    int minStock,
    int moq,
  ) =>
      PackVariant(
        id: id,
        productId: 'prod_jeans',
        sku: 'JEAN-${color.replaceAll(' ', '-').toUpperCase()}-$size',
        attributes: {'color': color, 'size': size},
        imageUrls: [_jeanImageByColor[color]!],
        price: price,
        mrp: mrp,
        weight: _jeanWeightBySize[size]!,
        weightUnit: 'g',
        pricingTiers: [
          PricingTier(minQty: moq, price: price),
          PricingTier(minQty: moq * 2, price: (price * 0.95).floorToDouble()),
          PricingTier(minQty: moq * 4, price: (price * 0.90).floorToDouble()),
        ],
        moq: moq,
        isActive: true,
        inventory: null,
        packSize: 1,
        stock: stock,
        minStockAlert: minStock,
        createdAt: _now,
        updatedAt: _now,
      );

  // ── Variant lookups ────────────────────────────────────────────────────────

  static List<PackVariant> variantsFor(String productId) =>
      variants.where((v) => v.productId == productId).toList();

  static List<String> variantIdsFor(String productId) =>
      variantsFor(productId).map((v) => v.id).toList();

  // ── Products ───────────────────────────────────────────────────────────────

  static final List<ProductModel> products = [
    ProductModel(
      id: 'prod_shoes',
      name: "Men's Sports Running Shoes",
      sku: 'SHOES-SPT-001',
      categoryId: 'cat_fashion',
      subCategoryId: 'sub_footwear',
      unit: 'Pair',
      brandId: 'brand_stepup_footwear',
      brandName: 'StepUp Footwear',
      supplierId: 'supplier_stepup_001',
      description:
          "Durable and comfortable men's sports running shoes with breathable mesh upper "
          'and cushioned EVA sole for all-day support. Ideal for jogging, gym workouts, '
          'and everyday casual wear. Available in 4 colours and 6 UK sizes (6-11).',
      imageUrls: const [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&w=400&q=75',
        'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?auto=format&w=400&q=75',
        'https://images.unsplash.com/photo-1608231387042-66d1773070a5?auto=format&w=400&q=75',
        'https://images.unsplash.com/photo-1614252235316-8c857196f400?auto=format&w=400&q=75',
      ],
      isActive: true,
      isStoryItem: false,
      gstRate: '12%',
      hsnCode: '6403',
      tags: const [
        'shoes',
        'footwear',
        'sports',
        'running',
        'men',
        'casual',
        'gym',
        'lace-up',
      ],
      specifications: const {
        'Upper Material': 'Breathable Mesh + Synthetic Overlay',
        'Sole Material': 'EVA Rubber (Anti-slip)',
        'Closure Type': 'Lace-Up',
        'Toe Shape': 'Round Toe',
        'Occasion': 'Sports, Gym, Casual',
        'Season': 'All Season',
        'Available Sizes (UK)': '6, 7, 8, 9, 10, 11',
        'Available Colours': 'Black, White, Navy Blue, Brown',
        'Care Instructions': 'Wipe with damp cloth; avoid machine wash',
        'Country of Origin': 'India',
        'Warranty': '3 months manufacturing defect warranty',
      },
      selectableOptions: const {
        'color': ['Black', 'White', 'Navy Blue', 'Brown'],
        'size': ['6', '7', '8', '9', '10', '11'],
      },
      variantIds: variantIdsFor('prod_shoes'),
      packVariants: const [],
      createdAt: _now,
      updatedAt: _now,
    ),
    ProductModel(
      id: 'prod_jeans',
      name: "Men's Classic Slim Fit Denim Jeans",
      sku: 'JEANS-SLM-001',
      categoryId: 'cat_fashion',
      subCategoryId: 'sub_bottomwear',
      unit: 'Piece',
      brandId: 'brand_denim_craft',
      brandName: 'Denim Craft',
      supplierId: 'supplier_denim_001',
      description:
          "Premium quality slim fit denim jeans for men, crafted from 98% cotton "
          'and 2% elastane for a comfortable stretch. Five-pocket design with zip fly '
          'and button closure. Suitable for casual and semi-formal occasions. '
          'Available in 4 washes and 6 waist sizes (28-38).',
      imageUrls: const [
        'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&w=400&q=75',
        'https://images.unsplash.com/photo-1598554747436-c9293d6a588f?auto=format&w=400&q=75',
        'https://images.unsplash.com/photo-1604176424472-17cd740f2f8c?auto=format&w=400&q=75',
        'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?auto=format&w=400&q=75',
      ],
      isActive: true,
      isStoryItem: false,
      gstRate: '5%',
      hsnCode: '6203',
      tags: const [
        'jeans',
        'denim',
        'pants',
        'bottomwear',
        'men',
        'slim-fit',
        'casual',
        'semi-formal',
      ],
      specifications: const {
        'Fabric Composition': '98% Cotton, 2% Elastane',
        'Fit Type': 'Slim Fit',
        'Rise': 'Mid Rise',
        'Closure Type': 'Zip Fly with Button',
        'Pocket Style': '5 Pocket (2 front, 2 back, 1 coin)',
        'Occasion': 'Casual, Semi-formal',
        'Available Waist Sizes (inches)': '28, 30, 32, 34, 36, 38',
        'Available Colours': 'Dark Blue, Black, Grey, Light Blue',
        'Wash Care': 'Machine wash cold; tumble dry low; do not bleach',
        'Country of Origin': 'India',
        'Warranty': '6 months stitching warranty',
      },
      selectableOptions: const {
        'color': ['Dark Blue', 'Black', 'Grey', 'Light Blue'],
        'size': ['28', '30', '32', '34', '36', '38'],
      },
      variantIds: variantIdsFor('prod_jeans'),
      packVariants: const [],
      createdAt: _now,
      updatedAt: _now,
    ),
  ];

  // ── Inventories ────────────────────────────────────────────────────────────

  static final List<Inventory> inventories = [
    for (final whEntry in _warehouseDeliveryTypes.entries)
      for (final variant in variants)
        _inventoryFor(variant.id, whEntry.key, deliveryTypes: whEntry.value),
  ];

  // ── Stock Alerts ───────────────────────────────────────────────────────────

  static final List<StockAlertModel> stockAlerts = [
    StockAlertModel(
      id: 'alert_shoes_blk8_001',
      userId: 'demo_user_001',
      productId: 'prod_shoes',
      productName: "Men's Sports Running Shoes - Black / Size 8",
      isNotified: false,
      createdAt: _now,
    ),
    StockAlertModel(
      id: 'alert_jeans_dbl32_001',
      userId: 'demo_user_002',
      productId: 'prod_jeans',
      productName: "Men's Classic Slim Fit Jeans - Dark Blue / Size 32",
      isNotified: false,
      createdAt: _now,
    ),
  ];

  // ── Helpers ────────────────────────────────────────────────────────────────

  static Inventory _inventoryFor(
    String variantId,
    String warehouseId, {
    List<DeliveryType> deliveryTypes = const [DeliveryType.scheduled],
  }) {
    final variant = variants.firstWhere((v) => v.id == variantId);
    return Inventory(
      id: '${warehouseId}_$variantId',
      warehouseId: warehouseId,
      variantId: variantId,
      stock: variant.stock,
      isAvailable: variant.stock > 0 && variant.isActive,
      minStockAlert: variant.minStockAlert,
      availableDeliveryTypes: deliveryTypes,
      subscriptionDeliveryTypes: const [],
      createdAt: _now,
      updatedAt: _now,
    );
  }

  static Warehouse _w({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    double quickdeliveryRadiusKm = 70,
    double scheduledDeliveryRadius = 5000,
    bool isActive = true,
  }) =>
      Warehouse(
        id: id,
        name: name,
        imageUrl: '',
        latitude: latitude,
        longitude: longitude,
        isActive: isActive,
        openingTime: '06:00',
        closingTime: '22:00',
        minimumOrderValue: 500,
        maximumOrderValue: 50000,
        maxItemsPerOrder: 200,
        autoAcceptOrders: true,
        orderAutoCancelTimeMinutes: 15,
        quickdeliveryRadiusKm: quickdeliveryRadiusKm,
        scheduledDeliveryRadius: scheduledDeliveryRadius,
        deliveryConfig: _deliveryConfig,
        deliveryBoyConfig: _deliveryBoyConfig,
        taxConfig: _taxConfig,
        createdAt: _now,
        updatedAt: _now,
      );
}
