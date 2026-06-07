import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:sure_wholesaler/core/constants/collections.dart';
import 'package:sure_wholesaler/models/brand_model.dart';

class BrandDataPush {
  final FirebaseFirestore _firestore;

  BrandDataPush({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // IDs must match _toBrandId() logic in CatalogSeedData
  final List<BrandModel> brands = [
    // ── Fresh Produce ──
    _b('brand_farmdirect', 'FarmDirect', 'Fresh farm produce supplier'),

    // ── Cereals & Breakfast ──
    _b('brand_kelloggs', 'Kellogg\'s', 'Corn flakes and breakfast cereals'),
    _b('brand_quaker', 'Quaker', 'Rolled oats for a healthy breakfast'),
    _b('brand_saffola', 'Saffola', 'Heart-healthy oils and breakfast foods'),
  ];

  static BrandModel _b(String id, String name, String description) =>
      BrandModel(
        id: id,
        name: name,
        description: description,
        isActive: true,
      );

  Future<void> pushBrands() async {
    await clearBrands();
    debugPrint('Pushing ${brands.length} brands...');

    const chunkSize = 400;
    for (var i = 0; i < brands.length; i += chunkSize) {
      final batch = _firestore.batch();
      final chunk = brands.sublist(
        i,
        (i + chunkSize > brands.length) ? brands.length : i + chunkSize,
      );
      for (final brand in chunk) {
        batch.set(
          _firestore.collection(Collections.brands).doc(brand.id),
          brand.toFirestore(),
        );
      }
      await batch.commit();
    }

    debugPrint('Brands pushed successfully (${brands.length})');
  }

  Future<void> clearBrands() async {
    debugPrint('Clearing brands...');
    final snapshot = await _firestore.collection(Collections.brands).get();
    if (snapshot.docs.isEmpty) return;

    const chunkSize = 400;
    for (var i = 0; i < snapshot.docs.length; i += chunkSize) {
      final batch = _firestore.batch();
      final end = (i + chunkSize > snapshot.docs.length)
          ? snapshot.docs.length
          : i + chunkSize;
      for (final doc in snapshot.docs.sublist(i, end)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    debugPrint('Brands cleared');
  }
}
