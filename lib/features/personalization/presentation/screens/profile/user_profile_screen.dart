import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/personal_information_section.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/profile_information_section.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/profile_picture.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/sign_out_button.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  ProfilePicture(image: user.image),
                  const SizedBox(height: YSizes.spaceBtwItems / 2),
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  /// Name & Username
                  ProfileInformationSection(user: user),
                  const SizedBox(height: YSizes.spaceBtwItems / 2),
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  /// E-mail & Phone
                  PersonalInformationSection(user: user),
                  const Divider(),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  /// Sign Out
                  const SignOutButton(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
