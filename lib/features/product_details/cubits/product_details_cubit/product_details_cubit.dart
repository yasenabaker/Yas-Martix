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
          quantity: product.inStock ? 1 : 0,
        ),
      );

  void selectImage(String image) => emit(state.copyWith(selectedImage: image));

  /// Products with one image per colour switch the main image too.
  void selectColor(String color) {
    final index = product.colors.indexOf(color);
    final hasImagePerColor = product.images.length == product.colors.length;
    emit(
      state.copyWith(
        selectedColor: color,
        selectedImage: hasImagePerColor && index >= 0
            ? product.images[index]
            : state.selectedImage,
      ),
    );
  }

  void selectSize(String size) => emit(state.copyWith(selectedSize: size));

  void increaseQuantity() {
    if (state.quantity < product.stock) {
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
