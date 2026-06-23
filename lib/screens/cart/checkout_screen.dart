import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod/src/framework.dart';
import 'package:ag_mall/core/constants/app_colors.dart';
import 'package:ag_mall/core/routing/app_routes.dart';
import 'package:ag_mall/services/warehouse_service.dart';
import 'package:ag_mall/utils/location_base_classes/location_models.dart';
import 'package:ag_mall/utils/location_base_classes/location_service.dart';

import 'package:ag_mall/models/UserModel.dart';
import 'package:ag_mall/models/address_model.dart';
import 'package:ag_mall/models/delivery_model.dart';
import 'package:ag_mall/models/product_model.dart';
import 'package:ag_mall/notifiers/address_notifier.dart';
import 'package:ag_mall/notifiers/user_notifier.dart';
import 'package:ag_mall/models/order_summary_args.dart';
import 'package:ag_mall/utils/location_base_classes/location_utils.dart';
import 'package:ag_mall/widgets/AddNewAddressBottomSheet.dart';
import 'package:ag_mall/screens/cart/repeat_schdule_model.dart';
import 'package:ag_mall/widgets/app_loader.dart';
import 'package:ag_mall/widgets/Product_Card_Widget.dart';

// ... imports stay the same

class CheckoutScreen extends ConsumerStatefulWidget {
  CheckoutScreen(
      {super.key,
      required this.products,
      required this.warehouseId,
      required this.deliveryType,
      required this.isSubscription});
  final List<ProductModel> products;
  final String? warehouseId;
  DeliveryType deliveryType;
  final bool isSubscription;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _isFetchingLocation = false;
  UserAddressModel? _currentLocationAddress;
  int? _selectedAddressIndex = 0;
  RepeatSchedule? _selectedRepeatSchedule;
  double _warehouseRadiusKm = 15.0;

  Future<bool> isReachableAddress(
    UserAddressModel address,
  ) async {
    if (widget.warehouseId == null) {
      print('No warehouse ID provided, skipping reachability check');
      return true;
    }

    final warehouse = await ref
        .read(warehouseServiceProvider)
        .streamWarehouseById(widget.warehouseId!)
        .first;

    if (warehouse == null) return false;

    final allowedRadiusKm = widget.deliveryType == DeliveryType.scheduled
        ? warehouse.scheduledDeliveryRadius
        : warehouse.quickdeliveryRadiusKm;

    _warehouseRadiusKm = allowedRadiusKm;

    final distanceKm = await LocationUtils.distanceInKm(
      warehouse.latitude,
      warehouse.longitude,
      address.latitude,
      address.longitude,
    );
    print(
        ' this is the distance in km $distanceKm and allowed radius is $allowedRadiusKm');

    return (distanceKm ?? double.infinity) <= allowedRadiusKm;
  }

  @override
  void initState() {
    super.initState();
    final addressesState = ref.read(addressProvider);
    if (addressesState.hasValue && addressesState.value?.isNotEmpty == true) {
      final addresses = addressesState.value!;
      final defaultIndex = addresses.indexWhere((a) => a.isDefault);
      _selectedAddressIndex = defaultIndex != -1 ? defaultIndex : 0;
    }
  }

