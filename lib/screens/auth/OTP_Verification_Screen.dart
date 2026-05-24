// import 'dart:async';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:loading_animation_widget/loading_animation_widget.dart';

// import 'package:sure_wholesaler/core/constants/app_constants.dart';
// import 'package:sure_wholesaler/core/constants/asset_constants.dart';
// import 'package:sure_wholesaler/core/services/notification_service.dart';
// import 'package:sure_wholesaler/core/routing/app_routes.dart';

// class OTPVerificationScreen extends StatefulWidget {
//   final String mobileNumber;
//   final String verificationId;

//   const OTPVerificationScreen({
//     super.key,
//     required this.mobileNumber,
//     required this.verificationId,
//   });

//   @override
//   State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
// }

// class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   final List<TextEditingController> _otpControllers =
//       List.generate(6, (_) => TextEditingController());
//   final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

//   int _secondsRemaining = 50;
//   bool _canResend = false;
//   bool _isLoading = false;

//   late Timer _timer;

//   @override
//   void initState() {
//     super.initState();
//     _startTimer();
//   }

//   void _startTimer() {
//     _canResend = false;
//     _secondsRemaining = 50;

//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_secondsRemaining > 0) {
//         setState(() => _secondsRemaining--);
//       } else {
//         setState(() => _canResend = true);
//         timer.cancel();
//       }
//     });
//   }

//   Future<void> _resendOTP() async {
//     if (!_canResend) return;

//     setState(() => _isLoading = true);

//     await FirebaseAuth.instance.verifyPhoneNumber(
//       phoneNumber: "+91${widget.mobileNumber}",
//       verificationCompleted: (_) {},
//       verificationFailed: (FirebaseAuthException e) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(e.message ?? 'Resend failed')),
//         );
//       },
//       codeSent: (_, __) {
//         setState(() => _isLoading = false);
//         _startTimer();
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('OTP resent successfully')),
//         );
//       },
//       codeAutoRetrievalTimeout: (_) {},
//       timeout: const Duration(seconds: 50),
//     );
//   }

//   Future<void> _verifyOTP() async {
//     final otp = _otpControllers.map((c) => c.text).join();

//     if (otp.length != 6) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter the complete OTP')),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final credential = PhoneAuthProvider.credential(
//         verificationId: widget.verificationId,
//         smsCode: otp,
//       );

//       await _auth.signInWithCredential(credential);

//       final user = _auth.currentUser;
//       if (user == null) return;

//       final doc = await _firestore.collection('Users').doc(user.uid).get();

//       if (!mounted) return;

//       await NotificationService.saveUserTokenToFireStore(user.uid);

