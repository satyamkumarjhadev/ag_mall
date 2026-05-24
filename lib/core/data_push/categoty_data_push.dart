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

        /// 2 — DAIRY, BREAD & EGGS
        CategoryModel(
          docId: 'cat_dairy',
          id: 'dairy',
          name: 'Dairy & Eggs',
          description: 'Milk, curd, butter, paneer & eggs',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=400',
          sortOrder: 2,
          productCount: _categoryCount('cat_dairy'),
          parentId: null,
          parentName: null,
          isStoryItem: true,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_milk',
              id: 'milk',
              name: 'Milk & Cream',
              description: 'Full fat, toned & skimmed milk',
              parentId: 'cat_dairy',
              parentName: 'Dairy & Eggs',
              sortOrder: 1,
              imageUrl:
                  'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=300',
            ),
            _sub(
              docId: 'sub_eggs',
              id: 'eggs',
              name: 'Eggs',
              description: 'Farm-fresh white & brown eggs',
              parentId: 'cat_dairy',
              parentName: 'Dairy & Eggs',
              sortOrder: 2,
              imageUrl:
                  'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=300',
            ),
            _sub(
              docId: 'sub_curd',
              id: 'curd',
              name: 'Curd & Yogurt',
              description: 'Set curd, Greek yogurt & more',
              parentId: 'cat_dairy',
              parentName: 'Dairy & Eggs',
              sortOrder: 3,
            ),
            _sub(
              docId: 'sub_butter',
              id: 'butter',
              name: 'Butter & Cheese',
              description: 'Salted, unsalted butter and cheese',
              parentId: 'cat_dairy',
              parentName: 'Dairy & Eggs',
              sortOrder: 4,
            ),
            _sub(
              docId: 'sub_paneer',
              id: 'paneer',
              name: 'Paneer & Tofu',
              description: 'Fresh paneer and tofu blocks',
              parentId: 'cat_dairy',
              parentName: 'Dairy & Eggs',
              sortOrder: 5,
            ),
          ],
        ),

        /// 3 — GROCERY & KITCHEN
        CategoryModel(
          docId: 'cat_grocery',
          id: 'grocery',
          name: 'Grocery & Kitchen',
          description: 'Atta, rice, dal, oils, masalas & cereals',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400',
          sortOrder: 3,
          productCount: _categoryCount('cat_grocery'),
          parentId: null,
          parentName: null,
          isStoryItem: true,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_atta',
              id: 'atta',
              name: 'Atta, Rice & Dal',
              description: 'Whole wheat, basmati, pulses',
              parentId: 'cat_grocery',
              parentName: 'Grocery & Kitchen',
              sortOrder: 1,
              imageUrl:
                  'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=300',
            ),
            _sub(
              docId: 'sub_masalas',
              id: 'masalas',
              name: 'Masalas & Spices',
              description: 'Whole & ground spices, blended masalas',
              parentId: 'cat_grocery',
              parentName: 'Grocery & Kitchen',
              sortOrder: 2,
              imageUrl:
                  'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=300',
            ),
            _sub(
              docId: 'sub_oils',
              id: 'oils',
              name: 'Oils & Ghee',
              description: 'Refined oil, mustard oil, pure ghee',
              parentId: 'cat_grocery',
              parentName: 'Grocery & Kitchen',
              sortOrder: 3,
              imageUrl:
                  'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=300',
            ),
            _sub(
              docId: 'sub_cereals',
              id: 'cereals',
              name: 'Cereals & Breakfast',
              description: 'Oats, cornflakes, muesli',
              parentId: 'cat_grocery',
              parentName: 'Grocery & Kitchen',
              sortOrder: 4,
            ),
            _sub(
              docId: 'sub_sugar_salt',
              id: 'sugar_salt',
              name: 'Sugar, Salt & More',
              description: 'Sugar, salt, vinegar, sauces',
              parentId: 'cat_grocery',
              parentName: 'Grocery & Kitchen',
              sortOrder: 5,
            ),
          ],
        ),

        /// 4 — SNACKS & DRINKS
        CategoryModel(
          docId: 'cat_snacks',
          id: 'snacks',
          name: 'Snacks & Drinks',
          description: 'Chips, juices, cold drinks, ice cream & chocolates',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1548946526-f69e2424cf45?w=400',
          sortOrder: 4,
          productCount: _categoryCount('cat_snacks'),
          parentId: null,
          parentName: null,
          isStoryItem: true,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_cold_drinks',
              id: 'cold_drinks',
              name: 'Cold Drinks',
              description: 'Colas, sodas & flavoured drinks',
              parentId: 'cat_snacks',
              parentName: 'Snacks & Drinks',
              sortOrder: 1,
              imageUrl:
                  'https://images.unsplash.com/photo-1581636625402-29b2a704ef13?w=300',
            ),
            _sub(
              docId: 'sub_juices',
              id: 'juices',
              name: 'Juices & Nectars',
              description: 'Fruit juices, nectars & drinks',
              parentId: 'cat_snacks',
              parentName: 'Snacks & Drinks',
              sortOrder: 2,
            ),
            _sub(
              docId: 'sub_ice_cream',
              id: 'ice_cream',
              name: 'Ice Cream & Frozen',
              description: 'Ice creams, kulfi & frozen desserts',
              parentId: 'cat_snacks',
              parentName: 'Snacks & Drinks',
              sortOrder: 3,
            ),
            _sub(
              docId: 'sub_chips',
              id: 'chips',
              name: 'Chips & Namkeens',
              description: 'Potato chips, bhujia, popcorn',
              parentId: 'cat_snacks',
              parentName: 'Snacks & Drinks',
              sortOrder: 4,
              imageUrl:
                  'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=300',
            ),
            _sub(
              docId: 'sub_chocolates',
              id: 'chocolates',
              name: 'Chocolates & Candies',
              description: 'Dark, milk chocolate bars & candies',
              parentId: 'cat_snacks',
              parentName: 'Snacks & Drinks',
              sortOrder: 5,
              imageUrl:
                  'https://images.unsplash.com/photo-1511381939415-e44015466834?w=300',
            ),
          ],
        ),

        /// 5 — BAKERY & BISCUITS
        CategoryModel(
          docId: 'cat_bakery',
          id: 'bakery',
          name: 'Bakery & Biscuits',
          description: 'Bread, biscuits, cakes, spreads & dry fruits',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400',
          sortOrder: 5,
          productCount: _categoryCount('cat_bakery'),
          parentId: null,
          parentName: null,
          isStoryItem: true,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_bread',
              id: 'bread',
              name: 'Bread & Pav',
              description: 'White, brown & multigrain bread',
              parentId: 'cat_bakery',
              parentName: 'Bakery & Biscuits',
              sortOrder: 1,
              imageUrl:
                  'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=300',
            ),
            _sub(
              docId: 'sub_biscuits',
              id: 'biscuits',
              name: 'Biscuits & Cookies',
              description: 'Cream, digestive & glucose biscuits',
              parentId: 'cat_bakery',
              parentName: 'Bakery & Biscuits',
              sortOrder: 2,
              imageUrl:
                  'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=300',
            ),
            _sub(
              docId: 'sub_cakes',
              id: 'cakes',
              name: 'Cakes & Rusk',
              description: 'Packaged cakes, muffins & rusk',
              parentId: 'cat_bakery',
              parentName: 'Bakery & Biscuits',
              sortOrder: 3,
            ),
            _sub(
              docId: 'sub_spreads',
              id: 'spreads',
              name: 'Spreads & Dry Fruits',
              description: 'Peanut butter, jams, cashews, almonds',
              parentId: 'cat_bakery',
              parentName: 'Bakery & Biscuits',
              sortOrder: 4,
            ),
          ],
        ),

        /// 6 — MEAT & SEAFOOD
        CategoryModel(
          docId: 'cat_meat',
          id: 'meat',
          name: 'Meat & Seafood',
          description: 'Fresh chicken, fish, mutton & seafood',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?w=400',
          sortOrder: 6,
          productCount: _categoryCount('cat_meat'),
          parentId: null,
          parentName: null,
          isStoryItem: true,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_chicken',
              id: 'chicken',
              name: 'Chicken',
              description: 'Fresh whole, curry cut & boneless chicken',
              parentId: 'cat_meat',
              parentName: 'Meat & Seafood',
              sortOrder: 1,
              imageUrl:
                  'https://images.unsplash.com/photo-1587593810167-a84920ea0781?w=300',
            ),
            _sub(
              docId: 'sub_fish',
              id: 'fish',
              name: 'Fish & Prawns',
              description: 'Rohu, pomfret, tiger prawns',
              parentId: 'cat_meat',
              parentName: 'Meat & Seafood',
              sortOrder: 2,
              imageUrl:
                  'https://images.unsplash.com/photo-1534482421-64566f976cfa?w=300',
            ),
            _sub(
              docId: 'sub_mutton',
              id: 'mutton',
              name: 'Mutton & Pork',
              description: 'Fresh mutton curry cut & keema',
              parentId: 'cat_meat',
              parentName: 'Meat & Seafood',
              sortOrder: 3,
            ),
          ],
        ),

        /// 7 — PERSONAL CARE
        CategoryModel(
          docId: 'cat_personal',
          id: 'personal_care',
          name: 'Personal Care',
          description: 'Bath, oral, hair, skin & wellness',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1571781926291-c477ebfd024b?w=400',
          sortOrder: 7,
          productCount: _categoryCount('cat_personal'),
          parentId: null,
          parentName: null,
          isStoryItem: false,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_bath',
              id: 'bath',
              name: 'Bath & Body',
              description: 'Soaps, shower gels & body washes',
              parentId: 'cat_personal',
              parentName: 'Personal Care',
              sortOrder: 1,
            ),
            _sub(
              docId: 'sub_oral',
              id: 'oral',
              name: 'Oral Care',
              description: 'Toothpaste, toothbrush & mouthwash',
              parentId: 'cat_personal',
              parentName: 'Personal Care',
              sortOrder: 2,
            ),
            _sub(
              docId: 'sub_hair',
              id: 'hair',
              name: 'Hair Care',
              description: 'Shampoos, conditioners & oils',
              parentId: 'cat_personal',
              parentName: 'Personal Care',
              sortOrder: 3,
              imageUrl:
                  'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=300',
            ),
            _sub(
              docId: 'sub_skin',
              id: 'skin',
              name: 'Skin Care',
              description: 'Moisturisers, sunscreens & face wash',
              parentId: 'cat_personal',
              parentName: 'Personal Care',
              sortOrder: 4,
            ),
          ],
        ),

        /// 8 — HOUSEHOLD ESSENTIALS
        CategoryModel(
          docId: 'cat_household',
          id: 'household',
          name: 'Household',
          description: 'Cleaners, dishwash, fresheners & tissues',
          status: 'active',
          imageUrl:
              'https://images.unsplash.com/photo-1563453392212-326f5e854473?w=400',
          sortOrder: 8,
          productCount: _categoryCount('cat_household'),
          parentId: null,
          parentName: null,
          isStoryItem: false,
          createdAt: now,
          updatedAt: now,
          level: 0,
          children: [
            _sub(
              docId: 'sub_cleaners',
              id: 'cleaners',
              name: 'Floor & Surface Cleaners',
              description: 'Floor cleaners, disinfectants',
              parentId: 'cat_household',
              parentName: 'Household',
              sortOrder: 1,
            ),
            _sub(
              docId: 'sub_dishwash',
              id: 'dishwash',
              name: 'Dish Wash',
              description: 'Dishwash bars, gels & scrubs',
              parentId: 'cat_household',
              parentName: 'Household',
              sortOrder: 2,
            ),
            _sub(
              docId: 'sub_fresheners',
              id: 'fresheners',
              name: 'Air Fresheners',
              description: 'Room sprays, gels & car fresheners',
              parentId: 'cat_household',
              parentName: 'Household',
              sortOrder: 3,
            ),
            _sub(
              docId: 'sub_tissues',
              id: 'tissues',
              name: 'Tissues & Disposables',
              description: 'Tissue paper, kitchen towels, wipes',
              parentId: 'cat_household',
              parentName: 'Household',
              sortOrder: 4,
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
