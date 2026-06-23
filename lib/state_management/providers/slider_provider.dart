import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ag_mall/core/constants/app_status.dart';
import 'package:ag_mall/core/constants/collections.dart';
import 'package:ag_mall/models/slider_model.dart';

// सभी sliders लाने के लिए FutureProvider
final imageSliderProvider = FutureProvider<List<SliderModel>>((ref) async {
  try {
    final snapshot = await FirebaseFirestore.instance
        .collection(Collections.sliders)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => SliderModel.fromFirestore(doc)).toList();
  } catch (e) {
    if (kDebugMode == true) debugPrint('Error fetching sliders: $e');
    rethrow;
  }
});

// Active और Upcoming sliders के लिए Provider (expired filter करें)
final activeUpcomingSlidersProvider = Provider<List<SliderModel>>((ref) {
  final allSliders = ref.watch(imageSliderProvider);

  return allSliders.when(
    data: (sliders) {
      // Expired status वाले filter करें
      return sliders
          .where((slider) => slider.status != SliderStatus.expired)
          .toList();
    },
    loading: () => [],
    error: (error, stackTrace) {
      if (kDebugMode == true) debugPrint('Error: $error');
      return [];
    },
  );
});
