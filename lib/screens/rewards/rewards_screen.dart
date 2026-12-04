import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ag_mall/models/order_model.dart';
import 'package:ag_mall/notifiers/order_notifier.dart';
import 'package:ag_mall/widgets/app_loader.dart';
import 'package:ag_mall/utils/app_toast.dart';
import '../../core/constants/app_status.dart';
import '../../core/constants/collections.dart';
import '../../notifiers/user_notifier.dart';
import '../../notifiers/points_notifier.dart';

final rewardClaimsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value([]);

  return FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'ag-mall')
      .collection(Collections.rewardClaims)
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => doc.data()).toList());
});

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final deliveredOrdersAsync = ref.watch(orderProvider);
    final pointsAsync = ref.watch(userPointsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "My Rewards",
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: pointsAsync.when(
        loading: () => const Center(child: AppLoader()),
        error: (e, st) => Center(child: Text("Error: $e")),
        data: (points) => deliveredOrdersAsync.when(
          loading: () => const Center(child: AppLoader()),
          error: (e, st) => Center(child: Text("Error: $e")),
          data: (orders) {
            final totalEarned = points.totalEarned;
            final pendingPoints = points.pendingPoints;
            final availablePoints = points.availablePoints;
            final overallAvailable = points.overallAvailable;

            final remainingForNextLevel = 1000 - (overallAvailable % 1000);

            return ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                _buildPointsSummaryCard(context, ref, availablePoints, pendingPoints, overallAvailable, remainingForNextLevel),
                SizedBox(height: 24.h),
                Text(
                  "Rewards Program",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12.h),
                _buildPolicyItem(
                  context,
                  Icons.redeem_rounded,
                  "Earn as you shop",
                  "Get reward points on every successful order delivered to your doorstep.",
                ),
                _buildPolicyItem(
                  context,
                  Icons.card_giftcard_rounded,
                  "Unlock Milestones",
                  "Reach 1000 points to unlock exclusive rewards and special gifts.",
                ),
                SizedBox(height: 24.h),
                Text(
                  "Points History",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12.h),
                if (orders.where((o) => o.status != OrderStatus.cancelled && o.status != OrderStatus.returned && o.pointsEarned > 0).isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: Text("No points history found.", style: TextStyle(color: scheme.onSurfaceVariant.withOpacity(0.5))),
                    ),
                  )
                else
                  ...orders
                      .where((o) => o.status != OrderStatus.cancelled && o.status != OrderStatus.returned && o.pointsEarned > 0)
                      .toList()
                      .reversed
                      .map((order) => _buildHistoryItem(context, order)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPointsSummaryCard(BuildContext context, WidgetRef ref, int total, int pending, int overall, int remaining) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Milestones are based on available confirmed points (total)
    final claimableMilestones = (total / 1000).floor();
    final canClaim = claimableMilestones > 0;

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your Points Balance",
                      style: theme.textTheme.labelLarge?.copyWith(color: Colors.white.withOpacity(0.9)),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          overall.toString(),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: Text(
                            "Points",
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (pending > 0)
                      Text(
                        "Includes $pending pending from recent orders",
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withOpacity(0.7),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.stars_rounded, color: Colors.amber, size: 40.sp),
              ),
            ],
          ),
          Divider(color: Colors.white.withOpacity(0.2), height: 32.h),
          Row(
            children: [
              Icon(Icons.military_tech_rounded, color: Colors.orangeAccent, size: 24.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      canClaim ? "You have $claimableMilestones reward available!" : "Reach 1000 points to unlock your next reward!",
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    LinearProgressIndicator(
                      value: (overall % 1000) / 1000,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation(Colors.orangeAccent),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      "$remaining more points to next reward",
                      style: theme.textTheme.labelSmall?.copyWith(color: Colors.white.withOpacity(0.8)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton.icon(
              onPressed: canClaim ? () => _showClaimDialog(context, ref, claimableMilestones, overall) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canClaim ? Colors.orangeAccent : Colors.white.withOpacity(0.1),
                disabledBackgroundColor: Colors.white.withOpacity(0.1),
                foregroundColor: scheme.primary,
                disabledForegroundColor: Colors.white.withOpacity(0.3),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: const Icon(Icons.redeem_rounded),
              label: Text(
                "CLAIM REWARD",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClaimDialog(BuildContext context, WidgetRef ref, int milestones, int points) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: const Text("Redeem Rewards"),
        content: Text(
          "You have unlocked $milestones milestone(s). This will send a request to our team to process your rewards for Diwali.\n\nContinue?",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _processClaim(context, ref, milestones, points);
            },
            child: const Text("Yes, Claim"),
          ),
        ],
      ),
    );
  }

  Future<void> _processClaim(BuildContext context, WidgetRef ref, int milestones, int points) async {
    try {
      final user = ref.read(userProvider).value;
      if (user == null) return;

      final claimData = {
        'userId': user.userId,
        'userName': user.userName,
        'userPhone': user.mobileNo,
        'milestonesClaimed': milestones,
        'totalPointsAtTime': points,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'ag-mall').collection(Collections.rewardClaims).add(claimData);

      if (context.mounted) {
        AppToast.success(context, "🎉 Claim request sent successfully! Our team will contact you.");
      }
    } catch (e) {
      if (context.mounted) {
        AppToast.error(context, "Error: $e");
      }
    }
  }

  Widget _buildPolicyItem(BuildContext context, IconData icon, String title, String subtitle) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: scheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: scheme.primary, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDelivered = order.isDelivered;
    final isReturned = order.status == OrderStatus.returned;

    Color color = isDelivered ? Colors.green : Colors.orange;
    if (isReturned) color = scheme.error;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isReturned
                  ? Icons.assignment_return_rounded
                  : isDelivered
                      ? Icons.add_task_rounded
                      : Icons.pending_actions_rounded,
              color: color,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order #${order.orderNumber}",
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  isDelivered || isReturned ? order.createdAt.toString().split(' ')[0] : "Processing...",
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${isReturned ? '-' : '+'}${order.pointsEarned} Pts",
                style: theme.textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (!isDelivered && !isReturned)
                Text(
                  "Pending",
                  style: TextStyle(fontSize: 9.sp, color: color, fontWeight: FontWeight.bold),
                ),
              if (isReturned)
                Text(
                  "Returned",
                  style: TextStyle(fontSize: 9.sp, color: color, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
