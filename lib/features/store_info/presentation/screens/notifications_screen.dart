import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

/// Which messages the customer wants, saved per account on this device.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  /// (key, title, subtitle, icon, on by default)
  static const topics = [
    (
      "orders",
      "Order Updates",
      "When an order is confirmed, shipped or delivered",
      Iconsax.box,
      true,
    ),
    (
      "offers",
      "Offers & Promo Codes",
      "Sales and codes made for you",
      Iconsax.ticket_discount,
      true,
    ),
    (
      "products",
      "New Products",
      "When brands you like add something new",
      Iconsax.shopping_bag,
      false,
    ),
  ];

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Map<String, bool> _on = {};

  String get _uid => context.read<AuthCubit>().state.user?.id ?? "guest";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final storage = context.read<AppLocalStorage>();
    final uid = _uid;
    final values = {
      for (final t in NotificationsScreen.topics)
        t.$1:
            await storage.readUserValue(uid, "notify_${t.$1}") ??
            (t.$5 ? "1" : "0"),
    };
    if (!mounted) return;
    setState(() {
      for (final e in values.entries) {
        _on[e.key] = e.value == "1";
      }
    });
  }

  Future<void> _set(String key, bool value) async {
    setState(() => _on[key] = value);
    await context.read<AppLocalStorage>().writeUserValue(
      _uid,
      "notify_$key",
      value ? "1" : "0",
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Notifications", style: textTheme.headlineSmall),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Choose what we may send you. You can change it any time.",
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: YSizes.spaceBtwItems),
            for (final (key, title, sub, icon, byDefault)
                in NotificationsScreen.topics)
              SettingsMenuTile(
                title: title,
                subTitle: sub,
                icon: icon,
                onTap: () => _set(key, !(_on[key] ?? byDefault)),
                trailing: Switch(
                  value: _on[key] ?? byDefault,
                  onChanged: (v) => _set(key, v),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
