import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/media/image_picker_dialog.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/categories/cubit/category_form_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Create and edit a category (course video 96). Returns the saved
/// category to the table when it closes.
class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({super.key});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _image;
  late String _banner;
  late String _parentId;
  late bool _featured;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final original = context.read<CategoryFormCubit>().original;
    _name = TextEditingController(text: original?.name ?? "");
    _image = original?.image ?? "";
    _banner = original?.banner ?? "";
    _parentId = original?.parentId ?? "";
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
    context.read<CategoryFormCubit>().save(
      name: _name.text,
      image: _image,
      banner: _banner,
      parentId: _parentId,
      isFeatured: _featured,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryFormCubit>();
    final editing = cubit.isEditing;
    return AdminLayout(
      route: AdminRoutes.categories,
      title: editing ? "Update Category" : "Create Category",
      child: BlocConsumer<CategoryFormCubit, CategoryFormState>(
        listener: (context, state) {
          if (state.saved != null) {
            YLoaders.success(
              context,
              editing ? "Category updated" : "Category created",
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
                      editing ? "Update Category" : "Create New Category",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    TextFormField(
                      controller: _name,
                      validator: cubit.validateName,
                      decoration: const InputDecoration(
                        labelText: "Category Name",
                        prefixIcon: Icon(Iconsax.category),
                      ),
                    ),
                    const SizedBox(height: YSizes.spaceBtwInputFields),
                    DropdownButtonFormField<String>(
                      initialValue: _parentId,
                      isExpanded: true,
                      icon: const Icon(Iconsax.arrow_down_1),
                      decoration: const InputDecoration(
                        labelText: "Parent Category",
                        prefixIcon: Icon(Iconsax.bezier),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: "",
                          child: Text("None (top level)"),
                        ),
                        for (final c in cubit.parentOptions)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (value) =>
                          setState(() => _parentId = value ?? ""),
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                    ImageChooserField(
                      label: "Category Image",
                      value: _image,
                      folder: AdminImageLibrary.categoryIcons,
                      onChanged: (path) => setState(() => _image = path),
                      errorText: _submitted && _image.isEmpty
                          ? "Choose an image."
                          : null,
                    ),
                    const SizedBox(height: YSizes.spaceBtwItems),
                    ImageChooserField(
                      label: "Banner (optional)",
                      value: _banner,
                      folder: AdminImageLibrary.banners,
                      onChanged: (path) => setState(() => _banner = path),
                    ),
                    const SizedBox(height: YSizes.spaceBtwItems),
                    CheckboxListTile(
                      value: _featured,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text("Featured"),
                      subtitle: const Text("Shown on the app's home screen"),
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
