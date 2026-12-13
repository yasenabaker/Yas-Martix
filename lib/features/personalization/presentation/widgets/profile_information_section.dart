import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/edit_value_dialog.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/profile_menu.dart';

/// First name, last name and username.
class ProfileInformationSection extends StatelessWidget {
  final UserModel user;

  const ProfileInformationSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();

    return Column(
      children: [
        const SectionHeading(
          title: "Profile Information",
          showSectionButton: false,
        ),
        const SizedBox(height: YSizes.spaceBtwItems),

        ProfileMenu(
          title: "First Name",
          value: user.firstName,
          onPressed: () => EditValueDialog.show(
            context,
            title: "First Name",
            initialValue: user.firstName,
            validator: (v) => YValidator.validateEmptyText("First name", v),
            onSave: (v) => authCubit.updateProfile(firstName: v),
          ),
        ),
        ProfileMenu(
          title: "Last Name",
          value: user.lastName,
          onPressed: () => EditValueDialog.show(
            context,
            title: "Last Name",
            initialValue: user.lastName,
            validator: (v) => YValidator.validateEmptyText("Last name", v),
            onSave: (v) => authCubit.updateProfile(lastName: v),
          ),
        ),
        ProfileMenu(
          title: "Username",
          value: user.userName,
          icon: Iconsax.copy,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: user.userName));
            if (context.mounted) {
              YHelperFunctions.showSnackBar(context, "Username copied");
            }
          },
        ),
      ],
    );
  }
}
