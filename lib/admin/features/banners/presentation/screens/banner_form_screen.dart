import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/media/image_picker_dialog.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/banners/cubit/banner_form_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// Create and edit a banner (course video 111): picture, where a tap
/// leads (any brand or category too), active.
class BannerFormScreen extends StatefulWidget {
  const BannerFormScreen({super.key});

  @override
  State<BannerFormScreen> createState() => _BannerFormScreenState();
}

class _BannerFormScreenState extends State<BannerFormScreen> {
  late String _image;
  late String _target;
  late bool _active;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<BannerFormCubit>();
    final original = cubit.original;
    _image = original?.image ?? "";
    _target = cubit.targets.containsKey(original?.target)
        ? original!.target
        : "";
    _active = original?.active ?? true;
  }

  Future<void> _pick() async {
    final path = await pickImage(
      context,
      folder: AdminImageLibrary.banners,
      title: "Choose a banner",
      current: _image,
    );
    if (path != null) setState(() => _image = path);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BannerFormCubit>();
    final editing = cubit.isEditing;
    final textTheme = Theme.of(context).textTheme;
    return AdminLayout(
      route: AdminRoutes.banners,
      title: editing ? "Update Banner" : "Create Banner",
      child: BlocConsumer<BannerFormCubit, BannerFormState>(
        listener: (context, state) {
          if (state.saved != null) {
            YLoaders.success(
              context,
              editing ? "Banner updated" : "Banner created",
            );
            Navigator.of(context).pop(state.saved);
          } else if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Not saved", message: state.errorMessage);
          }
        },
        builder: (context, state) => Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AdminCard(
              padding: const EdgeInsets.all(YSizes.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    editing ? "Update Banner" : "Create New Banner",
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),
                  Semantics(
                    button: true,
                    label: "Choose banner image",
                    child: InkWell(
                      onTap: _pick,
                      borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              YSizes.cardRadiusMd,
                            ),
                            border: Border.all(
                              color: _submitted && _image.isEmpty
                                  ? YAppColors.error
                                  : YAppColors.grey,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _image.isEmpty
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Iconsax.gallery_add, size: 40),
                                    SizedBox(height: YSizes.sm),
                                    Text("Choose image (16:9)"),
                                  ],
                                )
                              : Image(
                                  image: AppImage.provider(_image),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),
                  ),
                  if (_image.isNotEmpty)
                    TextButton.icon(
                      onPressed: _pick,
                      icon: const Icon(Iconsax.gallery_edit),
                      label: const Text("Change image"),
                    ),
                  const SizedBox(height: YSizes.spaceBtwSections),
                  DropdownButtonFormField<String>(
                    initialValue: _target,
                    isExpanded: true,
                    icon: const Icon(Iconsax.arrow_down_1),
                    decoration: const InputDecoration(
                      labelText: "Opens",
                      prefixIcon: Icon(Iconsax.link),
                    ),
                    items: [
                      for (final e in cubit.targets.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => setState(() => _target = v ?? ""),
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  SwitchListTile(
                    value: _active,
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Active"),
                    subtitle: const Text("Shown on the app's home screen"),
                    onChanged: (v) => setState(() => _active = v),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),
                  AppButton(
                    text: editing ? "Update" : "Create",
                    isLoading: state.isSaving,
                    onPressed: () {
                      setState(() => _submitted = true);
                      cubit.save(
                        image: _image,
                        target: _target,
                        active: _active,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
