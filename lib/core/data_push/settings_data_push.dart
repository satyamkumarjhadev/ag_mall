import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class SettingsDataPush {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'ag-mall',
  );

  Future<void> seedOrderSettings() async {
    try {
      final settings = {
        'isCodChargeEnabled': true,
        'codChargeAmount': 30.0, // Updated to ₹30
        'platformCharge': 10.0,   // Match user screenshot
        'taxPercentage': 0.0,
        'gstPercentage': 5.0,    
        'pointsPerRupee': 0.5,   // Match user screenshot
        'returnWindowDays': 0,   // Since No Return
        'brandSupportDays': 5,   // 5 Day Brand Support
        'defaultReturnPolicy': 'no_return',
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('admin').doc('order_settings').set(settings, SetOptions(merge: true));
      debugPrint('✅ Order Settings Seeded Successfully');
    } catch (e) {
      debugPrint('❌ Error seeding order settings: $e');
      rethrow;
    }
  }
}
