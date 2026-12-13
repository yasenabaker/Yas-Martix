import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

/// Reload data and the on/off app preferences.
/// The switches are UI-only for now, so local state is enough.
class AppSettingsSection extends StatefulWidget {
  const AppSettingsSection({super.key});

  @override
  State<AppSettingsSection> createState() => _AppSettingsSectionState();
}

class _AppSettingsSectionState extends State<AppSettingsSection> {
  bool _geolocation = true;
  bool _safeMode = false;
  bool _hdImages = false;

  void _reloadCatalog() {
    context.read<CatalogCubit>().loadCatalog();
    YHelperFunctions.showSnackBar(context, "Store catalogue reloaded");
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionHeading(title: "App Settings", showSectionButton: false),
        const SizedBox(height: YSizes.spaceBtwItems),

        SettingsMenuTile(
          title: "Load Data",
          subTitle: "Reload the store catalogue",
          icon: Iconsax.document_upload,
          onTap: _reloadCatalog,
        ),
        _SwitchTile(
          title: "Geolocation",
          subTitle: "Set recommendation based on location",
          icon: Iconsax.location,
          value: _geolocation,
          onChanged: (value) => setState(() => _geolocation = value),
        ),
        _SwitchTile(
          title: "Safe Mode",
          subTitle: "Search result is safe for all apps",
          icon: Iconsax.security_user,
          value: _safeMode,
          onChanged: (value) => setState(() => _safeMode = value),
        ),
        _SwitchTile(
          title: "HD Image Quality",
          subTitle: "Set image quality to be seen",
          icon: Iconsax.image,
          value: _hdImages,
          onChanged: (value) => setState(() => _hdImages = value),
        ),
      ],
    );
  }
}

/// A settings tile with a switch; tapping the whole tile toggles it.
class _SwitchTile extends StatelessWidget {
  final String title, subTitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsMenuTile(
      title: title,
      subTitle: subTitle,
      icon: icon,
      onTap: () => onChanged(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
