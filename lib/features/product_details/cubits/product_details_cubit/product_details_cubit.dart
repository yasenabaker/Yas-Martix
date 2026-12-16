import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';

part 'product_details_state.dart';

/// Screen-level cubit: holds what the user picked on the product details screen.
class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final ProductModel product;

  ProductDetailsCubit(this.product)
    : super(
        ProductDetailsState(
          selectedImage: product.thumbnail,
          selectedColor: product.colors.isEmpty ? null : product.colors.first,
          selectedSize: product.sizes.isEmpty ? null : product.sizes.first,
          quantity:
              product.stockFor(
                    product.colors.isEmpty ? null : product.colors.first,
                    product.sizes.isEmpty ? null : product.sizes.first,
                  ) >
                  0
              ? 1
              : 0,
        ),
      );

  /// Stock of the colour and size picked now.
  int get stock => product.stockFor(state.selectedColor, state.selectedSize);

  double get finalPrice =>
      product.finalPriceFor(state.selectedColor, state.selectedSize);

  double get regularPrice =>
      product.priceFor(state.selectedColor, state.selectedSize);

  /// After a colour or size change the quantity fits the new stock.
  void _fitQuantity() {
    final available = stock;
    final quantity = available == 0 ? 0 : state.quantity.clamp(1, available);
    if (quantity != state.quantity) emit(state.copyWith(quantity: quantity));
  }

  void selectImage(String image) => emit(state.copyWith(selectedImage: image));

  /// Products with one image per colour switch the main image too.
  /// A variation with its own picture shows it.
  void selectColor(String color) {
    final index = product.colors.indexOf(color);
    final hasImagePerColor = product.images.length == product.colors.length;
    final variationImage =
        product.variationFor(color, state.selectedSize)?.image ?? "";
    emit(
      state.copyWith(
        selectedColor: color,
        selectedImage: variationImage.isNotEmpty
            ? variationImage
            : hasImagePerColor && index >= 0
            ? product.images[index]
            : state.selectedImage,
      ),
    );
    _fitQuantity();
  }

  void selectSize(String size) {
    emit(state.copyWith(selectedSize: size));
    _fitQuantity();
  }

  void increaseQuantity() {
    if (state.quantity < stock) {
      emit(state.copyWith(quantity: state.quantity + 1));
    }
  }

  void decreaseQuantity() {
    if (state.quantity > 1) {
      emit(state.copyWith(quantity: state.quantity - 1));
    }
  }

  /// Adds the selected colour, size and quantity to the cart.
  void addSelectionToCart(CartCubit cart) {
    cart.addToCart(
      product,
      color: state.selectedColor,
      size: state.selectedSize,
      quantity: state.quantity,
    );
  }
}
