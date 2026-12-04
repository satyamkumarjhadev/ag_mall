import 'package:cloud_firestore/cloud_firestore.dart';

class OrderSettingsModel {
  final bool isCodChargeEnabled;
  final double codChargeAmount;
  final double platformCharge;
  final double taxPercentage;
  final bool isGstEnabled;
  final double gstPercentage;
  final int returnWindowDays;
  final int brandSupportDays;
  final String defaultReturnPolicy;
  
  // New fields from settings/general
  final double flatDeliveryCharge;
  final double handlingCharge;
  final double minOrderForFreeDelivery;
  final double platformFee;
  final String storeEmail;
  final String supportPhone;
  final String storeName;

  OrderSettingsModel({
    required this.isCodChargeEnabled,
    required this.codChargeAmount,
    required this.platformCharge,
    required this.taxPercentage,
    required this.isGstEnabled,
    required this.gstPercentage,
    required this.returnWindowDays,
    required this.brandSupportDays,
    required this.defaultReturnPolicy,
    this.flatDeliveryCharge = 0.0,
    this.handlingCharge = 0.0,
    this.minOrderForFreeDelivery = 0.0,
    this.platformFee = 0.0,
    this.storeEmail = '',
    this.supportPhone = '',
    this.storeName = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'isCodChargeEnabled': isCodChargeEnabled,
      'codChargeAmount': codChargeAmount,
      'platformCharge': platformCharge,
      'taxPercentage': taxPercentage,
      'isGstEnabled': isGstEnabled,
      'gstPercentage': gstPercentage,
      'returnWindowDays': returnWindowDays,
      'brandSupportDays': brandSupportDays,
      'defaultReturnPolicy': defaultReturnPolicy,
      'flatDeliveryCharge': flatDeliveryCharge,
      'handlingCharge': handlingCharge,
      'minOrderForFreeDelivery': minOrderForFreeDelivery,
      'platformFee': platformFee,
      'storeEmail': storeEmail,
      'supportPhone': supportPhone,
      'storeName': storeName,
    };
  }

  factory OrderSettingsModel.fromMap(Map<String, dynamic> map) {
    return OrderSettingsModel(
      isCodChargeEnabled: map['isCodChargeEnabled'] as bool? ?? map['allowCod'] as bool? ?? false,
      codChargeAmount: (map['codChargeAmount'] as num? ?? 0.0).toDouble(),
      platformCharge: (map['platformCharge'] as num? ?? map['platformFee'] as num? ?? 0.0).toDouble(),
      taxPercentage: (map['taxPercentage'] as num? ?? map['taxRate'] as num? ?? 0.0).toDouble(),
      isGstEnabled: map['isGstEnabled'] as bool? ?? true,
      gstPercentage: (map['gstPercentage'] as num? ?? 0.0).toDouble(),
      returnWindowDays: (map['returnWindowDays'] as num? ?? 5).toInt(),
      brandSupportDays: (map['brandSupportDays'] as num? ?? 5).toInt(),
      defaultReturnPolicy: map['defaultReturnPolicy'] as String? ?? 'no_return',
      flatDeliveryCharge: (map['flatDeliveryCharge'] as num? ?? 0.0).toDouble(),
      handlingCharge: (map['handlingCharge'] as num? ?? 0.0).toDouble(),
      minOrderForFreeDelivery: (map['minOrderForFreeDelivery'] as num? ?? 0.0).toDouble(),
      platformFee: (map['platformFee'] as num? ?? 0.0).toDouble(),
      storeEmail: map['storeEmail'] as String? ?? '',
      supportPhone: map['supportPhone'] as String? ?? '',
      storeName: map['storeName'] as String? ?? '',
    );
  }

  factory OrderSettingsModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return OrderSettingsModel.fromMap(doc.data() ?? {});
  }

  static OrderSettingsModel defaultSettings() {
    return OrderSettingsModel(
      isCodChargeEnabled: false,
      codChargeAmount: 0.0,
      platformCharge: 0.0,
      taxPercentage: 0.0,
      isGstEnabled: true,
      gstPercentage: 0.0,
      returnWindowDays: 5,
      brandSupportDays: 5,
      defaultReturnPolicy: 'no_return',
      flatDeliveryCharge: 0.0,
      handlingCharge: 0.0,
      minOrderForFreeDelivery: 0.0,
      platformFee: 0.0,
      storeEmail: '',
      supportPhone: '',
      storeName: '',
    );
  }
}
