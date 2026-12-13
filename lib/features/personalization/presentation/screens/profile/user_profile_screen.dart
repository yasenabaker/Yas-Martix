import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/personalization/presentation/widgets/profile_menu.dart';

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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// Profile Picture
              SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    const CircularImage(
                      imageURL: YImageStrings.user,
                      width: 80,
                      height: 80,
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text("Change Profile Picture"),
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
                onPressed: () {},
                title: "Name",
                value: "Flutter Developer",
              ),
              ProfileMenu(
                onPressed: () {},
                title: "Username",
                value: "Tikno_21",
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
                onPressed: () {},
                title: "User ID",
                value: "4352",
                icon: Iconsax.copy,
              ),
              ProfileMenu(
                onPressed: () {},
                title: "E-mail",
                value: "support@gmail.com",
              ),
              ProfileMenu(
                onPressed: () {},
                title: "Phone Number",
                value: "+201145362718",
              ),
              ProfileMenu(onPressed: () {}, title: "Gender", value: "Male"),
              ProfileMenu(
                onPressed: () {},
                title: "Date Of Birth",
                value: "10 Oct, 1994",
              ),
              const Divider(),
              const SizedBox(height: YSizes.spaceBtwItems),

              /// Close Account Text Button
              TextButton(
                onPressed: () {},
                child: Text(
                  "Close Account",
                  style: TextStyle(color: YAppColors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
