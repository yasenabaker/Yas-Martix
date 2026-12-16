import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/account_settings_section.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/app_settings_section.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/help_legal_section.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/settings_header.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/sign_out_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Header with the user profile
            SettingsHeader(),

            /// Body
            Padding(
              padding: EdgeInsets.all(YSizes.defaultSpace),
              child: Column(
                children: [
                  AccountSettingsSection(),
                  SizedBox(height: YSizes.spaceBtwSections),
                  AppSettingsSection(),
                  SizedBox(height: YSizes.spaceBtwSections),
                  HelpLegalSection(),
                  SizedBox(height: YSizes.spaceBtwSections),
                  SignOutButton(outlined: true),
                  SizedBox(height: YSizes.spaceBtwSections * 2.5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
