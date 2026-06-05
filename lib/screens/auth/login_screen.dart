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
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Form(
              key: _formKey,
              child: Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.secondary, width: 1),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),
                      _buildHero(scheme),
                      SizedBox(height: 10.h),
                      _buildPhoneInput(scheme, theme),
                      SizedBox(height: 20.h),
                      _buildSubmitButton(scheme),
                      SizedBox(height: 50.h),
                      _buildFooter(scheme),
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
            final uri = Uri.parse(AppConfig.privacyPolicyUrl);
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

  Widget _buildHero(ColorScheme scheme) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(25.r),
          child: Image.asset(
            AssetConstants.appLogoCleanBg,
            width: 150.w,
            height: 150.w,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: 24.h),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1);
  }

  Widget _benefit(IconData icon, String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon),
          SizedBox(width: 12.w),
          Text(title),
        ],
      ),
    );
  }

  Widget _buildPhoneInput(ColorScheme scheme, ThemeData theme) {
    return AnimatedContainer(
      duration: 300.ms,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        color: scheme.surfaceContainerHighest,
        border: Border.all(
          color: _isFocused ? scheme.primary : Colors.transparent,
          width: 2,
        ),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.1),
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
        validator: (value) =>
            (value?.length != 10) ? 'Enter a valid 10-digit number' : null,
      ),
    ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1);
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
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
  }

  Widget _buildSubmitButton(ColorScheme scheme) {
    return Container(
      height: 58.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.r),
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primaryContainer],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: scheme.onPrimary,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.r),
          ),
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
            : Text(
                'Continue',
                style: TextStyle(
                  fontSize: 16.sp,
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

  Widget _buildFooter(ColorScheme scheme) {
    return Text.rich(
      TextSpan(
        text: 'By continuing, you agree to our ',
        style: TextStyle(fontSize: 12.sp, color: Colors.grey),
        children: [
          TextSpan(
            text: 'Terms',
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ).animate().fadeIn(delay: 600.ms);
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
