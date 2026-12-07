import 'package:medlink/Core/Localization/app_language.dart';
import 'package:medlink/Core/Localization/language_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:medlink/Core/Style/text_styles.dart';

class AuthScaffold extends StatelessWidget {
  final logo;
  final String title, titleDescription;
  final bool? isCentered;
  final Widget child;
  const new({
    super.key,
    required this.logo,
    required this.title,
    required this.titleDescription,
    required this.child,
    this.isCentered,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: .stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 24.w,
                  bottom: 12.w,
                ),
                child: Column(
                  children: [
                    Column(
                      spacing: 20.w,
                      children: [
                        const Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: LanguageButton(),
                        ),
                        Column(
                          children: [
                            SizedBox(
                              width: 340.w,
                              height: 50.w,
                              child: Image.asset(logo),
                            ),
                            Text(
                              'Your Health, Our Connection.'.tr,
                              style: TextStyles.fadedText,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: isCentered == true
                              ? .start
                              : .center,
                          children: [
                            Column(
                              crossAxisAlignment: isCentered == true
                                  ? .start
                                  : .center,
                              children: [
                                Text(title, style: TextStyles.authTitle),
                                Text(
                                  titleDescription,
                                  style: TextStyles.fadedText,
                                ),
                              ],
                            ),
                          ],
                        ),

                        child,
                      ],
                    ),
                  ],
                ),
              ),
              SvgPicture.asset(
                'assets/svgs/auth_svg.svg',
                width: double.infinity,
                height: MediaQuery.sizeOf(context).width * 941 / 1672,
                fit: BoxFit.fill,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
