import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:sure_wholesaler/models/UserModel.dart';
import 'package:sure_wholesaler/notifiers/user_notifier.dart';

class EditProfileFormWidget extends ConsumerStatefulWidget {
  const EditProfileFormWidget({super.key});

  @override
  ConsumerState<EditProfileFormWidget> createState() =>
      _EditProfileFormWidgetState();
}

class _EditProfileFormWidgetState extends ConsumerState<EditProfileFormWidget> {
  final _formKey = GlobalKey<FormState>();

  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();

  bool _isLoading = false;

  UserModel? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final user = await ref.read(userProvider.notifier).getUserById(uid);

    if (user != null && mounted) {
      currentUser = user;

      _userNameController.text = user.userName;
      _emailController.text = user.email;
      _mobileController.text = user.mobileNo;

      setState(() {});
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final notifier = ref.read(userProvider.notifier);

    await notifier.updateUser(
      userName: _userNameController.text.trim(),
      email: _emailController.text.trim(),
      mobileNo: _mobileController.text.trim(),
    );

    if (mounted) {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: const Text("Profile updated successfully"),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: CustomScrollView(
        slivers: [
          /// ─────────────────────────────────────────────
          /// APP BAR
          /// ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 250.h,
            pinned: true,
            elevation: 0,
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: EdgeInsets.only(left: 12.w),
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_back,
                  color: scheme.onSurface,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.primary.withOpacity(0.08),
                      scheme.primaryContainer.withOpacity(0.16),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(34),
                    bottomRight: Radius.circular(34),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 10.h),

                        /// Icon
                        Container(
                          height: 78.w,
                          width: 78.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.primary.withOpacity(0.12),
                            border: Border.all(
                              color: scheme.primary.withOpacity(0.15),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: scheme.primary,
                            size: 40.sp,
                          ),
                        ),

                        SizedBox(height: 18.h),

                        /// Title
                        Text(
                          "Edit Profile",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.3,
                          ),
                        ),

                        SizedBox(height: 6.h),

                        /// Subtitle
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18.w),
                          child: Text(
                            "Update your personal information and account details",
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),

                        SizedBox(height: 22.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// ─────────────────────────────────────────────
          /// FORM SECTION
          /// ─────────────────────────────────────────────
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              18.w,
              24.h,
              18.w,
              40.h,
            ),
            sliver: SliverToBoxAdapter(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      enabled: true,
                      controller: _userNameController,
                      icon: Icons.person_outline_rounded,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 18.h),

                    _buildTextField(
                      label: 'Email Address',
                      hint: 'your@email.com',
                      enabled: true,
                      controller: _emailController,
                      icon: Icons.email_outlined,
                    ),

                    SizedBox(height: 18.h),

                    _buildTextField(
                      label: 'Mobile Number',
                      hint: 'Your mobile number',
                      enabled: false,
                      controller: _mobileController,
                      icon: Icons.phone_android_rounded,
                    ),

                    SizedBox(height: 34.h),

                    /// SAVE BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 56.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                        ),
                        onPressed: _isLoading ? null : _save,
                        child: _isLoading
                            ? LoadingAnimationWidget.horizontalRotatingDots(
                                color: scheme.onPrimary,
                                size: 28,
                              )
                            : Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 16.sp,
                          color: scheme.onSurfaceVariant,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Your information is secure',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required bool enabled,
    required String hint,
    TextEditingController? controller,
    IconData? icon,
    String? Function(String?)? validator,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          enabled: enabled,
          controller: controller,
          validator: validator,
          style: TextStyle(fontSize: 14.sp),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null
                ? Icon(
                    icon,
                    color: scheme.primary,
                  )
                : null,
            filled: true,
            fillColor: scheme.surfaceContainerHighest.withOpacity(0.45),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 18.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22.r),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22.r),
              borderSide: BorderSide(
                color: scheme.outlineVariant.withOpacity(0.4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22.r),
              borderSide: BorderSide(
                color: scheme.primary,
                width: 1.8,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22.r),
              borderSide: BorderSide(
                color: scheme.outlineVariant.withOpacity(0.2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
