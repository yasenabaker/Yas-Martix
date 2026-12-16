import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/chips/app_filter_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/media/image_picker_dialog.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/brands/cubit/brand_form_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Create and edit a brand (course video 99): name, categories (any
/// number), image, featured.
class BrandFormScreen extends StatefulWidget {
  const BrandFormScreen({super.key});

  @override
  State<BrandFormScreen> createState() => _BrandFormScreenState();
}

class _BrandFormScreenState extends State<BrandFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _image;
  late Set<String> _categoryIds;
  late bool _featured;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final original = context.read<BrandFormCubit>().original;
    _name = TextEditingController(text: original?.name ?? "");
    _image = original?.image ?? "";
    _categoryIds = {...?original?.categoryIds};
    _featured = original?.isFeatured ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate() || _image.isEmpty) return;
    context.read<BrandFormCubit>().save(
      name: _name.text,
      image: _image,
      categoryIds: _categoryIds,
      isFeatured: _featured,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BrandFormCubit>();
    final editing = cubit.isEditing;
    return AdminLayout(
      route: AdminRoutes.brands,
      title: editing ? "Update Brand" : "Create Brand",
      child: BlocConsumer<BrandFormCubit, BrandFormState>(
        listener: (context, state) {
          if (state.saved != null) {
            YLoaders.success(
              context,
              editing ? "Brand updated" : "Brand created",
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
              child: Form(
                key: _formKey,
                autovalidateMode: _submitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editing ? "Update Brand" : "Create New Brand",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    TextFormField(
                      controller: _name,
                      validator: cubit.validateName,
                      decoration: const InputDecoration(
                        labelText: "Brand Name",
                        prefixIcon: Icon(Iconsax.box),
                      ),
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    Text(
                      "Categories",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: YSizes.sm),
                    if (cubit.categories.isEmpty)
                      Text(
                        "No categories yet. Create categories first.",
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    else
                      Wrap(
                        spacing: YSizes.sm,
                        runSpacing: YSizes.sm,
                        children: [
                          for (final c in cubit.categories)
                            AppFilterChip(
                              label: c.name,
                              selected: _categoryIds.contains(c.id),
                              onSelected: (selected) => setState(
                                () => selected
                                    ? _categoryIds.add(c.id)
                                    : _categoryIds.remove(c.id),
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    ImageChooserField(
                      label: "Brand Logo",
                      value: _image,
                      folder: AdminImageLibrary.brandIcons,
                      onChanged: (path) => setState(() => _image = path),
                      errorText: _submitted && _image.isEmpty
                          ? "Choose an image."
                          : null,
                    ),
                    const SizedBox(height: YSizes.spaceBtwItems),
                    CheckboxListTile(
                      value: _featured,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text("Featured"),
                      subtitle: const Text(
                        "Shown in the app's featured brands",
                      ),
                      onChanged: (value) =>
                          setState(() => _featured = value ?? false),
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    AppButton(
                      text: editing ? "Update" : "Create",
                      isLoading: state.isSaving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
