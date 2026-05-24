import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:sure_wholesaler/core/constants/collections.dart';
import 'package:sure_wholesaler/models/brand_model.dart';

class BrandDataPush {
  final FirebaseFirestore _firestore;

  BrandDataPush({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final List<BrandModel> brands = [
    BrandModel(
      id: "brand_fresh_farms",
      name: "Fresh Farms",
      logoUrl:
          "https://images.unsplash.com/photo-1542838132-92c53300491e?w=200",
      description: "Pure and organic farm-fresh produce.",
    ),
    BrandModel(
      id: "brand_amul",
      name: "Amul",
      logoUrl:
          "https://images.unsplash.com/photo-1563636619-e9143da7973b?w=200",
      description: "The Taste of India. Milk, butter, cheese, and more.",
    ),
    BrandModel(
      id: "brand_mother_dairy",
      name: "Mother Dairy",
      logoUrl:
          "https://images.unsplash.com/photo-1550583724-b2692b85b150?w=200",
      description: "High-quality milk and milk products.",
    ),
    BrandModel(
      id: "brand_aashirvaad",
      name: "Aashirvaad",
      logoUrl:
          "https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=200",
      description: "Pure and authentic Indian food ingredients.",
    ),
    BrandModel(
      id: "brand_fortune",
      name: "Fortune",
      logoUrl:
          "https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=200",
      description: "Leading brand in edible oils, pulses, and rice.",
    ),
    BrandModel(
      id: "brand_mdh",
      name: "MDH",
      logoUrl:
          "https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=200",
      description: "Authentic Indian spices since 1919.",
    ),
    BrandModel(
      id: "brand_coca_cola",
      name: "Coca-Cola",
      logoUrl:
          "https://images.unsplash.com/photo-1554866585-cd94860890b7?w=200",
      description: "The original and refreshing beverage.",
    ),
    BrandModel(
      id: "brand_hul",
      name: "HUL",
      logoUrl:
          "https://images.unsplash.com/photo-1571781926291-c408f3ac2fd4?w=200",
      description: "Home and personal care essentials.",
    ),
    BrandModel(
      id: "brand_licious",
      name: "Licious",
      logoUrl:
          "https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=200",
      description: "Freshly cleaned and packed meat and seafood.",
    ),
    BrandModel(
      id: "brand_tata",
      name: "Tata",
      logoUrl:
          "https://images.unsplash.com/photo-1609167830220-7164aa360951?w=200",
      description:
          "Pure salt and premium grocery items from the house of Tata.",
    ),
  ];

  /// Pushes all brand data to Firestore after clearing existing brands.
  Future<void> pushBrands() async {
    await clearBrands();
    debugPrint('Pushing brands...');

    final batch = _firestore.batch();
    for (final brand in brands) {
      final docRef = _firestore.collection(Collections.brands).doc(brand.id);
      batch.set(docRef, brand.toFirestore());
    }

    await batch.commit();
    debugPrint('Brands pushed successfully');
  }

  /// Wipes all documents in the brands collection.
  Future<void> clearBrands() async {
    debugPrint('Clearing brands collection...');
    final snapshot = await _firestore.collection(Collections.brands).get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    debugPrint('Brands cleared');
  }
}
