import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:ag_mall/core/constants/app_constants.dart';
import 'package:ag_mall/core/routing/app_routes.dart';
import 'package:ag_mall/models/order_model.dart';
import 'package:ag_mall/widgets/components.dart';

class OrderSuccessScreen extends StatelessWidget {
  final OrderModel? order;

  const OrderSuccessScreen({super.key, this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Stack(
        children: [
          // Background Decorative Elements
          Positioned(
            top: -100.h,
            right: -100.w,
            child: CircleAvatar(
              radius: 150.r,
              backgroundColor: scheme.primary.withOpacity(0.05),
            ),
          ),
          Positioned(
            bottom: -50.h,
            left: -50.w,
            child: CircleAvatar(
              radius: 100.r,
              backgroundColor: scheme.primary.withOpacity(0.03),
            ),
          ),
          
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 28.w),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  
                  // Success Animation / Icon Area
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 800),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(28.w),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.1),
                            blurRadius: 30,
                            spreadRadius: 10,
                          )
                        ],
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: Colors.green,
                        size: 110.sp,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 40.h),
                  
                  // Main Heading
                  Text(
                    "Order Placed!",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.onSurface,
                      letterSpacing: -1,
                    ),
                  ),
                  
                  SizedBox(height: 12.h),
                  
                  // Subheading
                  Text(
                    "Thank you for your purchase.\nYour order has been received.",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant.withOpacity(0.7),
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  
                  SizedBox(height: 48.h),
                  
                  // Order Details Card
                  if (order != null) ...[
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(color: scheme.outlineVariant.withOpacity(0.5)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          _detailRow(
                            context,
                            "Order ID",
                            order!.orderNumber,
                            isBoldValue: true,
                            icon: Icons.tag_rounded,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: Divider(color: scheme.outlineVariant.withOpacity(0.5), height: 1),
                          ),
                          _detailRow(
                            context,
                            "Total Amount",
                            AppConfig.formatPrice(order!.total),
                            isBoldValue: true,
                            valueColor: scheme.primary,
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  const Spacer(flex: 3),
                  
                  // Bottom Actions
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56.h,
                        child: FilledButton(
                          onPressed: () => context.go(AppRoutes.home),
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            "CONTINUE SHOPPING",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      if (order != null)
                        SizedBox(
                          width: double.infinity,
                          height: 56.h,
                          child: TextButton(
                            onPressed: () => context.pushReplacementNamed(
                              RouteNames.orderDetailScreen,
                              extra: order,
                            ),
                            style: TextButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                            ),
                            child: Text(
                              "VIEW ORDER DETAILS",
                              style: TextStyle(
                                color: scheme.primary,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    BuildContext context, 
    String label, 
    String value, {
    bool isBoldValue = false, 
    Color? valueColor,
    IconData? icon,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18.sp, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
          SizedBox(width: 10.w),
        ],
        Text(
          label, 
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          )
        ),
        const Spacer(),
        Text(
          value, 
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isBoldValue ? FontWeight.w900 : FontWeight.normal,
            color: valueColor ?? theme.colorScheme.onSurface,
          )
        ),
      ],
    );
  }
}
