import 'package:sure_wholesaler/models/cart_model.dart';
import 'package:sure_wholesaler/models/inventory_model.dart';
import 'package:sure_wholesaler/models/pack_variant_model.dart';
import 'package:sure_wholesaler/models/product_model.dart';
import 'package:sure_wholesaler/models/stock_alert_model.dart';
import 'package:sure_wholesaler/models/warehouse_model.dart';

// ---------------------------------------------------------------------------
// CatalogSeedData  —  complete grocery catalog aligned with new Swiggy-style UI
//
// Category → Subcategory → Product mapping:
//   cat_fresh       → sub_fresh_veg, sub_fresh_fruits, sub_herbs, sub_exotic
//   cat_dairy       → sub_milk, sub_eggs, sub_curd, sub_butter, sub_paneer
//   cat_grocery     → sub_atta, sub_masalas, sub_oils, sub_cereals, sub_sugar_salt, sub_dry_fruits
//   cat_snacks      → sub_cold_drinks, sub_juices, sub_ice_cream, sub_chips, sub_chocolates, sub_biscuits
//   cat_bakery      → sub_bread, sub_cakes, sub_spreads, sub_mithai
//   cat_meat        → sub_chicken, sub_fish, sub_mutton
//   cat_personal    → sub_bath, sub_oral, sub_hair, sub_skin
//   cat_household   → sub_cleaners, sub_dishwash, sub_fresheners, sub_tissues
// ---------------------------------------------------------------------------

class CatalogSeedData {
  CatalogSeedData._();

  static final DateTime _now = DateTime.now();
  static DateTime get now => _now;

  // ── Warehouse IDs ──────────────────────────────────────────────────────────
  static const String whDelhiNorth = 'wh_delhi_north';
  static const String whDelhiSouth = 'wh_delhi_south';
  static const String whMumbaiWest = 'wh_mumbai_west';
  static const String whMumbaiEast = 'wh_mumbai_east';
  static const String whBangalore = 'wh_bangalore';
  static const String whHyderabad = 'wh_hyderabad';
  static const String whChennai = 'wh_chennai';
  static const String whPune = 'wh_pune';
  static const String whKolkata = 'wh_kolkata';
  static const String whAhmedabad = 'wh_ahmedabad';
  static const String whPatna = 'wh_patna';
  static const String whPurnia = 'wh_purnia';

  // Only scheduled delivery type
  static const _scheduledOnlyDelivery = [DeliveryType.scheduled];

  // Only one warehouse, Purnia Hub, with scheduled delivery
  static const Map<String, List<DeliveryType>> _warehouseDeliveryTypes = {
    whPurnia: _scheduledOnlyDelivery,
  };

  // ── Shared configs ─────────────────────────────────────────────────────────
  static const _quickDeliveryProfile = DeliveryChargeProfile(
    deliveryTypeApplied: 'KM',
    baseDeliveryCharge: 0,
    deliveryChargePerKm: 0,
    fixedDeliveryCharge: 0,
    fixedDeliveryChargeForKm: 0,
    freeDeliveryThreshold: 0,
    freeDeliveryDays: 0,
  );

  static const _scheduledDeliveryProfile = DeliveryChargeProfile(
    deliveryTypeApplied: 'KM',
    baseDeliveryCharge: 10,
    deliveryChargePerKm: 3,
    fixedDeliveryCharge: 20,
    fixedDeliveryChargeForKm: 12,
    freeDeliveryThreshold: 499,
    freeDeliveryDays: 0,
  );

  static const _deliveryConfig = WarehouseDeliveryConfig(
    scheduled: _scheduledDeliveryProfile,
    quick: _quickDeliveryProfile,
  );

  static const _quickDeliveryBoyProfile = DeliveryBoyChargeProfile(
    baseDeliveryCharge: 0,
    deliveryChargePerKm: 0,
    fixedDeliveryCharge: 0,
    fixedDeliveryChargeForKm: 0,
    deliveryCharge: 0,
    estimatedDeliveryBoyPayout: 0,
  );

  static const _scheduledDeliveryBoyProfile = DeliveryBoyChargeProfile(
    baseDeliveryCharge: 10,
    deliveryChargePerKm: 2,
    fixedDeliveryCharge: 20,
    fixedDeliveryChargeForKm: 10,
    deliveryCharge: 20,
    estimatedDeliveryBoyPayout: 18,
  );

  static const _deliveryBoyConfig = WarehouseDeliveryBoyConfig(
    scheduled: _scheduledDeliveryBoyProfile,
    quick: _quickDeliveryBoyProfile,
  );

  static const _taxConfig = WarehouseTaxConfig(
    gstPercentage: 5,
    handlingCharge: 10,
    paymentGatewayChargePercentage: 2,
    platformCharge: 5,
  );

  // ── Warehouses ─────────────────────────────────────────────────────────────
  static final List<Warehouse> warehouses = [
    // Only one warehouse: Purnia Hub
    _w(
      id: whPurnia,
      name: 'Purnia Hub',
      latitude: 25.7771,
      longitude: 87.4753,
      scheduledDeliveryRadius: 50, // Set a reasonable radius
      quickdeliveryRadiusKm: 0, // No quick delivery
    ),
    // All other warehouses are removed to keep only one.
  ];

