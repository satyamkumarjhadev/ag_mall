import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ag_mall/models/admin_settings_model.dart';

final adminSettingsProvider = FutureProvider<OrderSettingsModel>((ref) async {
  try {
    final doc = await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'ag-mall',
    ).collection('settings').doc('general').get();

    if (!doc.exists) {
      return OrderSettingsModel.defaultSettings();
    }

    return OrderSettingsModel.fromFirestore(doc);
  } catch (e) {
    return OrderSettingsModel.defaultSettings();
  }
});
