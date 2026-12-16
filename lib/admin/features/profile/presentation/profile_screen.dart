import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/admin/features/profile/cubit/profile_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// The admin's own profile (course video 112).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _first, _last, _userName, _phone;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileCubit>().state.user;
    _first = TextEditingController(text: user.firstName);
    _last = TextEditingController(text: user.lastName);
    _userName = TextEditingController(text: user.userName);
    _phone = TextEditingController(text: user.phoneNumber);
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _userName, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final textTheme = Theme.of(context).textTheme;
    return AdminLayout(
      route: AdminRoutes.profile,
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Not saved", message: state.errorMessage);
          } else if (state.doneMessage.isNotEmpty) {
            YLoaders.success(context, state.doneMessage);
            context.read<AdminAuthCubit>().adminUpdated(state.user);
          }
        },
        builder: (context, state) {
          final user = state.user;
          return Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminCard(
                    padding: const EdgeInsets.all(YSizes.lg),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: AppImage.provider(user.image),
                        ),
                        const SizedBox(width: YSizes.spaceBtwItems),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.fullName, style: textTheme.titleLarge),
                              Text(user.email, style: textTheme.bodyMedium),
                              const SizedBox(height: YSizes.xs),
                              Text("Admin", style: textTheme.labelMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),
                  AdminCard(
                    padding: const EdgeInsets.all(YSizes.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Profile Details", style: textTheme.titleLarge),
                        const SizedBox(height: YSizes.spaceBtwSections),
                        Wrap(
                          spacing: YSizes.spaceBtwItems,
                          runSpacing: YSizes.spaceBtwInputFields,
                          children: [
                            for (final (controller, label, icon) in [
                              (_first, "First Name", Iconsax.user),
                              (_last, "Last Name", Iconsax.user),
                              (_userName, "Username", Iconsax.user_edit),
                              (_phone, "Phone Number", Iconsax.call),
                            ])
                              SizedBox(
                                width: AdminBreakpoints.isMobile(context)
                                    ? double.infinity
                                    : 270,
                                child: TextField(
                                  controller: controller,
                                  decoration: InputDecoration(
                                    labelText: label,
                                    prefixIcon: Icon(icon),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: YSizes.spaceBtwInputFields),
                        TextField(
                          enabled: false,
                          controller: TextEditingController(text: user.email),
                          decoration: const InputDecoration(
                            labelText: "E-Mail",
                            helperText:
                                "The sign-in email can't be changed here.",
                            prefixIcon: Icon(Iconsax.direct),
                          ),
                        ),
                        const SizedBox(height: YSizes.spaceBtwSections),
                        AppButton(
                          text: "Update Profile",
                          isLoading: state.isSaving,
                          onPressed: () => cubit.save(
                            firstName: _first.text,
                            lastName: _last.text,
                            userName: _userName.text,
                            phoneNumber: _phone.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),
                  AdminCard(
                    padding: const EdgeInsets.all(YSizes.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Password", style: textTheme.titleLarge),
                        const SizedBox(height: YSizes.xs),
                        Text(
                          "We email you a link to choose a new password.",
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: YSizes.spaceBtwItems),
                        SizedBox(
                          width: 280,
                          child: OutlinedButton.icon(
                            onPressed: state.isSendingReset
                                ? null
                                : cubit.sendPasswordReset,
                            icon: const Icon(Iconsax.password_check),
                            label: const Text("Send reset email"),
                          ),
                        ),
                      ],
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