  Future<void> _fetchUserLocation() async {
    if (_isFetchingLocation) return;
    setState(() => _isFetchingLocation = true);

    try {
      final locationData = await LocationService.getCurrentLocation();
      final placemark = await LocationService.getFullAddress(
        locationData.latitude!,
        locationData.longitude!,
      );

      // Create LocationData from GPS and geocoding results
      final customLocationData = LocationData(
        latitude: locationData.latitude!,
        longitude: locationData.longitude!,
        address: placemark.street ?? placemark.name ?? '',
        city: placemark.locality ?? placemark.subAdministrativeArea ?? '',
        state: placemark.administrativeArea ?? '',
        country: placemark.country ?? 'India',
        postalCode: placemark.postalCode ?? '',
        accuracy: locationData.accuracy,
        altitude: locationData.altitude,
        speed: locationData.speed,
        heading: locationData.heading,
        timestamp: locationData.time != null
            ? DateTime.fromMillisecondsSinceEpoch(locationData.time!.toInt())
            : null,
      );

      // Convert to UserAddressModel using the new method
      setState(() {
        _currentLocationAddress = customLocationData.toUserAddressModel(
          userId: FirebaseAuth.instance.currentUser!.uid,
          name: 'Current Location',
        );
        _selectedAddressIndex = 0; // Auto-select the fetched location
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get location: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressesAsync = ref.watch(addressProvider);
    final theme = Theme.of(context);

    ref.listen<AsyncValue<List<UserAddressModel>>>(addressProvider,
        (previous, next) {
      if (next.hasValue &&
          next.value?.isNotEmpty == true &&
          _selectedAddressIndex == null) {
        final addresses = next.value!;
        final defaultIndex = addresses.indexWhere((a) => a.isDefault);
        setState(() {
          _selectedAddressIndex = defaultIndex != -1 ? defaultIndex : 0;
        });
      }
    });

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomAction(addressesAsync),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Text(
              "Delivery Address",
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900,
                color: AppColors.onBrand
              ),
            ),
            centerTitle: true,
            floating: true,
            backgroundColor: theme.appBarTheme.backgroundColor,
            elevation: 0,
          ),

          // 1. Current Location Trigger
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: InkWell(
                onTap: _isFetchingLocation ? null : _fetchUserLocation,
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                        color:
                            theme.colorScheme.primary.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      _isFetchingLocation
                          ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const AppLoader(strokeWidth: 2))
                          : Icon(Icons.my_location_rounded,
                              color: theme.colorScheme.primary),
                      SizedBox(width: 12.w),
                      Text(
                        "Use Current GPS Location",
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.chevron_right_rounded,
                          color: theme.colorScheme.primary, size: 20.sp),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 2. Fetched Location Display (if exists)
          if (_currentLocationAddress != null)
            SliverToBoxAdapter(
              child: _AddressTile(
                address: _currentLocationAddress!,
                index: -1,
                selectedIndex: _selectedAddressIndex ?? -2,
                onTap: () => setState(() => _selectedAddressIndex = -1),
              ),
            ),

          // 3. Saved Addresses Header
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 16.w, 12.h),
              child: Row(
                children: [
                  Container(
                    width: 4.w,
                    height: 18.h,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    "Saved Addresses",
                    style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _openAddAddressSheet(context),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    label: const Text("ADD NEW",
                        style: TextStyle(
                            fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ),
                ],
              ),
            ),
          ),

          // 4. Saved Addresses List
          addressesAsync.when(
            data: (addresses) => SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _AddressTile(
                  address: addresses[index],
                  index: index,
                  selectedIndex: _selectedAddressIndex ?? -2,
                  onTap: () {
                    setState(() {
                      _selectedAddressIndex = index;
                    });
                  },
                ),
                childCount: addresses.length,
              ),
            ),
            loading: () =>
                const SliverToBoxAdapter(child: Center(child: AppLoader())),
            error: (e, _) =>
                SliverToBoxAdapter(child: Center(child: Text("Error: $e"))),
          ),

          SliverToBoxAdapter(child: SizedBox(height: 20.h)),

          // Subscription schedule flow disabled.
        ],
      ),
    );
  }

  bool _hasValidAddress(AsyncValue<List<UserAddressModel>> addressesAsync) {
    if (_selectedAddressIndex == -1) return _currentLocationAddress != null;
    if (_selectedAddressIndex == null) return false;
    final list = addressesAsync.value;

    final bool addressSelected =
        list != null && _selectedAddressIndex! < list.length;

    return addressSelected;
  }

  Widget _buildBottomAction(AsyncValue<List<UserAddressModel>> addressesAsync) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canProceed = _hasValidAddress(addressesAsync);
    final user = ref.watch(userProvider).value;

    return Container(
      padding: EdgeInsets.fromLTRB(
          16.w, 12.h, 16.w, MediaQuery.of(context).padding.bottom + 12.h),
      decoration: BoxDecoration(
        color: scheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54.h,
        child: ElevatedButton(
          onPressed:
              canProceed ? () => _handleCheckout(addressesAsync, user!) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          child: Text(
            "CONTINUE TO SUMMARY",
            style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }

  Future<void> _handleCheckout(
      AsyncValue<List<UserAddressModel>> addressesAsync, UserModel user) async {
    UserAddressModel? selectedAddress;

    if (_selectedAddressIndex == -1) {
      selectedAddress = _currentLocationAddress;
    } else if (_selectedAddressIndex != null && _selectedAddressIndex! >= 0) {
      final list = addressesAsync.value;
      if (list != null && _selectedAddressIndex! < list.length) {
        selectedAddress = list[_selectedAddressIndex!];
      }
    }

    if (selectedAddress == null || user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Please select a delivery address${selectedAddress} , ${user}')),
      );
      return;
    }

    final reachable = await isReachableAddress(selectedAddress);
    if (!reachable) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'This address is outside our ${_warehouseRadiusKm.toInt()} km delivery range.',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
      return;
    }

    if (mounted) {
      context.pushNamed(
        RouteNames.orderSummaryScreen,
        extra: OrderSummaryArgs(
          products: widget.products,
          deliveryAddress:
              FullDeliveryAddress(address: selectedAddress, user: user),
          deliveryType: widget.deliveryType,
          isSubscription: false,
          warehouseId: widget.warehouseId,
          repeatSchedule: null,
        ),
      );
    }
  }

  void _openAddAddressSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparentColor,
      builder: (context) => const AddNewAddressBottomSheet(),
    );
  }

  // New: Widget to display and select subscription schedule
  Widget _buildScheduleSelectionCard(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    String summaryText;
    if (_selectedRepeatSchedule == null) {
      summaryText = 'Tap to select a repeat schedule';
    } else {
      summaryText = _selectedRepeatSchedule!.displayString;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: InkWell(
        onTap: _navigateToScheduleScreen,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(
            children: [
              Icon(Icons.repeat, color: scheme.primary, size: 24.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subscription Schedule',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      summaryText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _selectedRepeatSchedule == null
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToScheduleScreen() async {
    final result = await context.pushNamed(
      RouteNames.selectRepeatSchedule,
      extra: _selectedRepeatSchedule, // Pass current selection as initial
    );
    if (result is RepeatSchedule) {
      setState(() => _selectedRepeatSchedule = result);
    }
  }
}

Widget _buildProductCard(ProductModel product) {
  return ProductCardWidget(
    product: product,
    layout: ProductCardLayout.list,
    variant: product.defaultPackVariant,
    showDeliveryChips: false,
    padding: EdgeInsets.all(10.w),
  );
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  final UserAddressModel address;
  final int index;
  final int selectedIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSelected = index == selectedIndex;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isSelected
            ? scheme.primary.withValues(alpha: 0.04)
            : scheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isSelected
              ? scheme.primary
              : scheme.outlineVariant.withValues(alpha: 0.5),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ]
            : null,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.only(top: 2.h),
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? scheme.primary : scheme.outlineVariant,
                    width: 2,
                  ),
                ),
                child: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? scheme.primary : Colors.transparent,
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          address.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color:
                                isSelected ? scheme.primary : scheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        _buildBadge(
                          context,
                          index == -1 ? "GPS" : "SAVED",
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      address.fullAddress(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.5,
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (address.phone.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Icon(Icons.phone_in_talk_rounded,
                              size: 14.sp,
                              color: isSelected
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant),
                          SizedBox(width: 6.w),
                          Text(
                            address.phone,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(BuildContext context, String label) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: scheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: scheme.primary,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
