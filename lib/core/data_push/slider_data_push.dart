import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sure_wholesaler/core/constants/collections.dart';
import 'package:sure_wholesaler/models/slider_model.dart';

class SliderDataPush {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Generate initial wallet transactions
  List<SliderModel> _generateInitialData(String uid) {
    return [
      SliderModel(
        id: _firestore.collection(Collections.sliders).doc().id,
        title: 'Fresh Vegetables',
        imageUrl:
            'https://img.freepik.com/free-photo/healthy-vegetables-wooden-table_23-2148857808.jpg',
        category: ['Vegetables'],
        clicks: 0,
        status: 'active',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      SliderModel(
        id: _firestore.collection(Collections.sliders).doc().id,
        title: 'Organic Fruits',
        imageUrl:
            'https://img.freepik.com/free-photo/assortment-exotic-fruits_23-2148857813.jpg',
        category: ['Fruits'],
        clicks: 0,
        status: 'active',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      SliderModel(
        id: _firestore.collection(Collections.sliders).doc().id,
        title: 'Dairy Products',
        imageUrl:
            'https://img.freepik.com/free-photo/milk-glass-bottle-wooden-table_23-2148857820.jpg',
        category: ['Dairy'],
        clicks: 0,
        status: 'active',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      // Add more sliders as needed
    ];
  }

  /// Push slider data to Firestore
  Future<void> pushData() async {
    await clearData();
    debugPrint('Pushing slider data...');

    final batch = _firestore.batch();
    final sliders = _generateInitialData(_auth.currentUser?.uid ?? '');

    for (final slider in sliders) {
      batch.set(
        _firestore.collection(Collections.sliders).doc(slider.id),
        slider.toFirestore(),
      );
    }

    await batch.commit();
    debugPrint('Slider data pushed successfully');
  }

  /// Clear all slider data from Firestore
  Future<void> clearData() async {
    debugPrint('Clearing slider data...');

    final snapshot = await _firestore.collection(Collections.sliders).get();
    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
    debugPrint('Slider data cleared successfully');
  }
}
