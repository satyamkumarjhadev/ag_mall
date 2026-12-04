import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ag_mall/notifiers/order_notifier.dart';
import 'package:ag_mall/screens/rewards/rewards_screen.dart';
import '../core/constants/app_status.dart';

class UserPoints {
  final int totalEarned;
  final int pendingPoints;
  final int totalClaimed;
  final int availablePoints;
  final int overallAvailable;

  UserPoints({
    required this.totalEarned,
    required this.pendingPoints,
    required this.totalClaimed,
    required this.availablePoints,
    required this.overallAvailable,
  });

  factory UserPoints.zero() => UserPoints(
        totalEarned: 0,
        pendingPoints: 0,
        totalClaimed: 0,
        availablePoints: 0,
        overallAvailable: 0,
      );
}

final userPointsProvider = Provider<AsyncValue<UserPoints>>((ref) {
  final ordersAsync = ref.watch(orderProvider);
  final claimsAsync = ref.watch(rewardClaimsProvider);

  if (ordersAsync is AsyncLoading || claimsAsync is AsyncLoading) {
    return const AsyncLoading();
  }

  if (ordersAsync is AsyncError) {
    return AsyncError(ordersAsync.error!, ordersAsync.stackTrace!);
  }
  if (claimsAsync is AsyncError) {
    return AsyncError(claimsAsync.error!, claimsAsync.stackTrace!);
  }

  final orders = ordersAsync.value ?? [];
  final claims = claimsAsync.value ?? [];

  // Final points are only from delivered orders
  // Exclude cancelled and returned orders (cancelled is usually not delivered, but just in case)
  final deliveredOrders = orders.where((o) => o.status == OrderStatus.delivered).toList();
  final totalEarned = deliveredOrders.fold<int>(0, (sum, order) => sum + order.pointsEarned);

  // Pending points are from orders that are not delivered and not cancelled/returned
  final pendingOrders = orders.where((o) => 
    o.status != OrderStatus.delivered && 
    o.status != OrderStatus.cancelled && 
    o.status != OrderStatus.returned &&
    o.pointsEarned > 0
  ).toList();
  final pendingPoints = pendingOrders.fold<int>(0, (sum, order) => sum + order.pointsEarned);

  // Points already claimed (milestones * 1000)
  final totalClaimed = claims
      .where((c) => c['status'] != 'rejected')
      .fold(0, (sum, c) => sum + (c['milestonesClaimed'] as int? ?? 0) * 1000);

  // Available = Total Earned - Already Claimed
  final availablePoints = (totalEarned - totalClaimed).clamp(0, double.infinity).toInt();
  final overallAvailable = availablePoints + pendingPoints;

  return AsyncData(UserPoints(
    totalEarned: totalEarned,
    pendingPoints: pendingPoints,
    totalClaimed: totalClaimed,
    availablePoints: availablePoints,
    overallAvailable: overallAvailable,
  ));
});
