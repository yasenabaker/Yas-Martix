import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/pages/cubit/store_pages_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/common/widgets/texts/page_text.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/store_page.dart';

/// Edit one page, with a live preview of how the app shows it.
class StorePageEditorScreen extends StatefulWidget {
  final String pageId;

  const StorePageEditorScreen({super.key, required this.pageId});

  @override
  State<StorePageEditorScreen> createState() => _StorePageEditorScreenState();
}

class _StorePageEditorScreenState extends State<StorePageEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title, _body;
  bool _submitted = false;

  StorePage get _page => context.read<StorePagesCubit>().state.pages.firstWhere(
    (p) => p.id == widget.pageId,
    orElse: () => StorePage.fromJson(widget.pageId, null),
  );

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: _page.title);
    _body = TextEditingController(text: _page.body)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    context.read<StorePagesCubit>().save(
      widget.pageId,
      title: _title.text,
      body: _body.text,
    );
  }

  void _restoreDefault() {
    final d = StorePage.defaults[widget.pageId];
    if (d == null) return;
    _title.text = d.title;
    _body.text = d.body;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final desktop = AdminBreakpoints.isDesktop(context);
    final editor = AdminCard(
      padding: const EdgeInsets.all(YSizes.lg),
      child: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _title,
              validator: StorePagesCubit.validateTitle,
              maxLength: StorePage.maxTitle,
              decoration: const InputDecoration(labelText: "Page Title"),
            ),
            const SizedBox(height: YSizes.spaceBtwInputFields),
            TextFormField(
              controller: _body,
              validator: StorePagesCubit.validateBody,
              minLines: 14,
              maxLines: 30,
              maxLength: StorePage.maxBody,
              decoration: const InputDecoration(
                labelText: "Page Text",
                alignLabelWithHint: true,
                helperText:
                    "Start a line with \"# \" for a heading. Leave an empty "
                    "line between paragraphs.",
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: YSizes.sm),
            TextButton(
              onPressed: _restoreDefault,
              child: const Text("Restore the default text"),
            ),
          ],
        ),
      ),
    );
    final preview = AdminCard(
      padding: const EdgeInsets.all(YSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Preview", style: textTheme.labelLarge),
          const SizedBox(height: YSizes.spaceBtwItems),
          Text(_title.text, style: textTheme.headlineSmall),
          const SizedBox(height: YSizes.spaceBtwItems),
          PageText(_body.text),
        ],
      ),
    );
    return BlocListener<StorePagesCubit, StorePagesState>(
      listener: (context, state) {
        if (state.saved?.id == widget.pageId) {
          YLoaders.success(context, "Page saved");
          Navigator.of(context).pop();
        } else if (state.errorMessage.isNotEmpty) {
          YLoaders.error(context, "Not saved", message: state.errorMessage);
        }
      },
      child: AdminLayout(
        route: AdminRoutes.pages,
        title: "Edit ${_page.title}",
        bottomBar: BlocBuilder<StorePagesCubit, StorePagesState>(
          builder: (context, state) {
            final discard = OutlinedButton(
              onPressed: state.isSaving
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text("Discard"),
            );
            final save = AppButton(
              text: "Save Page",
              isLoading: state.isSaving,
              onPressed: _save,
            );
            return AdminBreakpoints.isMobile(context)
                ? Row(
                    children: [
                      Expanded(child: discard),
                      const SizedBox(width: YSizes.spaceBtwItems),
                      Expanded(child: save),
                    ],
                  )
                : Row(
                    children: [
                      const Spacer(),
                      SizedBox(width: 160, child: discard),
                      const SizedBox(width: YSizes.spaceBtwItems),
                      SizedBox(width: 200, child: save),
                    ],
                  );
          },
        ),
        child: desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: editor),
                  const SizedBox(width: YSizes.spaceBtwSections),
                  Expanded(child: preview),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  editor,
                  const SizedBox(height: YSizes.spaceBtwSections),
                  preview,
                ],
              ),
      ),
    );
  }
}
