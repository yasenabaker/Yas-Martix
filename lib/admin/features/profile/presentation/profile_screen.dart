import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/helpers/masking.dart';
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
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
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

  Future<void> _pickPicture(ProfileCubit cubit) async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    final problem = MediaRepository.problemWith(file.name, bytes.length);
    if (problem != null) {
      if (mounted) YLoaders.error(context, "Not uploaded", message: problem);
      return;
    }
    await cubit.uploadPicture(file.name, bytes);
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
          final picture = AdminCard(
            padding: const EdgeInsets.all(YSizes.lg),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 64,
                      backgroundImage: AppImage.provider(user.image),
                    ),
                    if (cubit.canUpload)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: IconButton.filled(
                          tooltip: "Change picture",
                          onPressed: state.isUploading
                              ? null
                              : () => _pickPicture(cubit),
                          icon: state.isUploading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Iconsax.camera),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: YSizes.spaceBtwItems),
                Text(
                  user.fullName,
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                Text(
                  Masking.email(user.email),
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: YSizes.xs),
                Text("Admin", style: textTheme.labelMedium),
              ],
            ),
          );
          final details = AdminCard(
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
                  controller: TextEditingController(
                    text: Masking.email(user.email),
                  ),
                  decoration: const InputDecoration(
                    labelText: "E-Mail",
                    helperText: "The sign-in email can't be changed here.",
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
          );
          final password = AdminCard(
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
          );
          // As in the course: the picture on the left, the details on the
          // right; one column on smaller screens.
          return AdminBreakpoints.isDesktop(context)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: picture),
                    const SizedBox(width: YSizes.spaceBtwSections),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          details,
                          const SizedBox(height: YSizes.spaceBtwSections),
                          password,
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    picture,
                    const SizedBox(height: YSizes.spaceBtwSections),
                    details,
                    const SizedBox(height: YSizes.spaceBtwSections),
                    password,
                  ],
                );
        },
      ),
    );
  }
}
