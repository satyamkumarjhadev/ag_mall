export 'package:sure_wholesaler/models/delivery_model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sure_wholesaler/generics/generic_firestore.dart';
import 'package:sure_wholesaler/models/delivery_model.dart';
import 'package:sure_wholesaler/models/inventory_model.dart';

class PackVariant implements FirestoreModel {
  /// Unique & deterministic
  /// e.g. "{productId}_pack_12"
  @override
  final String id;

  /// Back-reference to the parent product document
  final String productId;

  /// Number of base units in this pack (12, 24, etc.)
  final int packSize;

  /// Selling price PER PACK (source of truth)
  final double price;

  /// Optional MRP for strike-through display
  final double? mrp;

  /// Available stock in PACKS. Runtime-only and derived from inventory.
  final int stock;

  /// Low-stock alert threshold (in packs). Runtime-only and derived from inventory.
  final int minStockAlert;

  /// Optional expiry (useful for food / pharma)
  final String? expiryDate;

  /// Enable / disable this variant
  final bool isActive;

  /// Runtime inventory attached by the repository.
  final Inventory? inventory;

  PackVariant({
    required this.id,
    required this.productId,
    required this.packSize,
    required this.price,
    this.mrp,
    required this.stock,
    required this.minStockAlert,
    this.expiryDate,
    this.isActive = true,
    this.inventory,
  });

  factory PackVariant.placeholder(String productId) => PackVariant(
        id: '',
        productId: productId,
        packSize: 1,
        price: 0.0,
        stock: 0,
        minStockAlert: 0,
        isActive: false,
      );

  bool get isLowStock => stock <= minStockAlert;

  bool get isOutOfStock => stock <= 0;

  bool get hasDiscount => mrp != null && mrp! > price;

  double? get discountAmount => hasDiscount ? (mrp! - price) : null;

  double? get discountPercent =>
      hasDiscount ? ((mrp! - price) / mrp!) * 100 : null;

  List<DeliveryType> get availableDeliveryTypes =>
      inventory?.availableDeliveryTypes ?? const <DeliveryType>[];

  List<DeliveryType> get subscriptionDeliveryTypes =>
      inventory?.subscriptionDeliveryTypes ?? const <DeliveryType>[];

  Map<DeliveryType, DeliveryConfig> get deliveryConfig =>
      inventory?.deliveryConfig ?? const <DeliveryType, DeliveryConfig>{};

  bool supports(DeliveryType type) => availableDeliveryTypes.contains(type);

  bool supportsSubscriptionFor(DeliveryType type) =>
      subscriptionDeliveryTypes.contains(type);

  bool get isQuickAvailable => supports(DeliveryType.quick);

  bool get isScheduledAvailable => supports(DeliveryType.scheduled);

  bool get isSubscriptionAvailable => subscriptionDeliveryTypes.isNotEmpty;

  factory PackVariant.fromMap(Map<String, dynamic> map, {String? productId}) {
    return PackVariant(
      id: map['id'] as String? ?? '',
      productId: productId ?? map['productId'] as String? ?? '',
      packSize: (map['packSize'] as num).toInt(),
      price: (map['price'] as num).toDouble(),
      mrp: (map['mrp'] as num?)?.toDouble(),
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      minStockAlert: (map['minStockAlert'] as num?)?.toInt() ?? 0,
      expiryDate: map['expiryDate'] as String?,
      isActive: map['isActive'] ?? true,
    );
  }

  factory PackVariant.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    return PackVariant.fromMap(
      doc.data()!,
      productId: doc.data()!['productId'] as String? ?? '',
    ).copyWith(id: doc.id);
  }

  /// Full in-memory map including runtime stock fields.
  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'packSize': packSize,
      'price': price,
      if (mrp != null) 'mrp': mrp,
      'stock': stock,
      'minStockAlert': minStockAlert,
      if (expiryDate != null) 'expiryDate': expiryDate,
      'isActive': isActive,
    };
  }

  /// Serialize for the top-level variants collection in Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'packSize': packSize,
      'price': price,
      if (mrp != null) 'mrp': mrp,
      if (expiryDate != null) 'expiryDate': expiryDate,
      'isActive': isActive,
    };
  }

  PackVariant withInventoryData(Inventory? inventory) {
    return copyWith(
      inventory: inventory,
      stock: inventory?.stock ?? stock,
      minStockAlert: inventory?.minStockAlert ?? minStockAlert,
    );
  }

  PackVariant copyWith({
    String? id,
    String? productId,
    int? packSize,
    double? price,
    double? mrp,
    int? stock,
    int? minStockAlert,
    String? expiryDate,
    bool? isActive,
    Inventory? inventory,
  }) {
    return PackVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      packSize: packSize ?? this.packSize,
      price: price ?? this.price,
      mrp: mrp ?? this.mrp,
      stock: stock ?? this.stock,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      inventory: inventory ?? this.inventory,
    );
  }

  @override
  String toString() {
    return 'PackVariant(id: $id, productId: $productId, packSize: $packSize, price: $price, mrp: $mrp, stock: $stock, minStockAlert: $minStockAlert, expiryDate: $expiryDate, isActive: $isActive, inventory: $inventory)';
  }
}
