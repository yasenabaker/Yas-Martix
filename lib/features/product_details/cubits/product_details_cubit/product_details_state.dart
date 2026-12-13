part of 'product_details_cubit.dart';

class ProductDetailsState {
  final String selectedImage;
  final String? selectedColor;
  final String? selectedSize;
  final int quantity;

  const ProductDetailsState({
    required this.selectedImage,
    this.selectedColor,
    this.selectedSize,
    required this.quantity,
  });

  ProductDetailsState copyWith({
    String? selectedImage,
    String? selectedColor,
    String? selectedSize,
    int? quantity,
  }) {
    return ProductDetailsState(
      selectedImage: selectedImage ?? this.selectedImage,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedSize: selectedSize ?? this.selectedSize,
      quantity: quantity ?? this.quantity,
    );
  }
}
