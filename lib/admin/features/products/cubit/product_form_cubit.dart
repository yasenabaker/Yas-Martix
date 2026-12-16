import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// What the table passes to the form.
typedef ProductFormArgs = ({
  ProductModel? item,
  List<BrandModel> brands,
  List<CategoryModel> categories,
});

/// Everything the form collected, checked by [ProductFormCubit.validate].
class ProductInput {
  final String title;
  final String description;
  final bool isVariable;
  final String price;
  final String salePrice;
  final String stock;
  final List<ProductVariationModel> variations;
  final List<String> images;
  final String brandId;
  final Set<String> categoryIds;
  final bool isFeatured;
  final bool isPublished;

  const ProductInput({
    required this.title,
    this.description = "",
    this.isVariable = false,
    required this.price,
    this.salePrice = "",
    this.stock = "",
    this.variations = const [],
    required this.images,
    required this.brandId,
    required this.categoryIds,
    this.isFeatured = false,
    this.isPublished = true,
  });
}

class ProductFormState {
  final bool isSaving;
  final String errorMessage;
  final ProductModel? saved;

  const ProductFormState({
    this.isSaving = false,
    this.errorMessage = "",
    this.saved,
  });
}

/// Create or edit one product (course videos 100-103).
///
/// Better than the course:
/// - a variable product still has a base price; a variation only needs its
///   own price when it differs (the course asks a price for each one);
/// - stock, colours and sizes of a variable product are worked out from
///   its variations, so they can never disagree;
/// - regenerating variations keeps the stock and prices already typed.
class ProductFormCubit extends Cubit<ProductFormState> {
  final CrudRepository<ProductModel> _repository;
  final ProductModel? original;
  final List<BrandModel> brands;
  final List<CategoryModel> categories;

  ProductFormCubit({
    required CrudRepository<ProductModel> repository,
    required this.brands,
    required this.categories,
    this.original,
  }) : _repository = repository,
       super(const ProductFormState());

  bool get isEditing => original != null;

  static const int maxImages = 10;
  static const int maxVariations = 100;

  // Field validators (also used by the form fields).

  static String? validateTitle(String? value) {
    final title = value?.trim() ?? "";
    if (title.isEmpty) return "Product title is required.";
    if (title.length > 120) return "Use at most 120 characters.";
    return null;
  }

  /// The app shows it on the product page, so a product needs one.
  static String? validateDescription(String? value) {
    final text = value?.trim() ?? "";
    if (text.length < 20) {
      return "Describe the product (at least 20 characters).";
    }
    if (text.length > 5000) return "Use at most 5000 characters.";
    return null;
  }

  static String? validatePrice(String? value) {
    final price = double.tryParse(value?.trim() ?? "");
    if (price == null || price <= 0) return "Enter a price above 0.";
    return null;
  }

  /// Empty means not on sale; otherwise below [price].
  static String? validateSalePrice(String? value, String price) {
    final text = value?.trim() ?? "";
    if (text.isEmpty) return null;
    final sale = double.tryParse(text);
    final regular = double.tryParse(price.trim());
    if (sale == null || sale < 0) return "Enter a number.";
    if (sale > 0 && regular != null && sale >= regular) {
      return "Must be lower than the price.";
    }
    return null;
  }

  static String? validateStock(String? value) {
    final stock = int.tryParse(value?.trim() ?? "");
    if (stock == null || stock < 0) return "Enter a whole number (0 or more).";
    return null;
  }

  /// One variation per colour and size combination. Existing combinations
  /// keep their stock, prices and image.
  static List<ProductVariationModel> generateVariations({
    required List<String> colors,
    required List<String> sizes,
    List<ProductVariationModel> existing = const [],
  }) {
    final colorOptions = colors.isEmpty ? <String?>[null] : colors;
    final sizeOptions = sizes.isEmpty ? <String?>[null] : sizes;
    if (colors.isEmpty && sizes.isEmpty) return const [];
    return [
      for (final color in colorOptions)
        for (final size in sizeOptions)
          existing.firstWhere(
            (v) => v.matches(color, size),
            orElse: () =>
                ProductVariationModel(color: color, size: size, stock: 0),
          ),
    ];
  }

  /// The first problem in the input, or null.
  String? validate(ProductInput input) {
    final problem =
        validateTitle(input.title) ??
        validateDescription(input.description) ??
        validatePrice(input.price) ??
        validateSalePrice(input.salePrice, input.price);
    if (problem != null) return problem;
    if (!input.isVariable && validateStock(input.stock) != null) {
      return "Enter the stock.";
    }
    if (input.isVariable) {
      if (input.variations.isEmpty) return "Add at least one variation.";
      if (input.variations.length > maxVariations) {
        return "Use at most $maxVariations variations.";
      }
      for (final v in input.variations) {
        if (v.stock < 0) return "${v.label}: stock cannot be negative.";
        if (v.price < 0 || v.salePrice < 0) {
          return "${v.label}: prices cannot be negative.";
        }
        final regular = v.price > 0 ? v.price : double.parse(input.price);
        if (v.salePrice > 0 && v.salePrice >= regular) {
          return "${v.label}: sale price must be lower than the price.";
        }
      }
    }
    if (input.images.isEmpty) return "Add at least one image.";
    if (input.images.length > maxImages) {
      return "Use at most $maxImages images.";
    }
    if (!brands.any((b) => b.id == input.brandId)) return "Choose a brand.";
    if (!categories.any((c) => input.categoryIds.contains(c.id))) {
      return "Choose at least one category.";
    }
    return null;
  }

  /// The product the input describes.
  ProductModel build(ProductInput input) {
    final variations = input.isVariable
        ? input.variations
        : const <ProductVariationModel>[];
    final colors = <String>{
      for (final v in variations)
        if (v.color != null) v.color!,
    }.toList();
    final sizes = <String>{
      for (final v in variations)
        if (v.size != null) v.size!,
    }.toList();
    final sale = double.tryParse(input.salePrice.trim()) ?? 0;
    return ProductModel(
      id: original?.id ?? "",
      title: input.title.trim(),
      description: input.description.trim(),
      brandId: input.brandId,
      // In the catalogue's order; deleted categories are dropped.
      categoryIds: [
        for (final c in categories)
          if (input.categoryIds.contains(c.id)) c.id,
      ],
      price: double.parse(input.price.trim()),
      salePrice: sale,
      stock: input.isVariable
          ? variations.fold(0, (sum, v) => sum + v.stock)
          : int.parse(input.stock.trim()),
      images: input.images,
      // A single product keeps the colours and sizes it had (they only
      // describe it); a variable one lists its variations' options.
      colors: input.isVariable ? colors : (original?.colors ?? const []),
      sizes: input.isVariable ? sizes : (original?.sizes ?? const []),
      variations: variations,
      isFeatured: input.isFeatured,
      isPublished: input.isPublished,
      rating: original?.rating ?? 0,
      reviewsCount: original?.reviewsCount ?? 0,
      soldQuantity: original?.soldQuantity ?? 0,
      createdAt: original?.createdAt,
    );
  }

  Future<void> save(ProductInput input) async {
    final problem = validate(input);
    if (problem != null) {
      emit(ProductFormState(errorMessage: problem));
      return;
    }
    emit(const ProductFormState(isSaving: true));
    final item = build(input);
    try {
      if (isEditing) {
        await _repository.update(item.id, item);
        emit(ProductFormState(saved: item));
      } else {
        emit(ProductFormState(saved: await _repository.create(item)));
      }
    } catch (error) {
      emit(ProductFormState(errorMessage: AppException.from(error).message));
    }
  }
}
