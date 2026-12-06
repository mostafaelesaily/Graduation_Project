import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:medlink/Core/Dialogs/error_dialog.dart';
import 'package:medlink/Core/Shared/auth_button.dart';
import 'package:medlink/Core/Shared/google_button.dart';
import 'package:medlink/Core/Shared/input_field.dart';
import 'package:medlink/Core/Style/colors_manager.dart';
import 'package:medlink/Core/Style/text_styles.dart';
import 'package:medlink/Core/Widgets/auth_scaffold.dart';
import 'package:medlink/Features/Auth/Data/models/register_request_model.dart';
import 'package:medlink/Features/Auth/Presentation/Signup/Cubit/signup_cubit.dart';
import 'package:medlink/Features/Auth/Presentation/Signup/Cubit/signup_state.dart';

enum AccountRole { patient, provider }

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _serviceTypeContorller = TextEditingController();
  final _idNumberController = TextEditingController();

  AccountRole _selectedRole = AccountRole.patient;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _serviceTypeContorller.dispose();
    _idNumberController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return '{field} is required'.trp({'field': field.tr});
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required'.tr;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address'.tr;
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required'.tr;
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters'.tr;
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password'.tr;
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match'.tr;
    }

    return null;
  }

  void _signUp() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRole == AccountRole.patient) {
      final model = RegisterRequestModel(
        accountRole: _selectedRole.name,
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
      );
      context.read<SignupCubit>().signup(model);
    }

    if (_selectedRole == AccountRole.provider) {
      final model = RegisterRequestModel(
        accountRole: _selectedRole.name,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        nationalIdNumber: _idNumberController.text.trim(),
      );
      context.pushNamed('signupProvider', extra: model);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      isCentered: false,
      logo: 'assets/logo/logo.png',
      title: 'Create Your Account'.tr,
      titleDescription: 'Choose your role to get started'.tr,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14.h,
          children: [
            // Account role selector
            Row(
              children: [
                Expanded(
                  child: _RoleCard(
                    title: 'Patient / User'.tr,
                    description: 'Find and book healthcare services'.tr,
                    icon: Icons.person,
                    selected: _selectedRole == AccountRole.patient,
                    onTap: () {
                      setState(() {
                        _selectedRole = AccountRole.patient;
                      });
                    },
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _RoleCard(
                    title: 'Provider'.tr,
                    description: 'Manage your services and reach more patients'.tr,
                    icon: Icons.medical_services_outlined,
                    selected: _selectedRole == AccountRole.provider,
                    onTap: () {
                      setState(() {
                        _selectedRole = AccountRole.provider;
                      });
                    },
                  ),
                ),
              ],
            ),

            SizedBox(height: 4.h),

            InputField(
              controller: _nameController,
              validator: (value) => _requiredValidator(value, 'Full name'),
              isRequired: true,
              labelText: 'Full Name'.tr,
              hintText: 'Enter your full name'.tr,
              icon: Icons.person_outline,
            ),

            if (_selectedRole == AccountRole.provider) ...[
              InputField(
                controller: _idNumberController,
                validator: (value) =>
                    _requiredValidator(value, 'National ID Number'),
                isRequired: true,
                labelText: 'National ID Number'.tr,
                hintText: '14-digit national ID'.tr,
                icon: Icons.credit_card_outlined,
              ),
            ],

            InputField(
              controller: _emailController,
              validator: _validateEmail,
              isRequired: true,
              labelText: 'Email Address'.tr,
              hintText: 'you@example.com'.tr,
              icon: Icons.email_outlined,
            ),

            InputField(
              controller: _phoneController,
              validator: (value) {
                final error = _requiredValidator(value, 'Phone number');

                if (error != null) return error;

                if (value!.trim().length < 7) {
                  return 'Enter a valid phone number'.tr;
                }

                return null;
              },
              isRequired: true,
              labelText: 'Phone Number'.tr,
              hintText: '+20 123 456 7890',
              icon: Icons.phone_outlined,
            ),

            InputField(
              controller: _passwordController,
              validator: _validatePassword,
              isRequired: true,
              labelText: 'Password'.tr,
              hintText: 'Create a strong password'.tr,
              isObsecure: !_isPasswordVisible,
              icon: Icons.lock_outline,
              issuffixShown: true,
            ),

            InputField(
              controller: _confirmPasswordController,
              validator: _validateConfirmPassword,
              isRequired: true,
              labelText: 'Confirm Password'.tr,
              hintText: 'Confirm your password'.tr,
              isObsecure: !_isConfirmPasswordVisible,
              icon: Icons.lock_outline,
              issuffixShown: true,
            ),

            SizedBox(height: 4.h),

            BlocConsumer<SignupCubit, SignupState>(
              listener: (context, state) {
                if (state.status == SignupStatus.success) {
                  context.goNamed('login');
                }

                if (state.status == SignupStatus.failure) {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return ErrorDialog(error: state.errorMessage.toString());
                    },
                  );
                }
              },
              builder: (context, state) {
                return AuthButton(
                  onPressed: _signUp,
                  text: state.status == SignupStatus.loading ? null : 'Sign Up'.tr,
                  icon: state.status == SignupStatus.loading
                      ? CircularProgressIndicator()
                      : null,
                );
              },
            ),

            if (_selectedRole == AccountRole.patient) ...[
              Stack(
                alignment: Alignment.center,
                children: [
                  const Divider(color: Color(0xffddecfa)),
                  Container(
                    color: ColorsManager.primaryBackgroundColor,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Text(
                      'OR'.tr,
                      style: TextStyles.fadedText.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
                ],
              ),

              GoogleButton(
                onPressed: () {
                  context.read<SignupCubit>().googleLogin();
                },
              ),
            ],

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Already have an account? '.tr,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorsManager.fadedText,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    context.goNamed('login');
                  },
                  child: Text(
                    'Log In'.tr,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = ColorsManager.primaryColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: selected ? primary : const Color(0xffe1e8f0),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? primary : const Color(0xfff6f9fc),
                    border: selected
                        ? null
                        : Border.all(color: const Color(0xffe1e8f0)),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? Colors.white : const Color(0xff183652),
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: selected ? primary : const Color(0xff183652),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              description,
              style: TextStyle(
                fontSize: 11.sp,
                height: 1.4,
                color: ColorsManager.fadedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
