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
import 'package:medlink/Features/Auth/Presentation/Login/Cubit/login_cubit.dart';
import 'package:medlink/Features/Auth/Presentation/Login/Cubit/login_state.dart';

class LoginScreen extends StatefulWidget {
  new({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool isChecked = false;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      isCentered: true,
      logo: 'assets/logo/logo.png',
      title: 'Welcome Back'.tr,
      titleDescription: 'Log in to manage your health appointments and records'.tr,
      child: Form(
        key: _formKey,
        child: Column(
          spacing: 14.w,
          children: [
            InputField(
              controller: _emailController,
              validator: (value) {
                if (value == null || value == '') {
                  return 'Email is required'.tr;
                }
                return null;
              },
              isRequired: true,
              labelText: 'Email Address'.tr,
              hintText: 'Enter your Email'.tr,
              icon: Icons.email_outlined,
            ),
            InputField(
              controller: _passwordController,
              validator: (value) {
                if (value == null || value == '') {
                  return 'Password is required'.tr;
                }
                return null;
              },
              isRequired: true,
              labelText: 'Password'.tr,
              hintText: 'Enter your Password'.tr,
              isObsecure: true,
              icon: Icons.lock_outline,
              issuffixShown: true,
            ),
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: .start,
                  spacing: 8.w,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          isChecked = !isChecked;
                        });
                      },
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: isChecked
                              ? ColorsManager.primaryColor
                              : Colors.white,
                          border: Border.all(color: ColorsManager.primaryColor),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: isChecked
                            ? const Icon(
                                Icons.check,
                                size: 11,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                    Text('Remember me'.tr, style: TextStyle(fontSize: 11)),
                  ],
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: Size(0, 16),
                    maximumSize: Size(double.infinity, 16),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {},
                  child: Text(
                    'Forgot Password?'.tr,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: .bold,
                      color: ColorsManager.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            BlocConsumer<LoginCubit, LoginState>(
              listener: (context, state) {
                if (state.status == LoginStatus.success) {
                  context.goNamed('home');
                }

                if (state.status == LoginStatus.failure) {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return ErrorDialog(
                        error: state.errorMessage?['message'].toString(),
                      );
                    },
                  );
                }
              },
              builder: (context, state) {
                return AuthButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      context.read<LoginCubit>().login(
                        email: _emailController.text,
                        password: _passwordController.text,
                      );
                    }
                  },
                  text: state.status == LoginStatus.loading ? null : 'Log in'.tr,
                  icon: state.status == LoginStatus.loading
                      ? CircularProgressIndicator()
                      : null,
                );
              },
            ),
            Stack(
              alignment: .center,
              children: [
                Divider(color: Color(0xffddecfa)),
                Container(
                  color: ColorsManager.primaryBackgroundColor,
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'OR'.tr,
                    style: TextStyles.fadedText.copyWith(
                      fontWeight: .bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            GoogleButton(
              onPressed: () {
                context.read<LoginCubit>().googleLogin();
              },
            ),

            Row(
              mainAxisAlignment: .center,
              children: [
                Text(
                  'Don\'t have an account? '.tr,
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorsManager.fadedText,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: Size(0, 16),
                    maximumSize: Size(double.infinity, 16),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    context.goNamed('signup');
                  },
                  child: Text(
                    'Sign Up'.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: .bold,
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