//       context.go(AppRoutes.home);
//     } on FirebaseAuthException catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.message ?? 'Invalid OTP')),
//       );
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   void dispose() {
//     for (final c in _otpControllers) c.dispose();
//     for (final f in _focusNodes) f.dispose();
//     _timer.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;

//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.center,
//             colors: [
//               scheme.primaryContainer,
//               scheme.surface,
//             ],
//           ),
//         ),
//         child: Center(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.symmetric(horizontal: 20.w),
//             child: Column(
//               children: [
//                 /// 🔹 Logo
//                 Image.asset(
//                   AssetConstants.appLogo,
//                   height: 100.h,
//                 ),

//                 SizedBox(height: 32.h),

//                 /// 🔹 Title
//                 Text(
//                   AppConfig.appName,
//                   style: theme.textTheme.headlineMedium?.copyWith(
//                     fontWeight: FontWeight.bold,
//                     color: scheme.primary,
//                   ),
//                 ),

//                 SizedBox(height: 4.h),

//                 /// 🔹 Tagline
//                 Text(
//                   AppConfig.tagline,
//                   style: theme.textTheme.bodyMedium?.copyWith(
//                     color: scheme.onSurfaceVariant,
//                     letterSpacing: 0.5,
//                   ),
//                 ),

//                 SizedBox(height: 40.h),
//                 _Card(
//                   padding: EdgeInsets.all(15.w),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Verify OTP',
//                         style: theme.textTheme.headlineSmall
//                             ?.copyWith(fontWeight: FontWeight.bold),
//                       ),
//                       SizedBox(height: 8.h),
//                       Text(
//                         'Enter the 6-digit code sent to +91 ${widget.mobileNumber}',
//                         style: theme.textTheme.bodyMedium,
//                       ),
//                       SizedBox(height: 32.h),

//                       /// 🔢 OTP Fields
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: List.generate(6, (index) {
//                           return SizedBox(
//                             width: 50.w,
//                             child: TextField(
//                               controller: _otpControllers[index],
//                               focusNode: _focusNodes[index],
//                               keyboardType: TextInputType.number,
//                               textAlign: TextAlign.center,
//                               maxLength: 1,
//                               inputFormatters: [
//                                 FilteringTextInputFormatter.digitsOnly,
//                               ],
//                               style: theme.textTheme.titleLarge
//                                   ?.copyWith(fontWeight: FontWeight.bold),
//                               decoration: InputDecoration(
//                                 contentPadding: EdgeInsets.zero,
//                                 counterText: '',
//                                 filled: true,
//                                 fillColor: scheme.surfaceVariant,
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(12.r),
//                                   borderSide: BorderSide.none,
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(12.r),
//                                   borderSide: BorderSide(
//                                     color: scheme.primary,
//                                     width: 2,
//                                   ),
//                                 ),
//                               ),
//                               onChanged: (value) {
//                                 if (value.isNotEmpty && index < 5) {
//                                   _focusNodes[index + 1].requestFocus();
//                                 } else if (value.isEmpty && index > 0) {
//                                   _focusNodes[index - 1].requestFocus();
//                                 }
//                               },
//                             ),
//                           );
//                         }),
//                       ),

//                       SizedBox(height: 32.h),

//                       /// ✅ Verify Button
//                       SizedBox(
//                         width: double.infinity,
//                         height: 56.h,
//                         child: ElevatedButton(
//                           onPressed: _isLoading ? null : _verifyOTP,
//                           child: _isLoading
//                               ? LoadingAnimationWidget.horizontalRotatingDots(
//                                   color: scheme.onPrimary,
//                                   size: 40,
//                                 )
//                               : const Text(
//                                   'Verify OTP',
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                         ),
//                       ),

//                       SizedBox(height: 24.h),

//                       /// 🔁 Resend
//                       Center(
//                         child: _canResend
//                             ? TextButton(
//                                 onPressed: _isLoading ? null : _resendOTP,
//                                 child: const Text('Resend OTP'),
//                               )
//                             : Text(
//                                 'Resend OTP in 00:${_secondsRemaining.toString().padLeft(2, '0')}',
//                                 style: theme.textTheme.bodySmall,
//                               ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// 🔹 Reusable Card
// class _Card extends StatelessWidget {
//   const _Card({
//     required this.child,
//     this.padding,
//   });

//   final Widget child;
//   final EdgeInsets? padding;

//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;

//     return Container(
//       padding: padding ?? EdgeInsets.all(24.w),
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         borderRadius: BorderRadius.circular(24.r),
//         boxShadow: [
//           BoxShadow(
//             color: scheme.shadow.withOpacity(0.15),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: child,
//     );
//   }
// }
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:flutter_animate/flutter_animate.dart'; // Add this package

import 'package:sure_wholesaler/core/constants/app_constants.dart';
import 'package:sure_wholesaler/core/constants/asset_constants.dart';
import 'package:sure_wholesaler/core/routing/app_router.dart';
import 'package:sure_wholesaler/core/services/notification_service.dart'; 

class OTPVerificationScreen extends StatefulWidget {
  final String mobileNumber;
  final String verificationId;

  const OTPVerificationScreen({
    super.key,
    required this.mobileNumber,
    required this.verificationId,
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _secondsRemaining = 50;
  bool _canResend = false;
  bool _isLoading = false;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() {
      _canResend = false;
      _secondsRemaining = 50;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        setState(() => _canResend = true);
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    _timer.cancel();
    super.dispose();
  }

  // UI Helper for individual OTP Box
  Widget _buildOTPBox(int index, ColorScheme scheme, ThemeData theme) {
    return SizedBox(
      width: 44.w,
      height: 56.h,
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        autofocus: index == 0,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: scheme.primary,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: scheme.surface,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide:
                BorderSide(color: scheme.outlineVariant.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty) {
            HapticFeedback.lightImpact();
            if (index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else {
              _focusNodes[index].unfocus();
              _verifyOTP();
            }
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    ).animate().scale(
        delay: (100 * index).ms, duration: 300.ms, curve: Curves.easeOutBack);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface.withValues(alpha: 0),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                constraints: BoxConstraints(maxWidth: 420.w),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AssetConstants.illuMobileApp,
                      height: 150.h,
                      fit: BoxFit.contain,
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1),

                    SizedBox(height: 8.h),

                    /// 🔹 Text Header
                    Column(
                      children: [
                        Text(
                          'Verification Code',
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        SizedBox(height: 12.h),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                            children: [
                              const TextSpan(text: 'We have sent the OTP to '),
                              TextSpan(
                                text: '${AppConfig.phonePrefix} ${widget.mobileNumber}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.onSurface),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms),

                    SizedBox(height: 32.h),

                    /// 🔢 OTP Grid
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                            6, (i) => _buildOTPBox(i, scheme, theme)),
                      ),
                    ),

                    SizedBox(height: 40.h),

                    /// ✅ Modern Verify Button
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25.r)),
                            elevation: 0,
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                          ),
                          onPressed: _isLoading ? null : _verifyOTP,
                          child: _isLoading
                              ? LoadingAnimationWidget.staggeredDotsWave(
                                  color: scheme.onPrimary, size: 30)
                              : const Text("Verify & Proceed",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 400.ms)
                          .shimmer(delay: 2.seconds),
                    ),

                    SizedBox(height: 24.h),

                    /// 🔁 Resend Logic with Animation
                    Center(
                      child: AnimatedSwitcher(
                        duration: 300.ms,
                        child: _canResend
                            ? TextButton.icon(
                                onPressed: _isLoading ? null : _resendOTP,
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text("Resend Code"),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.access_time,
                                      size: 16, color: scheme.outline),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Resend in 00:${_secondsRemaining.toString().padLeft(2, '0')}',
                                    style: theme.textTheme.bodyMedium
                                        ?.copyWith(color: scheme.outline),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Logic methods (_verifyOTP, _resendOTP) stay the same as your functional version
  // but ensure you add HapticFeedback.heavyImpact() on success/error.

  Future<void> _verifyOTP() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length != 6) return;

    setState(() => _isLoading = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: otp,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        
        await NotificationService.saveUserTokenToFireStore(user.uid);
        HapticFeedback.mediumImpact();
        if (mounted) await context.navigateAfterAuth();
      }
    } on FirebaseAuthException catch (e) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message ?? 'Invalid OTP')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOTP() async {
    if (!_canResend) return;

    setState(() => _isLoading = true);

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: "${AppConfig.phonePrefix}${widget.mobileNumber}",
      verificationCompleted: (_) {},
      verificationFailed: (FirebaseAuthException e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Resend failed')),
        );
      },
      codeSent: (_, __) {
        setState(() => _isLoading = false);
        _startTimer();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP resent successfully')),
        );
      },
      codeAutoRetrievalTimeout: (_) {},
      timeout: const Duration(seconds: 50),
    );
  }

//   Future<void> _verifyOTP() async {
//     final otp = _otpControllers.map((c) => c.text).join();

//     if (otp.length != 6) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter the complete OTP')),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final credential = PhoneAuthProvider.credential(
//         verificationId: widget.verificationId,
//         smsCode: otp,
//       );

//       await _auth.signInWithCredential(credential);

//       final user = _auth.currentUser;
//       if (user == null) return;

//       final doc = await _firestore.collection('Users').doc(user.uid).get();

//       if (!mounted) return;

//       await NotificationService.saveUserTokenToFireStore(user.uid);

//       context.go(AppRoutes.home);
//     } on FirebaseAuthException catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.message ?? 'Invalid OTP')),
//       );
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
}
