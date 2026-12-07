import 'package:flutter/material.dart';
import 'package:medlink/Core/Localization/app_language.dart';
import 'package:medlink/Core/Style/colors_manager.dart';

/// Switches between English and Arabic. Shows the language it switches to.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: AppLanguage.toggle,
      icon: const Icon(Icons.language, size: 18),
      label: Text(AppLanguage.isArabic ? 'English' : 'العربية'),
      style: TextButton.styleFrom(foregroundColor: ColorsManager.primaryColor),
    );
  }
}
