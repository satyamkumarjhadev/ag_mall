import 'package:ag_mall/core/constants/collections.dart';
import 'package:ag_mall/generics/generic_firestore.dart';
import 'package:ag_mall/models/flash_sale_model.dart';

class FlashSaleService {
  final FirestoreRepository<FlashSaleModel> _repo = FirestoreRepository(
    collectionPath: Collections.flashSales,
    fromFirestore: FlashSaleModel.fromFirestore,
  );

  Stream<List<FlashSaleModel>> streamActiveFlashSales() =>
      _repo.streamQuery((q) => q.where('isActive', isEqualTo: true));
}
