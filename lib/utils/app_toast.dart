import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ag_mall/core/constants/app_colors.dart';

enum ToastType { success, error, info, warning }

class AppToast {
  static void show(
    BuildContext context,
    String message, {
    ToastType type = ToastType.info,
    String? buttonLabel,
    VoidCallback? onButtonTap,
    Duration duration = const Duration(seconds: 3),
  }) {
    Color backgroundColor = const Color(0xFF323232);
    IconData icon = Icons.info_outline;
    Color iconColor = Colors.white;

    switch (type) {
      case ToastType.success:
        backgroundColor = const Color(0xFF1B5E20); // Dark Green
        icon = Icons.check_circle_outline;
        iconColor = Colors.white;
        break;
      case ToastType.error:
        backgroundColor = const Color(0xFFC62828); // Dark Red
        icon = Icons.error_outline;
        iconColor = Colors.white;
        break;
      case ToastType.warning:
        backgroundColor = const Color(0xFFF57F17); // Dark Orange/Yellow
        icon = Icons.warning_amber_rounded;
        iconColor = Colors.white;
        break;
      case ToastType.info:
        backgroundColor = const Color(0xFF0D47A1); // Dark Blue
        icon = Icons.info_outline;
        iconColor = Colors.white;
        break;
    }

    Flushbar(
      message: message,
      icon: Icon(icon, color: iconColor, size: 24.sp),
      duration: duration,
      margin: EdgeInsets.all(16.w),
      borderRadius: BorderRadius.circular(12.r),
      backgroundColor: backgroundColor,
      flushbarPosition: FlushbarPosition.BOTTOM,
      mainButton: buttonLabel != null
          ? TextButton(
              onPressed: () {
                onButtonTap?.call();
                // Optionally dismiss flushbar on button tap if needed
              },
              child: Text(
                buttonLabel.toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 13.sp,
                ),
              ),
            )
          : null,
      messageText: Text(
        message,
        style: TextStyle(
          color: Colors.white,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    ).show(context);
  }

  static void success(BuildContext context, String message, {String? buttonLabel, VoidCallback? onButtonTap}) {
    show(context, message, type: ToastType.success, buttonLabel: buttonLabel, onButtonTap: onButtonTap);
  }

  static void error(BuildContext context, String message, {String? buttonLabel, VoidCallback? onButtonTap}) {
    show(context, message, type: ToastType.error, buttonLabel: buttonLabel, onButtonTap: onButtonTap);
  }

  static void info(BuildContext context, String message, {String? buttonLabel, VoidCallback? onButtonTap}) {
    show(context, message, type: ToastType.info, buttonLabel: buttonLabel, onButtonTap: onButtonTap);
  }

  static void warning(BuildContext context, String message, {String? buttonLabel, VoidCallback? onButtonTap}) {
    show(context, message, type: ToastType.warning, buttonLabel: buttonLabel, onButtonTap: onButtonTap);
  }
}
