import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/edit_value_dialog.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/profile_menu.dart';

/// E-mail and phone number.
class PersonalInformationSection extends StatelessWidget {
  final UserModel user;

  const PersonalInformationSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
          onPressed: () => EditValueDialog.show(
            context,
            title: "Phone Number",
            initialValue: user.phoneNumber,
            validator: YValidator.validatePhoneNumber,
            onSave: (v) =>
                context.read<AuthCubit>().updateProfile(phoneNumber: v),
          ),
        ),
      ],
    );
  }
}
