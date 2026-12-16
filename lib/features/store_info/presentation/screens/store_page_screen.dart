import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';
import 'package:yas_martix/core/common/widgets/texts/page_text.dart';

/// Help, Shipping & Returns, Privacy Policy, Terms of Use or About, as
/// written in the admin panel (the default text until then).
class StorePageScreen extends StatefulWidget {
  final String pageId;

  const StorePageScreen({super.key, required this.pageId});

  @override
  State<StorePageScreen> createState() => _StorePageScreenState();
}

class _StorePageScreenState extends State<StorePageScreen> {
  late final Future<StorePage> _page = context
      .read<StorePagesRepository>()
      .fetch(widget.pageId);

  @override
  Widget build(BuildContext context) {
    final fallback = StorePage.defaults[widget.pageId];
    return FutureBuilder<StorePage>(
      future: _page,
      builder: (context, snapshot) {
        final page = snapshot.data;
        return Scaffold(
          appBar: CustomAppBar(
            showBackArrow: true,
            title: Text(
              page?.title ?? fallback?.title ?? "",
              style: Theme.of(context).textTheme.headlineSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: page == null
              ? const Center(child: CircularProgressIndicator())
              : PageBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PageText(page.body),
                      if (page.updatedAt != null) ...[
                        const SizedBox(height: YSizes.spaceBtwSections),
                        Text(
                          "Last updated ${DateFormat("d MMM yyyy").format(page.updatedAt!)}",
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}