  // ── Pack Variants ──────────────────────────────────────────────────────────
  static final List<PackVariant> variants = [
    // ── FRESH VEGETABLES ──
    _v('veg_tomato_v1', 'veg_tomato', 1, 25, 30, 200, 30),
    _v('veg_tomato_v2', 'veg_tomato', 5, 110, 130, 80, 15),
    _v('veg_onion_v1', 'veg_onion', 1, 20, 25, 250, 30),
    _v('veg_onion_v2', 'veg_onion', 5, 90, 110, 80, 15),
    _v('veg_potato_v1', 'veg_potato', 1, 22, 28, 200, 30),
    _v('veg_potato_v2', 'veg_potato', 5, 100, 120, 80, 15),
    _v('veg_capsicum_v1', 'veg_capsicum', 1, 35, 42, 150, 20),
    _v('veg_capsicum_v2', 'veg_capsicum', 3, 95, 115, 60, 10),
    _v('veg_carrot_v1', 'veg_carrot', 1, 30, 35, 150, 20),
    _v('veg_carrot_v2', 'veg_carrot', 5, 130, 155, 60, 10),
    _v('veg_cucumber_v1', 'veg_cucumber', 1, 15, 20, 180, 25),
    _v('veg_spinach_v1', 'veg_spinach', 1, 18, 22, 160, 25),
    _v('veg_brinjal_v1', 'veg_brinjal', 1, 20, 25, 140, 20),

    // ── FRESH FRUITS ──
    _v('fruit_apple_v1', 'fruit_apple', 1, 40, 50, 200, 30),
    _v('fruit_apple_v2', 'fruit_apple', 6, 220, 270, 60, 10),
    _v('fruit_banana_v1', 'fruit_banana', 1, 8, 12, 300, 40),
    _v('fruit_banana_v2', 'fruit_banana', 12, 85, 100, 80, 15),
    _v('fruit_orange_v1', 'fruit_orange', 1, 30, 38, 180, 25),
    _v('fruit_orange_v2', 'fruit_orange', 6, 160, 200, 60, 10),
    _v('fruit_mango_v1', 'fruit_mango', 1, 45, 55, 150, 20),
    _v('fruit_mango_v2', 'fruit_mango', 4, 170, 200, 50, 8),
    _v('fruit_grapes_v1', 'fruit_grapes', 1, 60, 70, 120, 20),
    _v('fruit_pomegranate_v1', 'fruit_pomegranate', 1, 55, 65, 100, 15),
    _v('fruit_papaya_v1', 'fruit_papaya', 1, 35, 42, 120, 20),
    _v('fruit_watermelon_v1', 'fruit_watermelon', 1, 25, 30, 100, 15),

    // ── HERBS ──
    _v('herb_coriander_v1', 'herb_coriander', 1, 10, 15, 200, 30),
    _v('herb_mint_v1', 'herb_mint', 1, 10, 15, 180, 25),
    _v('herb_ginger_v1', 'herb_ginger', 1, 22, 28, 200, 30),
    _v('herb_garlic_v1', 'herb_garlic', 1, 25, 30, 200, 30),

    // ── MILK ──
    _v('dairy_milk_full_v1', 'dairy_milk_full', 1, 62, 65, 200, 30),
    _v('dairy_milk_full_v2', 'dairy_milk_full', 2, 120, 128, 100, 20),
    _v('dairy_milk_toned_v1', 'dairy_milk_toned', 1, 54, 58, 200, 30),
    _v('dairy_a2_milk_v1', 'dairy_a2_milk', 1, 89, 95, 150, 25),

    // ── EGGS ──
    _v('dairy_egg_v1', 'dairy_egg', 6, 55, 60, 200, 30),
    _v('dairy_egg_v2', 'dairy_egg', 12, 105, 115, 100, 15),
    _v('dairy_egg_free_v1', 'dairy_egg_free', 6, 75, 82, 150, 25),

    // ── CURD & YOGURT ──
    _v('dairy_curd_v1', 'dairy_curd', 400, 45, 50, 150, 25),
    _v('dairy_curd_v2', 'dairy_curd', 1000, 100, 110, 80, 15),
    _v('dairy_yogurt_v1', 'dairy_yogurt', 400, 55, 62, 120, 20),
    _v('dairy_greek_v1', 'dairy_greek', 150, 65, 75, 100, 15),

    // ── BUTTER & GHEE ──
    _v('dairy_butter_v1', 'dairy_butter', 100, 52, 58, 150, 25),
    _v('dairy_butter_v2', 'dairy_butter', 500, 245, 265, 60, 10),
    _v('dairy_ghee_v1', 'dairy_ghee', 500, 290, 320, 80, 12),
    _v('dairy_ghee_v2', 'dairy_ghee', 1000, 560, 610, 40, 8),

    // ── PANEER & CHEESE ──
    _v('dairy_paneer_v1', 'dairy_paneer', 200, 75, 85, 120, 20),
    _v('dairy_paneer_v2', 'dairy_paneer', 500, 175, 195, 60, 10),
    _v('dairy_cheese_v1', 'dairy_cheese', 200, 95, 110, 100, 15),
    _v('dairy_mozzarella_v1', 'dairy_mozzarella', 200, 120, 135, 80, 12),

    // ── ATTA, RICE & DAL ──
    _v('groc_atta_v1', 'groc_atta', 5, 240, 265, 80, 12),
    _v('groc_atta_v2', 'groc_atta', 10, 460, 505, 40, 8),
    _v('groc_rice_v1', 'groc_rice', 5, 280, 310, 80, 12),
    _v('groc_rice_v2', 'groc_rice', 10, 540, 595, 40, 8),
    _v('groc_toor_dal_v1', 'groc_toor_dal', 1, 120, 135, 100, 15),
    _v('groc_toor_dal_v2', 'groc_toor_dal', 5, 570, 625, 40, 8),
    _v('groc_moong_dal_v1', 'groc_moong_dal', 1, 110, 125, 100, 15),
    _v('groc_chana_dal_v1', 'groc_chana_dal', 1, 100, 115, 100, 15),

    // ── MASALAS & SPICES ──
    _v('groc_turmeric_v1', 'groc_turmeric', 200, 55, 62, 150, 25),
    _v('groc_chili_v1', 'groc_chili', 200, 65, 72, 150, 25),
    _v('groc_garam_masala_v1', 'groc_garam_masala', 100, 55, 62, 120, 20),
    _v('groc_coriander_pwd_v1', 'groc_coriander_pwd', 200, 48, 55, 150, 25),
    _v('groc_kitchen_king_v1', 'groc_kitchen_king', 100, 52, 60, 120, 20),
    _v('groc_cumin_v1', 'groc_cumin', 100, 42, 50, 150, 25),

    // ── OILS & GHEE ──
    _v('groc_sunflower_oil_v1', 'groc_sunflower_oil', 1000, 125, 140, 80, 12),
    _v('groc_sunflower_oil_v2', 'groc_sunflower_oil', 5000, 580, 640, 30, 6),
    _v('groc_mustard_oil_v1', 'groc_mustard_oil', 1000, 140, 158, 80, 12),
    _v('groc_coconut_oil_v1', 'groc_coconut_oil', 500, 120, 135, 80, 12),
    _v('groc_olive_oil_v1', 'groc_olive_oil', 500, 380, 420, 60, 10),

    // ── CEREALS & BREAKFAST ──
    _v('groc_cornflakes_v1', 'groc_cornflakes', 500, 190, 215, 80, 12),
    _v('groc_oats_v1', 'groc_oats', 500, 145, 165, 80, 12),
    _v('groc_oats_v2', 'groc_oats', 1000, 270, 305, 40, 8),
    _v('groc_muesli_v1', 'groc_muesli', 400, 195, 225, 60, 10),
    _v('groc_poha_v1', 'groc_poha', 500, 55, 65, 100, 15),

    // ── SUGAR, SALT & JAGGERY ──
    _v('groc_sugar_v1', 'groc_sugar', 1000, 48, 55, 120, 20),
    _v('groc_sugar_v2', 'groc_sugar', 5000, 225, 250, 50, 8),
    _v('groc_salt_v1', 'groc_salt', 1000, 20, 25, 200, 30),
    _v('groc_jaggery_v1', 'groc_jaggery', 500, 48, 58, 120, 20),

    // ── COLD DRINKS ──
    _v('snack_coke_v1', 'snack_coke', 1, 40, 45, 150, 25),
    _v('snack_coke_v2', 'snack_coke', 6, 225, 252, 50, 10),
    _v('snack_pepsi_v1', 'snack_pepsi', 1, 40, 45, 150, 25),
    _v('snack_sprite_v1', 'snack_sprite', 1, 40, 45, 150, 25),
    _v('snack_thums_up_v1', 'snack_thums_up', 1, 40, 45, 150, 25),
    _v('snack_limca_v1', 'snack_limca', 1, 35, 40, 150, 25),

    // ── JUICES ──
    _v('snack_real_juice_v1', 'snack_real_juice', 1000, 90, 105, 100, 15),
    _v('snack_tropicana_v1', 'snack_tropicana', 1000, 95, 110, 100, 15),
    _v('snack_paper_boat_v1', 'snack_paper_boat', 250, 25, 30, 180, 25),
    _v('snack_paper_boat_v2', 'snack_paper_boat', 4, 88, 100, 60, 10),

    // ── ICE CREAM ──
    _v('snack_amul_vanilla_v1', 'snack_amul_vanilla', 1000, 145, 165, 80, 12),
    _v('snack_cornetto_v1', 'snack_cornetto', 1, 35, 42, 120, 20),
    _v('snack_kwality_v1', 'snack_kwality', 750, 125, 145, 80, 12),

    // ── CHIPS & NAMKEENS ──
    _v('snack_lays_v1', 'snack_lays', 1, 20, 25, 200, 30),
    _v('snack_lays_v2', 'snack_lays', 5, 90, 110, 60, 10),
    _v('snack_bingo_v1', 'snack_bingo', 1, 22, 28, 180, 25),
    _v('snack_haldirams_v1', 'snack_haldirams', 400, 95, 110, 100, 15),
    _v('snack_too_yumm_v1', 'snack_too_yumm', 1, 25, 30, 160, 25),

    // ── CHOCOLATES ──
    _v('snack_dairy_milk_v1', 'snack_dairy_milk', 1, 40, 45, 200, 30),
    _v('snack_dairy_milk_v2', 'snack_dairy_milk', 6, 225, 252, 60, 10),
    _v('snack_kitkat_v1', 'snack_kitkat', 1, 30, 35, 200, 30),
    _v('snack_5star_v1', 'snack_5star', 1, 20, 25, 200, 30),
    _v('snack_munch_v1', 'snack_munch', 1, 15, 18, 200, 30),
    _v('snack_ferrero_v1', 'snack_ferrero', 16, 380, 430, 60, 10),

    // ── BISCUITS ──
    _v('snack_parle_g_v1', 'snack_parle_g', 800, 50, 58, 200, 30),
    _v('snack_bourbon_v1', 'snack_bourbon', 200, 32, 38, 200, 30),
    _v('snack_good_day_v1', 'snack_good_day', 200, 38, 45, 180, 25),
    _v('snack_oreo_v1', 'snack_oreo', 150, 45, 52, 150, 25),
    _v('snack_hide_seek_v1', 'snack_hide_seek', 120, 45, 52, 150, 25),

    // ── BREAD & PAV ──
    _v('bak_brit_bread_v1', 'bak_brit_bread', 1, 42, 48, 150, 25),
    _v('bak_brown_bread_v1', 'bak_brown_bread', 1, 48, 55, 150, 25),
    _v('bak_pav_v1', 'bak_pav', 6, 28, 35, 150, 25),

    // ── CAKES & PASTRIES ──
    _v('bak_brit_cake_v1', 'bak_brit_cake', 1, 48, 55, 120, 20),
    _v('bak_muffin_v1', 'bak_muffin', 4, 85, 100, 80, 12),

    // ── SPREADS & JAMS ──
    _v('bak_kissan_jam_v1', 'bak_kissan_jam', 500, 110, 125, 100, 15),
    _v('bak_nutella_v1', 'bak_nutella', 350, 280, 315, 80, 12),
    _v('bak_peanut_v1', 'bak_peanut', 350, 195, 225, 80, 12),

    // ── CHICKEN ──
    _v('meat_chicken_curry_v1', 'meat_chicken_curry', 500, 155, 175, 80, 12),
    _v('meat_chicken_curry_v2', 'meat_chicken_curry', 1000, 295, 330, 40, 8),
    _v('meat_chicken_breast_v1', 'meat_chicken_breast', 250, 145, 165, 80, 12),
    _v('meat_chicken_whole_v1', 'meat_chicken_whole', 1000, 265, 295, 60, 10),

    // ── FISH ──
    _v('meat_rohu_v1', 'meat_rohu', 500, 185, 210, 80, 12),
    _v('meat_pomfret_v1', 'meat_pomfret', 500, 295, 330, 60, 10),
    _v('meat_salmon_v1', 'meat_salmon', 200, 245, 275, 60, 10),
    _v('meat_prawn_v1', 'meat_prawn', 250, 225, 255, 60, 10),

    // ── MUTTON ──
    _v('meat_mutton_curry_v1', 'meat_mutton_curry', 500, 395, 440, 50, 8),
    _v('meat_mutton_keema_v1', 'meat_mutton_keema', 250, 195, 220, 60, 10),

    // ── BATH & BODY ──
    _v('care_dove_v1', 'care_dove', 1, 55, 62, 150, 25),
    _v('care_dove_v2', 'care_dove', 3, 155, 175, 60, 10),
    _v('care_dettol_v1', 'care_dettol', 1, 45, 52, 150, 25),
    _v('care_lifebuoy_v1', 'care_lifebuoy', 1, 35, 42, 180, 25),
    _v('care_body_lotion_v1', 'care_body_lotion', 250, 195, 220, 80, 12),

    // ── ORAL CARE ──
    _v('care_colgate_v1', 'care_colgate', 200, 75, 88, 120, 20),
    _v('care_colgate_v2', 'care_colgate', 500, 155, 175, 60, 10),
    _v('care_pepsodent_v1', 'care_pepsodent', 200, 68, 78, 120, 20),
    _v('care_listerine_v1', 'care_listerine', 250, 140, 160, 80, 12),
    _v('care_oralb_brush_v1', 'care_oralb_brush', 1, 95, 110, 100, 15),

    // ── HAIR CARE ──
    _v('care_pantene_v1', 'care_pantene', 340, 245, 275, 80, 12),
    _v('care_hns_v1', 'care_hns', 340, 295, 330, 80, 12),
    _v('care_clinic_plus_v1', 'care_clinic_plus', 340, 175, 198, 80, 12),
    _v('care_hair_oil_v1', 'care_hair_oil', 200, 125, 145, 80, 12),

    // ── SKIN CARE ──
    _v('care_nivea_v1', 'care_nivea', 50, 155, 175, 80, 12),
    _v('care_ponds_v1', 'care_ponds', 200, 155, 175, 80, 12),
    _v('care_vaseline_v1', 'care_vaseline', 250, 185, 210, 80, 12),

    // ── CLEANERS ──
    _v('home_harpic_v1', 'home_harpic', 500, 115, 130, 80, 12),
    _v('home_domex_v1', 'home_domex', 500, 105, 120, 80, 12),
    _v('home_colin_v1', 'home_colin', 500, 90, 105, 80, 12),
    _v('home_floor_cleaner_v1', 'home_floor_cleaner', 1000, 145, 165, 60, 10),

    // ── DISHWASH ──
    _v('home_vim_v1', 'home_vim', 500, 82, 95, 100, 15),
    _v('home_pril_v1', 'home_pril', 500, 95, 110, 100, 15),
    _v('home_exo_v1', 'home_exo', 500, 75, 88, 100, 15),

    // ── FRESHENERS & REPELLENTS ──
    _v('home_odonil_v1', 'home_odonil', 1, 45, 55, 120, 20),
    _v('home_all_out_v1', 'home_all_out', 1, 145, 165, 100, 15),
    _v('home_good_knight_v1', 'home_good_knight', 1, 125, 145, 100, 15),

    // ── TISSUES ──
    _v('home_kleenex_v1', 'home_kleenex', 100, 80, 95, 100, 15),
    _v('home_kitchen_towel_v1', 'home_kitchen_towel', 2, 155, 175, 80, 12),
  ];

