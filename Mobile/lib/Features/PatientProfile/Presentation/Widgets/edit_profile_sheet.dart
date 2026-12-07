import 'package:medlink/Core/Localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medlink/Core/Shared/auth_button.dart';
import 'package:medlink/Core/Style/text_styles.dart';
import 'package:medlink/Features/PatientProfile/Domain/Entites/patient_profile.dart';
import 'package:medlink/Features/PatientProfile/Presentation/Cubit/patient_profile_cubit.dart';

/// Stays open until the profile is saved, so a rejected value is not lost.
/// Pops with true after a successful save.
class EditProfileSheet extends StatefulWidget {
  final PatientProfile profile;
  final PatientProfileCubit cubit;

  const EditProfileSheet({
    super.key,
    required this.profile,
    required this.cubit,
  });

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _userName;
  late final TextEditingController _phoneNumber;
  late final TextEditingController _language;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _userName = TextEditingController(text: widget.profile.userName);
    _phoneNumber = TextEditingController(text: widget.profile.phoneNumber);
    _language = TextEditingController(text: widget.profile.preferredLanguage);
  }

  @override
  void dispose() {
    _userName.dispose();
    _phoneNumber.dispose();
    _language.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final error = await widget.cubit.save(
      userName: _userName.text.trim(),
      phoneNumber: _phoneNumber.text.trim(),
      preferredLanguage: _language.text.trim(),
    );
    if (!mounted) return;

    if (error == null) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the fields above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12.h,
            children: [
              Text('Edit Profile'.tr, style: TextStyles.authTitle),
              _buildField(
                controller: _userName,
                label: 'Full name'.tr,
                maxLength: 100,
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Please enter your name'.tr
                    : null,
              ),
              _buildField(
                controller: _phoneNumber,
                label: 'Phone number'.tr,
                maxLength: 30,
                keyboardType: TextInputType.phone,
              ),
              _buildField(
                controller: _language,
                label: 'Preferred language'.tr,
                hint: 'English'.tr,
                maxLength: 20,
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Colors.red, fontSize: 13.sp),
                ),
              if (_saving)
                const Center(child: CircularProgressIndicator())
              else
                AuthButton(onPressed: _save, text: 'Save changes'.tr),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required int maxLength,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_saving,
      maxLength: maxLength,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
      ),
    );
  }
}
