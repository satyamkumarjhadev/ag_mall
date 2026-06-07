import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:sure_wholesaler/core/constants/collections.dart';
import 'package:sure_wholesaler/core/data_push/catalog_seed_data.dart';
import 'package:sure_wholesaler/models/category_model.dart';

class CategoryDataPush {
  final now = DateTime.now();

  int _categoryCount(String categoryDocId) {
    return CatalogSeedData.products
        .where((p) => p.categoryId == categoryDocId)
        .length;
  }

  int _subcategoryCount(String subCategoryDocId) {
    return CatalogSeedData.products
        .where((p) => p.subCategoryId == subCategoryDocId)
        .length;
  }

  CategoryModel _sub({
    required String docId,
    required String id,
    required String name,
    required String description,
    required String parentId,
    required String parentName,
    required int sortOrder,
    String imageUrl = '',
  }) =>
      CategoryModel(
        docId: docId,
        id: id,
        name: name,
        description: description,
        status: 'active',
        imageUrl: imageUrl,
        sortOrder: sortOrder,
        productCount: _subcategoryCount(docId),
        parentId: parentId,
        parentName: parentName,
        isStoryItem: false,
        createdAt: now,
        updatedAt: now,
        level: 1,
      );

  List<CategoryModel> get categories => [
        /// 1 — FRESH VEGETABLES & FRUITS
        CategoryModel(
          docId: 'cat_fresh',
          id: 'fresh',
          name: 'Fresh Produce',
          description: 'Farm-fresh vegetables, fruits & herbs',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1557844352-761f2565b576?w=400',
          sortOrder: 1,
          productCount: _categoryCount('cat_fresh'),
          parentId: null,
          parentName: null,
          isStoryItem: true,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_fresh_veg',
              id: 'fresh_veg',
              name: 'Fresh Vegetables',
              description: 'Garden-fresh daily veggies',
              parentId: 'cat_fresh',
              parentName: 'Fresh Produce',
              sortOrder: 1,
              imageUrl:
                  'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=300',
            ),
            _sub(
              docId: 'sub_fresh_fruits',
              id: 'fresh_fruits',
              name: 'Fresh Fruits',
              description: 'Seasonal and exotic fruits',
              parentId: 'cat_fresh',
              parentName: 'Fresh Produce',
              sortOrder: 2,
              imageUrl:
                  'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=300',
            ),
            _sub(
              docId: 'sub_herbs',
              id: 'herbs',
              name: 'Herbs & Greens',
              description: 'Fresh coriander, mint, spinach & more',
              parentId: 'cat_fresh',
              parentName: 'Fresh Produce',
              sortOrder: 3,
              imageUrl:
                  'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=300',
            ),
          ],
        ),
 
      ];

  Future<void> pushCategories() async {
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();

    await clearCategories();
    debugPrint('Pushing categories...');

    for (final category in categories) {
      if (category.docId.isEmpty) continue;

      final docRef =
          firestore.collection(Collections.categories).doc(category.docId);
      batch.set(docRef, {
        ...category.toFirestore(),
        'createdAt': Timestamp.fromDate(category.createdAt ?? now),
        'updatedAt': Timestamp.fromDate(category.updatedAt ?? now),
      });

      if (category.children != null) {
        for (final child in category.children!) {
          if (child.docId.isEmpty) continue;

          final childRef =
              firestore.collection(Collections.categories).doc(child.docId);
          batch.set(childRef, {
            ...child.toFirestore(),
            'createdAt': Timestamp.fromDate(child.createdAt ?? now),
            'updatedAt': Timestamp.fromDate(child.updatedAt ?? now),
          });
        }
      }
    }

    await batch.commit();
    debugPrint('Categories pushed successfully');
  }

  Future<void> clearCategories() async {
    final firestore = FirebaseFirestore.instance;
    final snap = await firestore.collection(Collections.categories).get();

    const chunkSize = 400;
    for (var i = 0; i < snap.docs.length; i += chunkSize) {
      final batch = firestore.batch();
      final end =
          (i + chunkSize > snap.docs.length) ? snap.docs.length : i + chunkSize;
      for (final doc in snap.docs.sublist(i, end)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    debugPrint('Categories cleared');
  }
}