  static PackVariant _v(
    String id,
    String productId,
    num packSize,
    double price,
    double mrp,
    int stock,
    int minStock,
  ) =>
      PackVariant(
        id: id,
        productId: productId,
        packSize: packSize.toInt(),
        price: price,
        mrp: mrp,
        stock: stock,
        minStockAlert: minStock,
      );

  static List<PackVariant> variantsFor(String productId) =>
      variants.where((v) => v.productId == productId).toList();

  static List<String> variantIdsFor(String productId) =>
      variantsFor(productId).map((v) => v.id).toList();

  // ── Products ───────────────────────────────────────────────────────────────
  static final List<ProductModel> products = [
    // ════════════════════ FRESH VEGETABLES (cat_fresh / sub_fresh_veg) ════════════
    _p('veg_tomato', 'Tomatoes', 'VEG-001', 'cat_fresh', 'sub_fresh_veg', 'Kg',
        'FarmDirect', 'Plump red tomatoes, freshly harvested.', [
      'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?auto=format&w=400&q=75'
    ]),

    _p('veg_onion', 'Red Onions', 'VEG-002', 'cat_fresh', 'sub_fresh_veg', 'Kg',
        'FarmDirect', 'Farm-fresh red onions, perfectly ripened.', [
      'https://images.unsplash.com/photo-1508747703725-719777637510?auto=format&w=400&q=75'
    ]),

    _p('veg_potato', 'Potatoes', 'VEG-003', 'cat_fresh', 'sub_fresh_veg', 'Kg',
        'FarmDirect', 'Washed clean potatoes ideal for all cooking.', [
      'https://images.unsplash.com/photo-1518977676601-b53f82aba655?auto=format&w=400&q=75'
    ]),

    _p('veg_capsicum', 'Capsicum Mix', 'VEG-004', 'cat_fresh', 'sub_fresh_veg',
        'Kg', 'FarmDirect', 'Colourful capsicums — red, green, and yellow.', [
      'https://images.unsplash.com/photo-1601648764658-cf37e8c89b70?auto=format&w=400&q=75'
    ]),

    _p('veg_carrot', 'Carrots', 'VEG-005', 'cat_fresh', 'sub_fresh_veg', 'Kg',
        'FarmDirect', 'Crunchy orange carrots, rich in beta-carotene.', [
      'https://images.unsplash.com/photo-1598170845-0f1834e71b1b?auto=format&w=400&q=75'
    ]),

    _p('veg_cucumber', 'Cucumber', 'VEG-006', 'cat_fresh', 'sub_fresh_veg',
        'Piece', 'FarmDirect', 'Fresh cucumbers, hydrating and crisp.', [
      'https://images.unsplash.com/photo-1449300079674-169be0e3d63e?auto=format&w=400&q=75'
    ]),

    _p(
        'veg_spinach',
        'Palak / Spinach',
        'VEG-007',
        'cat_fresh',
        'sub_fresh_veg',
        'Bundle',
        'GreenHarvest',
        'Tender spinach leaves, freshly picked.', [
      'https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&w=400&q=75'
    ]),

    _p(
        'veg_brinjal',
        'Brinjal (Baingan)',
        'VEG-008',
        'cat_fresh',
        'sub_fresh_veg',
        'Kg',
        'FarmDirect',
        'Glossy purple brinjal for curries and grills.', [
      'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?auto=format&w=400&q=75'
    ]),

    // ════════════════════ FRESH FRUITS (cat_fresh / sub_fresh_fruits) ══════════
    _p(
        'fruit_apple',
        'Royal Gala Apples',
        'FRT-001',
        'cat_fresh',
        'sub_fresh_fruits',
        'Piece',
        'FreshPicks',
        'Crisp, sweet Gala apples imported from Himachal.', [
      'https://images.unsplash.com/photo-1619546813926-a78fa6372cd2?auto=format&w=400&q=75'
    ]),

    _p(
        'fruit_banana',
        'Cavendish Bananas',
        'FRT-002',
        'cat_fresh',
        'sub_fresh_fruits',
        'Piece',
        'FreshPicks',
        'Naturally ripened bananas, sweet and energising.', [
      'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&w=400&q=75'
    ]),

    _p(
        'fruit_orange',
        'Nagpur Oranges',
        'FRT-003',
        'cat_fresh',
        'sub_fresh_fruits',
        'Piece',
        'FreshPicks',
        'Juicy Nagpur oranges full of vitamin C.', [
      'https://images.unsplash.com/photo-1547514442-57b0d49aa574?auto=format&w=400&q=75'
    ]),

    _p(
        'fruit_mango',
        'Alphonso Mango',
        'FRT-004',
        'cat_fresh',
        'sub_fresh_fruits',
        'Piece',
        'FreshPicks',
        'The king of mangoes — rich, creamy, and aromatic.', [
      'https://images.unsplash.com/photo-1553279591-a17b32eadb57?auto=format&w=400&q=75'
    ]),

    _p(
        'fruit_grapes',
        'Green Grapes',
        'FRT-005',
        'cat_fresh',
        'sub_fresh_fruits',
        'Kg',
        'FreshPicks',
        'Seedless green grapes, sweet and tender.', [
      'https://images.unsplash.com/photo-1537640538966-ab2de3ed2e5e?auto=format&w=400&q=75'
    ]),

    _p(
        'fruit_pomegranate',
        'Pomegranate',
        'FRT-006',
        'cat_fresh',
        'sub_fresh_fruits',
        'Piece',
        'FreshPicks',
        'Ruby-red pomegranate packed with antioxidants.', [
      'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&w=400&q=75'
    ]),

    _p('fruit_papaya', 'Papaya', 'FRT-007', 'cat_fresh', 'sub_fresh_fruits',
        'Piece', 'FreshPicks', 'Sweet papaya, rich in papain enzyme.', [
      'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?auto=format&w=400&q=75'
    ]),

    _p(
        'fruit_watermelon',
        'Watermelon',
        'FRT-008',
        'cat_fresh',
        'sub_fresh_fruits',
        'Piece',
        'FreshPicks',
        'Refreshing seedless watermelon.', [
      'https://images.unsplash.com/photo-1563114773-84221bd62daa?auto=format&w=400&q=75'
    ]),

    // ════════════════════ HERBS (cat_fresh / sub_herbs) ═══════════════════════
    _p('herb_coriander', 'Fresh Coriander', 'HRB-001', 'cat_fresh', 'sub_herbs',
        'Bundle', 'GreenHarvest', 'Aromatic fresh coriander leaves.', [
      'https://images.unsplash.com/photo-1573551089778-46a7abc39d9f?auto=format&w=400&q=75'
    ]),

    _p('herb_mint', 'Pudina / Mint', 'HRB-002', 'cat_fresh', 'sub_herbs',
        'Bundle', 'GreenHarvest', 'Fresh mint leaves, perfect for chutneys.', [
      'https://images.unsplash.com/photo-1628556270448-4d4e4148e1b1?auto=format&w=400&q=75'
    ]),

    _p('herb_ginger', 'Fresh Ginger', 'HRB-003', 'cat_fresh', 'sub_herbs',
        'Piece', 'FarmDirect', 'Pungent fresh ginger root.', [
      'https://images.unsplash.com/photo-1615485500704-8e990f9900f7?auto=format&w=400&q=75'
    ]),

    _p('herb_garlic', 'Garlic', 'HRB-004', 'cat_fresh', 'sub_herbs', 'Piece',
        'FarmDirect', 'Fresh garlic bulbs with a robust flavour.', [
      'https://images.unsplash.com/photo-1587300003388-59208cc962cb?auto=format&w=400&q=75'
    ]),

    // ════════════════════ DAIRY — MILK (cat_dairy / sub_milk) ════════════════
    _p('dairy_milk_full', 'Full Cream Milk', 'MLK-001', 'cat_dairy', 'sub_milk',
        'Litre', 'Amul', 'Rich full-cream milk straight from the dairy.', [
      'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&w=400&q=75'
    ]),

    _p(
        'dairy_milk_toned',
        'Toned Milk',
        'MLK-002',
        'cat_dairy',
        'sub_milk',
        'Litre',
        'Mother Dairy',
        'Low-fat toned milk, ideal for everyday use.', [
      'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&w=400&q=75'
    ]),

    _p('dairy_a2_milk', 'A2 Cow Milk', 'MLK-003', 'cat_dairy', 'sub_milk',
        'Litre', 'Country Delight', 'Premium A2 milk from desi cows.', [
      'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&w=400&q=75'
    ]),

    // ════════════════════ DAIRY — EGGS (cat_dairy / sub_eggs) ═════════════════
    _p(
        'dairy_egg',
        'Farm Fresh Eggs',
        'EGG-001',
        'cat_dairy',
        'sub_eggs',
        'Pack',
        'Happy Hens',
        'Free-range eggs with rich golden yolk.',
        [
          'https://images.unsplash.com/photo-1569288052389-dac9b0ac9eac?auto=format&w=400&q=75'
        ],
        isStory: true),

    _p(
        'dairy_egg_free',
        'Organic Free-Range Eggs',
        'EGG-002',
        'cat_dairy',
        'sub_eggs',
        'Pack',
        'Happy Hens',
        'Certified organic free-range eggs.', [
      'https://images.unsplash.com/photo-1506976785307-8732e854ad03?auto=format&w=400&q=75'
    ]),

    // ════════════════════ DAIRY — CURD (cat_dairy / sub_curd) ════════════════
    _p('dairy_curd', 'Amul Dahi', 'CRD-001', 'cat_dairy', 'sub_curd', 'Grams',
        'Amul', 'Creamy, thick dahi set daily.', [
      'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&w=400&q=75'
    ]),

    _p('dairy_yogurt', 'Flavoured Yogurt', 'CRD-002', 'cat_dairy', 'sub_curd',
        'Cup', 'Nestle', 'Chilled fruit-flavoured yogurt cups.', [
      'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&w=400&q=75'
    ]),

    _p('dairy_greek', 'Greek Yogurt', 'CRD-003', 'cat_dairy', 'sub_curd', 'Cup',
        'Epigamia', 'Protein-rich thick Greek yogurt.', [
      'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&w=400&q=75'
    ]),

    // ════════════════════ DAIRY — BUTTER (cat_dairy / sub_butter) ════════════
    _p('dairy_butter', 'Amul Butter', 'BTR-001', 'cat_dairy', 'sub_butter',
        'Grams', 'Amul', 'Salted table butter, golden and creamy.', [
      'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?auto=format&w=400&q=75'
    ]),

    _p('dairy_ghee', 'Pure Cow Ghee', 'GHE-001', 'cat_dairy', 'sub_butter',
        'ml', 'Amul', 'Aromatic desi cow ghee, hand-churned.', [
      'https://images.unsplash.com/photo-1624806992066-5ffcf7ca186b?auto=format&w=400&q=75'
    ]),

    // ════════════════════ DAIRY — PANEER (cat_dairy / sub_paneer) ════════════
    _p('dairy_paneer', 'Fresh Paneer', 'PNR-001', 'cat_dairy', 'sub_paneer',
        'Grams', 'Amul', 'Soft fresh paneer, ideal for curries and grills.', [
      'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&w=400&q=75'
    ]),

    _p('dairy_cheese', 'Cheddar Slices', 'CHS-001', 'cat_dairy', 'sub_paneer',
        'Grams', 'Amul', 'Mild cheddar slices perfect for sandwiches.', [
      'https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?auto=format&w=400&q=75'
    ]),

    _p(
        'dairy_mozzarella',
        'Mozzarella Block',
        'CHS-002',
        'cat_dairy',
        'sub_paneer',
        'Grams',
        'La Latteria',
        'Fresh mozzarella block for pizza and salads.', [
      'https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?auto=format&w=400&q=75'
    ]),

    // ════════════════════ GROCERY — ATTA/RICE/DAL (cat_grocery / sub_atta) ═══
    _p('groc_atta', 'Aashirvaad Atta', 'ATT-001', 'cat_grocery', 'sub_atta',
        'Kg', 'Aashirvaad', 'MP Sharbati wheat atta, soft and wholesome.', [
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?auto=format&w=400&q=75'
    ]),

    _p('groc_rice', 'India Gate Basmati', 'RIC-001', 'cat_grocery', 'sub_atta',
        'Kg', 'India Gate', 'Premium aged basmati with long aromatic grains.', [
      'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&w=400&q=75'
    ]),

    _p('groc_toor_dal', 'Toor Dal', 'DAL-001', 'cat_grocery', 'sub_atta', 'Kg',
        'Fortune', 'Clean washed toor dal for daily dal tadka.', [
      'https://images.unsplash.com/photo-1585937421612-70a008356fbe?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_moong_dal',
        'Moong Dal (Split)',
        'DAL-002',
        'cat_grocery',
        'sub_atta',
        'Kg',
        'Fortune',
        'Yellow split moong dal, light and digestible.', [
      'https://images.unsplash.com/photo-1585937421612-70a008356fbe?auto=format&w=400&q=75'
    ]),

    _p('groc_chana_dal', 'Chana Dal', 'DAL-003', 'cat_grocery', 'sub_atta',
        'Kg', 'Fortune', 'Split chickpeas, great for dal and snacks.', [
      'https://images.unsplash.com/photo-1585937421612-70a008356fbe?auto=format&w=400&q=75'
    ]),

    // ════════════════════ GROCERY — MASALAS (cat_grocery / sub_masalas) ══════
    _p('groc_turmeric', 'Haldi Powder', 'MSL-001', 'cat_grocery', 'sub_masalas',
        'Grams', 'MDH', 'Bright yellow turmeric with high curcumin content.', [
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_chili',
        'Red Chilli Powder',
        'MSL-002',
        'cat_grocery',
        'sub_masalas',
        'Grams',
        'Everest',
        'Vibrant red chilli powder, rich flavour.', [
      'https://images.unsplash.com/photo-1575386151700-21e2c5f1eee7?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_garam_masala',
        'Garam Masala',
        'MSL-003',
        'cat_grocery',
        'sub_masalas',
        'Grams',
        'MDH',
        'Classic aromatic blend of whole spices.', [
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_coriander_pwd',
        'Coriander Powder',
        'MSL-004',
        'cat_grocery',
        'sub_masalas',
        'Grams',
        'Catch',
        'Fresh ground coriander with earthy citrus notes.', [
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&w=400&q=75'
    ]),

    _p('groc_kitchen_king', 'Kitchen King Masala', 'MSL-005', 'cat_grocery',
        'sub_masalas', 'Grams', 'MDH', 'All-in-one masala blend for curries.', [
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_cumin',
        'Jeera (Cumin Seeds)',
        'MSL-006',
        'cat_grocery',
        'sub_masalas',
        'Grams',
        'Catch',
        'Whole cumin seeds for tadka and seasoning.', [
      'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?auto=format&w=400&q=75'
    ]),

    // ════════════════════ GROCERY — OILS (cat_grocery / sub_oils) ════════════
    _p(
        'groc_sunflower_oil',
        'Fortune Sunflower Oil',
        'OIL-001',
        'cat_grocery',
        'sub_oils',
        'ml',
        'Fortune',
        'Light sunflower oil with natural vitamins.', [
      'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_mustard_oil',
        'Dhara Mustard Oil',
        'OIL-002',
        'cat_grocery',
        'sub_oils',
        'ml',
        'Dhara',
        'Kachi ghani mustard oil with pungent flavour.', [
      'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_coconut_oil',
        'Parachute Coconut Oil',
        'OIL-003',
        'cat_grocery',
        'sub_oils',
        'ml',
        'Parachute',
        'Pure coconut oil for cooking and hair care.', [
      'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_olive_oil',
        'Extra Virgin Olive Oil',
        'OIL-004',
        'cat_grocery',
        'sub_oils',
        'ml',
        'Bertolli',
        'Cold pressed olive oil for salads and sautéing.',
        ['https://images.unsplash.com/photo-1474979266404-7eaacbcd87c=75']),

    // ════════════════════ GROCERY — CEREALS (cat_grocery / sub_cereals) ══════
    _p(
        'groc_cornflakes',
        'Kellogg\'s Corn Flakes',
        'CRL-001',
        'cat_grocery',
        'sub_cereals',
        'Grams',
        'Kellogg\'s',
        'Crispy golden corn flakes for a healthy breakfast.', [
      'https://images.unsplash.com/photo-1512621776951-a5768893cb84?auto=format&w=400&q=75'
    ]),

    _p('groc_oats', 'Quaker Oats', 'CRL-002', 'cat_grocery', 'sub_cereals',
        'Grams', 'Quaker', 'Rolled oats for a heart-healthy breakfast.', [
      'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&w=400&q=75'
    ]),

    _p('groc_muesli', 'Saffola Muesli', 'CRL-003', 'cat_grocery', 'sub_cereals',
        'Grams', 'Saffola', 'Crunchy muesli with oats, nuts & dried fruits.', [
      'https://images.unsplash.com/photo-1512621776951-a5768893cb84?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_poha',
        'Poha (Flattened Rice)',
        'CRL-004',
        'cat_grocery',
        'sub_cereals',
        'Grams',
        'Fortune',
        'Thick white poha for quick healthy breakfasts.', [
      'https://images.unsplash.com/photo-1512621776951-a5768893cb84?auto=format&w=400&q=75'
    ]),

    // ════════════════════ GROCERY — SUGAR/SALT (cat_grocery / sub_sugar_salt) ═
    _p(
        'groc_sugar',
        'Sugar (Cheeni)',
        'SGR-001',
        'cat_grocery',
        'sub_sugar_salt',
        'Grams',
        'Uttam',
        'Fine white sugar for everyday sweetness.', [
      'https://images.unsplash.com/photo-1561037404-61cd46aa615b?auto=format&w=400&q=75'
    ]),

    _p('groc_salt', 'Tata Salt', 'SLT-001', 'cat_grocery', 'sub_sugar_salt',
        'Grams', 'Tata', 'Iodised table salt for balanced nutrition.', [
      'https://images.unsplash.com/photo-1609167830220-7164aa360951?auto=format&w=400&q=75'
    ]),

    _p(
        'groc_jaggery',
        'Organic Jaggery',
        'JGR-001',
        'cat_grocery',
        'sub_sugar_salt',
        'Grams',
        'Organic India',
        'Unrefined jaggery with natural minerals.', [
      'https://images.unsplash.com/photo-1630379064773-72de44a99c28?auto=format&w=400&q=75'
    ]),

    // ════════════════════ SNACKS — COLD DRINKS (cat_snacks / sub_cold_drinks) ═
    _p('snack_coke', 'Coca-Cola', 'CDR-001', 'cat_snacks', 'sub_cold_drinks',
        'Bottle (300ml)', 'Coca-Cola', 'The original ice-cold refresher.', [
      'https://images.unsplash.com/photo-1554866585-cd94860890b7?auto=format&w=400&q=75'
    ]),

    _p('snack_pepsi', 'Pepsi', 'CDR-002', 'cat_snacks', 'sub_cold_drinks',
        'Bottle (250ml)', 'PepsiCo', 'Cool cola with a bold peppy taste.', [
      'https://images.unsplash.com/photo-1554866585-cd94860890b7?auto=format&w=400&q=75'
    ]),

    _p('snack_sprite', 'Sprite', 'CDR-003', 'cat_snacks', 'sub_cold_drinks',
        'Bottle (250ml)', 'Coca-Cola', 'Crisp lemon-lime sparkling drink.', [
      'https://images.unsplash.com/photo-1625772299848-391b6a87d7b3?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_thums_up',
        'Thums Up',
        'CDR-004',
        'cat_snacks',
        'sub_cold_drinks',
        'Bottle (300ml)',
        'Coca-Cola',
        'Strong bold cola with a unique taste.', [
      'https://images.unsplash.com/photo-1554866585-cd94860890b7?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_limca',
        'Limca',
        'CDR-005',
        'cat_snacks',
        'sub_cold_drinks',
        'Bottle (250ml)',
        'Coca-Cola',
        'Tangy lime-lemon drink to beat the heat.', [
      'https://images.unsplash.com/photo-1625772299848-391b6a87d7b3?auto=format&w=400&q=75'
    ]),

    // ════════════════════ SNACKS — JUICES (cat_snacks / sub_juices) ══════════
    _p('snack_real_juice', 'Real Fruit Juice', 'JUS-001', 'cat_snacks',
        'sub_juices', 'ml', 'Dabur', 'No added sugar mixed fruit juice.', [
      'https://images.unsplash.com/photo-1621506289937-a8e4df0dfa37?auto=format&w=400&q=75'
    ]),

    _p('snack_tropicana', 'Tropicana Orange', 'JUS-002', 'cat_snacks',
        'sub_juices', 'ml', 'PepsiCo', '100% pure orange juice with pulp.', [
      'https://images.unsplash.com/photo-1621506289937-a8e4df0dfa37?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_paper_boat',
        'Paper Boat Aamras',
        'JUS-003',
        'cat_snacks',
        'sub_juices',
        'ml',
        'Paper Boat',
        'Thick mango aamras, just like homemade.', [
      'https://images.unsplash.com/photo-1610478920819-c5b01c02b1a3?auto=format&w=400&q=75'
    ]),

    // ════════════════════ SNACKS — ICE CREAM (cat_snacks / sub_ice_cream) ════
    _p(
        'snack_amul_vanilla',
        'Amul Vanilla Tub',
        'ICE-001',
        'cat_snacks',
        'sub_ice_cream',
        'ml',
        'Amul',
        'Classic creamy vanilla ice cream tub.', [
      'https://images.unsplash.com/photo-1497034825429-c343d7c6a68f?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_cornetto',
        'Kwality Walls Cornetto',
        'ICE-002',
        'cat_snacks',
        'sub_ice_cream',
        'Piece',
        'HUL',
        'Chocolate-topped waffle cone ice cream.', [
      'https://images.unsplash.com/photo-1497034825429-c343d7c6a68f?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_kwality',
        'Kwality Walls Tub',
        'ICE-003',
        'cat_snacks',
        'sub_ice_cream',
        'ml',
        'HUL',
        'Assorted flavour ice cream tub for the family.', [
      'https://images.unsplash.com/photo-1497034825429-c343d7c6a68f?auto=format&w=400&q=75'
    ]),

    // ════════════════════ SNACKS — CHIPS (cat_snacks / sub_chips) ════════════
    _p(
        'snack_lays',
        'Lay\'s Classic Salted',
        'CHP-001',
        'cat_snacks',
        'sub_chips',
        'Pack',
        'PepsiCo',
        'Light crispy potato chips, lightly salted.', [
      'https://images.unsplash.com/photo-1566478989037-eec170784d0b?auto=format&w=400&q=75'
    ]),

    _p('snack_bingo', 'Bingo Mad Angles', 'CHP-002', 'cat_snacks', 'sub_chips',
        'Pack', 'ITC', 'Triangular corn chips with a fiery masala coating.', [
      'https://images.unsplash.com/photo-1566478989037-eec170784d0b?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_haldirams',
        'Haldiram\'s Bhujia',
        'CHP-003',
        'cat_snacks',
        'sub_chips',
        'Grams',
        'Haldiram\'s',
        'Crispy spiced bikaneri bhujia namkeen.', [
      'https://images.unsplash.com/photo-1604909052743-94e838986d24?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_too_yumm',
        'Too Yumm! Multigrain',
        'CHP-004',
        'cat_snacks',
        'sub_chips',
        'Pack',
        'Too Yumm',
        'Baked multigrain chips, 40% less fat.', [
      'https://images.unsplash.com/photo-1566478989037-eec170784d0b?auto=format&w=400&q=75'
    ]),

    // ════════════════════ SNACKS — CHOCOLATES (cat_snacks / sub_chocolates) ══
    _p(
        'snack_dairy_milk',
        'Dairy Milk Silk',
        'CHO-001',
        'cat_snacks',
        'sub_chocolates',
        'Bar',
        'Cadbury',
        'Silky smooth milk chocolate in a generous bar.',
        [
          'https://images.unsplash.com/photo-1549007994-cb92caebd54b?auto=format&w=400&q=75'
        ],
        isStory: true),

    _p(
        'snack_kitkat',
        'KitKat 4-Finger',
        'CHO-002',
        'cat_snacks',
        'sub_chocolates',
        'Bar',
        'Nestlé',
        'Crispy wafer fingers covered in smooth milk chocolate.', [
      'https://images.unsplash.com/photo-1549007994-cb92caebd54b?auto=format&w=400&q=75'
    ]),

    _p('snack_5star', '5 Star', 'CHO-003', 'cat_snacks', 'sub_chocolates',
        'Bar', 'Cadbury', 'Soft caramel-chocolate bar with a rich bite.', [
      'https://images.unsplash.com/photo-1549007994-cb92caebd54b?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_munch',
        'Munch Crispier',
        'CHO-004',
        'cat_snacks',
        'sub_chocolates',
        'Bar',
        'Nestlé',
        'Crispy chocolate-coated wafer stick.', [
      'https://images.unsplash.com/photo-1549007994-cb92caebd54b?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_ferrero',
        'Ferrero Rocher',
        'CHO-005',
        'cat_snacks',
        'sub_chocolates',
        'Pack',
        'Ferrero',
        'Golden hazelnut-filled chocolate pralines.', [
      'https://images.unsplash.com/photo-1549007994-cb92caebd54b?auto=format&w=400&q=75'
    ]),

    // ════════════════════ SNACKS — BISCUITS (cat_snacks / sub_biscuits) ══════
    _p('snack_parle_g', 'Parle-G', 'BSC-001', 'cat_snacks', 'sub_biscuits',
        'Grams', 'Parle', 'Iconic glucose biscuit, best with chai.', [
      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_bourbon',
        'Britannia Bourbon',
        'BSC-002',
        'cat_snacks',
        'sub_biscuits',
        'Pack',
        'Britannia',
        'Dark chocolate cream-filled sandwich biscuits.', [
      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_good_day',
        'Britannia Good Day',
        'BSC-003',
        'cat_snacks',
        'sub_biscuits',
        'Pack',
        'Britannia',
        'Buttery cashew biscuits, a classic snack.', [
      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&w=400&q=75'
    ]),

    _p('snack_oreo', 'Oreo', 'BSC-004', 'cat_snacks', 'sub_biscuits', 'Pack',
        'Cadbury', 'The classic sandwich cookie — twist, lick, dunk.', [
      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&w=400&q=75'
    ]),

    _p(
        'snack_hide_seek',
        'Hide & Seek',
        'BSC-005',
        'cat_snacks',
        'sub_biscuits',
        'Pack',
        'Parle',
        'Choco-chip cookies with a delightful crunch.', [
      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&w=400&q=75'
    ]),

    // ════════════════════ BAKERY — BREAD (cat_bakery / sub_bread) ════════════
    _p(
        'bak_brit_bread',
        'Britannia White Bread',
        'BRD-001',
        'cat_bakery',
        'sub_bread',
        'Loaf',
        'Britannia',
        'Soft white sandwich bread, sliced and packed.', [
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&w=400&q=75'
    ]),

    _p(
        'bak_brown_bread',
        'Modern Brown Bread',
        'BRD-002',
        'cat_bakery',
        'sub_bread',
        'Loaf',
        'Modern',
        'Whole wheat brown bread with high fibre.', [
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&w=400&q=75'
    ]),

    _p('bak_pav', 'Ladi Pav', 'BRD-003', 'cat_bakery', 'sub_bread', 'Pack of 6',
        'Local Bakery', 'Soft dinner rolls for vada pav and pav bhaji.', [
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&w=400&q=75'
    ]),

    // ════════════════════ BAKERY — CAKES (cat_bakery / sub_cakes) ════════════
    _p(
        'bak_brit_cake',
        'Britannia Fruit Cake',
        'CAK-001',
        'cat_bakery',
        'sub_cakes',
        'Piece',
        'Britannia',
        'Moist fruit cake packed with raisins and tutti frutti.', [
      'https://images.unsplash.com/photo-1535141192574-5d4897c12636?auto=format&w=400&q=75'
    ]),

    _p('bak_muffin', 'Blueberry Muffins', 'CAK-002', 'cat_bakery', 'sub_cakes',
        'Pack', 'English Oven', 'Fluffy blueberry muffins with a golden top.', [
      'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?auto=format&w=400&q=75'
    ]),

    // ════════════════════ BAKERY — SPREADS (cat_bakery / sub_spreads) ════════
    _p(
        'bak_kissan_jam',
        'Kissan Mixed Fruit Jam',
        'SPR-001',
        'cat_bakery',
        'sub_spreads',
        'Grams',
        'Kissan',
        'Sweet mixed fruit jam for bread and toast.', [
      'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?auto=format&w=400&q=75'
    ]),

    _p('bak_nutella', 'Nutella', 'SPR-002', 'cat_bakery', 'sub_spreads',
        'Grams', 'Ferrero', 'Smooth hazelnut chocolate spread.', [
      'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?auto=format&w=400&q=75'
    ]),

    _p('bak_peanut', 'Peanut Butter', 'SPR-003', 'cat_bakery', 'sub_spreads',
        'Grams', 'Skippy', 'Creamy natural peanut butter, no added sugar.', [
      'https://images.unsplash.com/photo-1590005024862-6b67679a29fb?auto=format&w=400&q=75'
    ]),

    // ════════════════════ MEAT — CHICKEN (cat_meat / sub_chicken) ════════════
    _p(
        'meat_chicken_curry',
        'Chicken Curry Cut',
        'CHK-001',
        'cat_meat',
        'sub_chicken',
        'Grams',
        'Licious',
        'Antibiotic-free chicken curry cut, freshly cleaned.', [
      'https://images.unsplash.com/photo-1587593810167-a84920ea0781?auto=format&w=400&q=75'
    ]),

    _p(
        'meat_chicken_breast',
        'Chicken Breast Boneless',
        'CHK-002',
        'cat_meat',
        'sub_chicken',
        'Grams',
        'Licious',
        'Lean boneless chicken breast, perfect for grilling.', [
      'https://images.unsplash.com/photo-1588347818036-c4df08ee0b2e?auto=format&w=400&q=75'
    ]),

    _p(
        'meat_chicken_whole',
        'Whole Chicken (Cleaned)',
        'CHK-003',
        'cat_meat',
        'sub_chicken',
        'Grams',
        'FreshToHome',
        'Whole cleaned chicken, ready to cook.', [
      'https://images.unsplash.com/photo-1587593810167-a84920ea0781?auto=format&w=400&q=75'
    ]),

    // ════════════════════ MEAT — FISH (cat_meat / sub_fish) ══════════════════
    _p('meat_rohu', 'Rohu Fish (Cleaned)', 'FSH-001', 'cat_meat', 'sub_fish',
        'Grams', 'FreshToHome', 'Fresh rohu fish, cleaned and cut.', [
      'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&w=400&q=75'
    ]),

    _p('meat_pomfret', 'Pomfret (Whole)', 'FSH-002', 'cat_meat', 'sub_fish',
        'Grams', 'FreshToHome', 'Silver pomfret, ideal for fry and curry.', [
      'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&w=400&q=75'
    ]),

    _p(
        'meat_salmon',
        'Salmon Fillet',
        'FSH-003',
        'cat_meat',
        'sub_fish',
        'Grams',
        'Licious',
        'Premium Atlantic salmon fillet, rich in omega-3.', [
      'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&w=400&q=75'
    ]),

    _p('meat_prawn', 'Tiger Prawns', 'FSH-004', 'cat_meat', 'sub_fish', 'Grams',
        'FreshToHome', 'Deveined tiger prawns, ready to cook.', [
      'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?auto=format&w=400&q=75'
    ]),

    // ════════════════════ MEAT — MUTTON (cat_meat / sub_mutton) ══════════════
    _p(
        'meat_mutton_curry',
        'Mutton Curry Cut',
        'MTN-001',
        'cat_meat',
        'sub_mutton',
        'Grams',
        'Licious',
        'Fresh goat mutton cut for curries and biryani.', [
      'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?auto=format&w=400&q=75'
    ]),

    _p(
        'meat_mutton_keema',
        'Mutton Keema (Minced)',
        'MTN-002',
        'cat_meat',
        'sub_mutton',
        'Grams',
        'Licious',
        'Freshly minced mutton keema for kebabs and koftas.', [
      'https://images.unsplash.com/photo-1607623814075-e51df1bdc82f?auto=format&w=400&q=75'
    ]),

    // ════════════════════ PERSONAL — BATH (cat_personal / sub_bath) ══════════
    _p('care_dove', 'Dove Soap', 'BTH-001', 'cat_personal', 'sub_bath', 'Bar',
        'HUL', 'Moisturising bath soap with 1/4 cream formula.', [
      'https://images.unsplash.com/photo-1571781926291-c408f3ac2fd4?auto=format&w=400&q=75'
    ]),

    _p(
        'care_dettol',
        'Dettol Original',
        'BTH-002',
        'cat_personal',
        'sub_bath',
        'Bar',
        'Dettol',
        'Antibacterial protection soap for the whole family.', [
      'https://images.unsplash.com/photo-1585232352617-a4f15e14da91?auto=format&w=400&q=75'
    ]),

    _p('care_lifebuoy', 'Lifebuoy Total', 'BTH-003', 'cat_personal', 'sub_bath',
        'Bar', 'HUL', '10x germ protection with powerful Active5 formula.', [
      'https://images.unsplash.com/photo-1571781926291-c408f3ac2fd4?auto=format&w=400&q=75'
    ]),

    _p(
        'care_body_lotion',
        'Vaseline Body Lotion',
        'BTH-004',
        'cat_personal',
        'sub_bath',
        'ml',
        'Unilever',
        'Deep moisture body lotion for dry skin.', [
      'https://images.unsplash.com/photo-1556228578-567ba4d4c7a5?auto=format&w=400&q=75'
    ]),

    // ════════════════════ PERSONAL — ORAL (cat_personal / sub_oral) ══════════
    _p(
        'care_colgate',
        'Colgate Strong Teeth',
        'ORL-001',
        'cat_personal',
        'sub_oral',
        'Grams',
        'Colgate-Palmolive',
        'Cavity protection toothpaste with fluoride.', [
      'https://images.unsplash.com/photo-1607613-05697b5f1e6e?auto=format&w=400&q=75'
    ]),

    _p(
        'care_pepsodent',
        'Pepsodent Germ Guard',
        'ORL-002',
        'cat_personal',
        'sub_oral',
        'Grams',
        'HUL',
        'Germ-fighting toothpaste for strong healthy teeth.', [
      'https://images.unsplash.com/photo-1607613-05697b5f1e6e?auto=format&w=400&q=75'
    ]),

    _p(
        'care_listerine',
        'Listerine Mouthwash',
        'ORL-003',
        'cat_personal',
        'sub_oral',
        'ml',
        'Johnson & Johnson',
        'Antiseptic mouthwash kills 99.9% of germs.', [
      'https://images.unsplash.com/photo-1607613-05697b5f1e6e?auto=format&w=400&q=75'
    ]),

    _p(
        'care_oralb_brush',
        'Oral-B Toothbrush',
        'ORL-004',
        'cat_personal',
        'sub_oral',
        'Piece',
        'Oral-B',
        'Soft bristle toothbrush for gentle cleaning.', [
      'https://images.unsplash.com/photo-1570462905834-d04f22cfd7a4?auto=format&w=400&q=75'
    ]),

    // ════════════════════ PERSONAL — HAIR (cat_personal / sub_hair) ══════════
    _p('care_pantene', 'Pantene Pro-V', 'HAR-001', 'cat_personal', 'sub_hair',
        'ml', 'P&G', 'Nourishing shampoo for silky smooth hair.', [
      'https://images.unsplash.com/photo-1526758097130-bab247274f58?auto=format&w=400&q=75'
    ]),

    _p('care_hns', 'Head & Shoulders', 'HAR-002', 'cat_personal', 'sub_hair',
        'ml', 'P&G', 'Anti-dandruff shampoo for a flake-free scalp.', [
      'https://images.unsplash.com/photo-1526758097130-bab247274f58?auto=format&w=400&q=75'
    ]),

    _p('care_clinic_plus', 'Clinic Plus Shampoo', 'HAR-003', 'cat_personal',
        'sub_hair', 'ml', 'HUL', 'Strengthening shampoo with milk proteins.', [
      'https://images.unsplash.com/photo-1526758097130-bab247274f58?auto=format&w=400&q=75'
    ]),

    _p(
        'care_hair_oil',
        'Parachute Coconut Oil',
        'HAR-004',
        'cat_personal',
        'sub_hair',
        'ml',
        'Marico',
        'Pure coconut oil for deep nourishing hair care.', [
      'https://images.unsplash.com/photo-1526758097130-bab247274f58?auto=format&w=400&q=75'
    ]),

    // ════════════════════ PERSONAL — SKIN (cat_personal / sub_skin) ══════════
    _p(
        'care_nivea',
        'NIVEA Soft Cream',
        'SKN-001',
        'cat_personal',
        'sub_skin',
        'ml',
        'Beiersdorf',
        'Lightweight moisturising cream for face and body.', [
      'https://images.unsplash.com/photo-1556228578-567ba4d4c7a5?auto=format&w=400&q=75'
    ]),

    _p(
        'care_ponds',
        'Pond\'s Moisturiser',
        'SKN-002',
        'cat_personal',
        'sub_skin',
        'ml',
        'HUL',
        'Daily moisturiser with SPF15 sun protection.', [
      'https://images.unsplash.com/photo-1556228578-567ba4d4c7a5?auto=format&w=400&q=75'
    ]),

    _p(
        'care_vaseline',
        'Vaseline Petroleum Jelly',
        'SKN-003',
        'cat_personal',
        'sub_skin',
        'ml',
        'Unilever',
        'Healing petroleum jelly for dry cracked skin.', [
      'https://images.unsplash.com/photo-1556228578-567ba4d4c7a5?auto=format&w=400&q=75'
    ]),

    // ════════════════════ HOUSEHOLD — CLEANERS (cat_household / sub_cleaners) =
    _p(
        'home_harpic',
        'Harpic Power Plus',
        'CLN-001',
        'cat_household',
        'sub_cleaners',
        'ml',
        'Reckitt',
        '10× more cleaning power for toilets.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    _p(
        'home_domex',
        'Domex Floor Cleaner',
        'CLN-002',
        'cat_household',
        'sub_cleaners',
        'ml',
        'HUL',
        'Kills 99.9% of floor germs and bacteria.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    _p(
        'home_colin',
        'Colin Glass Cleaner',
        'CLN-003',
        'cat_household',
        'sub_cleaners',
        'ml',
        'Reckitt',
        'Streak-free glass and surface cleaner.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    _p(
        'home_floor_cleaner',
        'Lizol Floor Cleaner',
        'CLN-004',
        'cat_household',
        'sub_cleaners',
        'ml',
        'Reckitt',
        'Pine fragrance floor cleaner, kills 99.9% germs.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    // ════════════════════ HOUSEHOLD — DISHWASH (cat_household / sub_dishwash) =
    _p(
        'home_vim',
        'Vim Dish Wash Bar',
        'DSH-001',
        'cat_household',
        'sub_dishwash',
        'Grams',
        'HUL',
        'Active salt dishwash bar for grease-free dishes.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    _p(
        'home_pril',
        'Pril Active Lemon',
        'DSH-002',
        'cat_household',
        'sub_dishwash',
        'ml',
        'Henkel',
        'Lemon-fresh liquid dishwash for spotless utensils.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    _p(
        'home_exo',
        'Exo Dish Wash Bar',
        'DSH-003',
        'cat_household',
        'sub_dishwash',
        'Grams',
        'CavinKare',
        'Round dishwash bar with tamarind and salt.', [
      'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&w=400&q=75'
    ]),

    // ════════════════════ HOUSEHOLD — FRESHENERS (cat_household / sub_fresheners) ═
    _p(
        'home_odonil',
        'Odonil Room Freshener',
        'FRH-001',
        'cat_household',
        'sub_fresheners',
        'Piece',
        'Dabur',
        'Long-lasting lavender room fragrance block.', [
      'https://images.unsplash.com/photo-1534889156835-fda6e1b8f7e5?auto=format&w=400&q=75'
    ]),

    _p(
        'home_all_out',
        'All Out Mosquito Liquidator',
        'FRH-002',
        'cat_household',
        'sub_fresheners',
        'Set',
        'SC Johnson',
        '45-night mosquito repellent with refill.', [
      'https://images.unsplash.com/photo-1534889156835-fda6e1b8f7e5?auto=format&w=400&q=75'
    ]),

    _p(
        'home_good_knight',
        'Good Knight Power Activ+',
        'FRH-003',
        'cat_household',
        'sub_fresheners',
        'Set',
        'Godrej',
        'Fast action mosquito repellent with Power+ mode.', [
      'https://images.unsplash.com/photo-1534889156835-fda6e1b8f7e5?auto=format&w=400&q=75'
    ]),

    // ════════════════════ HOUSEHOLD — TISSUES (cat_household / sub_tissues) ══
    _p(
        'home_kleenex',
        'Kleenex Tissues',
        'TIS-001',
        'cat_household',
        'sub_tissues',
        'Box (100 sheets)',
        'Kleenex',
        'Soft 2-ply facial tissues in a pop-up box.', [
      'https://images.unsplash.com/photo-1584744982491-665216d95f8b?auto=format&w=400&q=75'
    ]),

    _p(
        'home_kitchen_towel',
        'Kitchen Paper Towels',
        'TIS-002',
        'cat_household',
        'sub_tissues',
        'Roll',
        'Bounty',
        'Absorbent kitchen towel roll for quick cleanups.', [
      'https://images.unsplash.com/photo-1584744982491-665216d95f8b?auto=format&w=400&q=75'
    ]),
  ];

  static ProductModel _p(
    String id,
    String name,
    String sku,
    String catId,
    String subCatId,
    String unit,
    String brand,
    String desc,
    List<String> imgs, {
    bool isStory = false,
  }) =>
      ProductModel(
        id: id,
        name: name,
        sku: sku,
        categoryId: catId,
        subCategoryId: subCatId,
        unit: unit,
        isActive: true,
        isStoryItem: isStory,
        brandName: brand,
        supplier: brand,
        description: desc,
        imageUrls: imgs,
        variantIds: variantIdsFor(id),
        packVariants: [],
        createdAt: _now,
        updatedAt: _now,
      );

  // ── Inventories (every variant × every warehouse) ──────────────────────────
  static final List<Inventory> inventories = [
    for (final whEntry in _warehouseDeliveryTypes.entries)
      for (final variant in variants)
        _inventoryFor(variant.id, whEntry.key, deliveryTypes: whEntry.value),
  ];

  // ── Stock Alerts ───────────────────────────────────────────────────────────
  static final List<StockAlertModel> stockAlerts = [
    StockAlertModel(
      id: 'alert_demo_001',
      userId: 'demo_user_001',
      productId: 'snack_dairy_milk',
      productName: 'Dairy Milk Silk',
      isNotified: false,
      createdAt: _now,
    ),
    StockAlertModel(
      id: 'alert_demo_002',
      userId: 'demo_user_001',
      productId: 'meat_salmon',
      productName: 'Salmon Fillet',
      isNotified: false,
      createdAt: _now,
    ),
    StockAlertModel(
      id: 'alert_demo_003',
      userId: 'demo_user_002',
      productId: 'dairy_paneer',
      productName: 'Fresh Paneer',
      isNotified: true,
      createdAt: _now.subtract(const Duration(days: 1)),
      notifiedAt: _now,
    ),
  ];

  // ── Helpers ────────────────────────────────────────────────────────────────
  static Inventory _inventoryFor(
    String variantId,
    String warehouseId, {
    // Force scheduled delivery only, no quick, no subscription
    List<DeliveryType> deliveryTypes = const [DeliveryType.scheduled],
  }) {
    // Ensure only scheduled delivery is available
    final variant = variants.firstWhere((v) => v.id == variantId);
    final subscriptionTypes = <DeliveryType>[]; // No subscriptions
    return Inventory(
      id: '${warehouseId}_$variantId',
      warehouseId: warehouseId,
      variantId: variantId,
      stock: variant.stock,
      isAvailable: variant.stock > 0 && variant.isActive,
      minStockAlert: variant.minStockAlert,
      availableDeliveryTypes: deliveryTypes,
      subscriptionDeliveryTypes: subscriptionTypes,
      createdAt: _now,
      updatedAt: _now,
    );
  }

  // Helper for creating warehouses to reduce boilerplate and enforce defaults
  static Warehouse _w({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    double quickdeliveryRadiusKm = 0,
    double scheduledDeliveryRadius = 50,
    bool isActive = true,
  }) =>
      Warehouse(
        id: id,
        name: name,
        imageUrl: "",
        latitude: latitude,
        longitude: longitude,
        isActive: isActive,
        openingTime: '06:00',
        closingTime: '22:00',
        minimumOrderValue: 100,
        maximumOrderValue: 10000,
        maxItemsPerOrder: 30,
        autoAcceptOrders: true,
        orderAutoCancelTimeMinutes: 15,
        quickdeliveryRadiusKm: quickdeliveryRadiusKm,
        scheduledDeliveryRadius: scheduledDeliveryRadius,
        deliveryConfig: _deliveryConfig,
        deliveryBoyConfig: _deliveryBoyConfig,
        taxConfig: _taxConfig,
        createdAt: _now,
        updatedAt: _now,
      );
}
