import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:sure_wholesaler/core/constants/app_constants.dart';
import 'package:sure_wholesaler/core/constants/asset_constants.dart';
import 'package:sure_wholesaler/core/routing/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _focusNode = FocusNode();

  bool _isLoading = false;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode
        .addListener(() => setState(() => _isFocused = _focusNode.hasFocus));
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: _buildAppBar(scheme),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Container(
                  constraints: BoxConstraints(maxWidth: 420.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 28.h,
                  ),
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
                        AssetConstants.illuOnlineOrdering,
                        height: 160.h,
                        fit: BoxFit.contain,
                      ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1),
                      SizedBox(height: 8.h),
                      Column(
                        children: [
                          Text(
                            AppConfig.appName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: scheme.primary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            AppConfig.tagline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                          .animate()
                          .slideY(begin: 0.3, curve: Curves.easeOutQuad)
                          .fade(),
                      SizedBox(height: 28.h),
                      AnimatedContainer(
                        duration: 300.ms,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25.r),
                          boxShadow: _isFocused
                              ? [
                                  BoxShadow(
                                    color: scheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [],
                        ),
                        child: TextFormField(
                          controller: _mobileController,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _FirstDigitAllowedFormatter(),
                          ],
                          decoration: _buildInputDecoration(scheme, theme),
                          validator: (value) => (value?.length != 10)
                              ? 'Enter a valid 10-digit number'
                              : null,
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),
                      SizedBox(height: 32.h),
                      _buildSubmitButton(scheme),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ColorScheme scheme) {
    return AppBar(
      backgroundColor: scheme.surface.withValues(alpha: 0),
      elevation: 0,
      actions: [
        _appBarAction(
          Icons.help_outline,
          scheme,
          () => context.push(AppRoutes.helpSupport),
        ),
        _appBarAction(
          Icons.privacy_tip_outlined,
          scheme,
          () => context.push(AppRoutes.privacyPolicy),
        ),
        _appBarAction(
          Icons.description_outlined,
          scheme,
          () async {
            final uri = Uri.parse('https://surewholesaler.com/terms');
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
        ),
        SizedBox(width: 8.w),
      ],
    );
  }

  Widget _appBarAction(
    IconData icon,
    ColorScheme scheme,
    VoidCallback? onPressed,
  ) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: scheme.primary.withValues(alpha: 0.7),
        size: 22,
      ),
    );
  }

  InputDecoration _buildInputDecoration(ColorScheme scheme, ThemeData theme) {
    return InputDecoration(
      hintText: 'Mobile Number',
      counterText: '',
      prefixIcon: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConfig.phonePrefix,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: scheme.primary,
              ),
            ),
            SizedBox(width: 8.w),
            Container(width: 1.5, height: 20, color: scheme.outlineVariant),
          ],
        ),
      ),
      filled: true,
      fillColor: _isFocused
          ? scheme.surface
          : scheme.surfaceContainerHighest.withValues(alpha: 0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25.r),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25.r),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25.r),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    );
  }

  Widget _buildSubmitButton(ColorScheme scheme) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.r),
          ),
          elevation: 4,
          shadowColor: scheme.primary.withValues(alpha: 0.4),
        ),
        onPressed: _isLoading ? null : _handleLogin,
        child: _isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: scheme.onPrimary,
                ),
              )
            : const Text(
                'Get OTP',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
      ),
    ).animate(target: _isLoading ? 0 : 1).shimmer(
          duration: 2.seconds,
          color: scheme.onPrimary.withValues(alpha: 0.24),
        );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }
    HapticFeedback.lightImpact();
    _sendOTP();
  }

  Future<void> _sendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final mobile = _mobileController.text.trim();

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: '${AppConfig.phonePrefix}$mobile',
      verificationCompleted: (_) {
        setState(() => _isLoading = false);
      },
      verificationFailed: (e) {
        setState(() => _isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Verification failed')),
        );
      },
      codeSent: (verificationId, _) {
        setState(() => _isLoading = false);

        context.pushReplacement(
          AppRoutes.otpVerification,
          extra: {
            'mobileNumber': mobile,
            'verificationId': verificationId,
          },
        );
      },
      codeAutoRetrievalTimeout: (_) {
        setState(() => _isLoading = false);
      },
    );
  }
}

class _FirstDigitAllowedFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    return RegExp(r'^[06789]').hasMatch(text) ? newValue : oldValue;
  }
}
