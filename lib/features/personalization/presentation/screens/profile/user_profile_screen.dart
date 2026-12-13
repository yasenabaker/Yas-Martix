import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/profile_menu.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  /// Small dialog to edit one text value.
  Future<void> _editValue(
    BuildContext context, {
    required String title,
    required String initialValue,
    required String? Function(String?) validator,
    required void Function(String value) onSave,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Edit $title"),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            validator: validator,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              onSave(controller.text.trim());
              Navigator.of(dialogContext).pop();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();

    return Scaffold(
      /// App Bar
      appBar: CustomAppBar(
        title: Text(
          "Profile",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        showBackArrow: true,
      ),

      /// Body
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user = state.user;
          if (user == null) return const SizedBox.shrink();

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(YSizes.defaultSpace),
              child: Column(
                children: [
                  /// Profile Picture
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        CircularImage(
                          imageURL: user.image,
                          width: 80,
                          height: 80,
                        ),
                        TextButton(
                          onPressed: () => YHelperFunctions.showSnackBar(
                            context,
                            "Changing the photo is coming in the next version",
                          ),
                          child: const Text("Change Profile Picture"),
                        ),
                      ],
                    ),
                  ),

                  /// Details
                  const SizedBox(height: YSizes.spaceBtwItems / 2),
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  const SectionHeading(
                    title: "Profile Information",
                    showSectionButton: false,
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  ProfileMenu(
                    title: "First Name",
                    value: user.firstName,
                    onPressed: () => _editValue(
                      context,
                      title: "First Name",
                      initialValue: user.firstName,
                      validator: (v) =>
                          YValidator.validateEmptyText("First name", v),
                      onSave: (v) => authCubit.updateProfile(firstName: v),
                    ),
                  ),
                  ProfileMenu(
                    title: "Last Name",
                    value: user.lastName,
                    onPressed: () => _editValue(
                      context,
                      title: "Last Name",
                      initialValue: user.lastName,
                      validator: (v) =>
                          YValidator.validateEmptyText("Last name", v),
                      onSave: (v) => authCubit.updateProfile(lastName: v),
                    ),
                  ),
                  ProfileMenu(
                    title: "Username",
                    value: user.userName,
                    icon: Iconsax.copy,
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: user.userName),
                      );
                      if (context.mounted) {
                        YHelperFunctions.showSnackBar(
                          context,
                          "Username copied",
                        );
                      }
                    },
                  ),

                  const SizedBox(height: YSizes.spaceBtwItems / 2),
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  /// User Info Heading
                  const SectionHeading(
                    title: "Personal Information",
                    showSectionButton: false,
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  ProfileMenu(
                    title: "E-mail",
                    value: user.email,
                    icon: Iconsax.sms,
                    onPressed: () {},
                  ),
                  ProfileMenu(
                    title: "Phone Number",
                    value: user.phoneNumber,
                    onPressed: () => _editValue(
                      context,
                      title: "Phone Number",
                      initialValue: user.phoneNumber,
                      validator: YValidator.validatePhoneNumber,
                      onSave: (v) => authCubit.updateProfile(phoneNumber: v),
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  /// Sign out
                  TextButton(
                    onPressed: () {
                      authCubit.logout();
                      YHelperFunctions.navigateAndRemoveUntil(
                        context,
                        AppRoutes.loginScreen,
                      );
                    },
                    child: const Text(
                      "Sign Out",
                      style: TextStyle(color: YAppColors.red),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
