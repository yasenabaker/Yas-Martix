import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/curved_shapes/custom_curved_edge_widget.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/products/favorite_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/product_details/cubits/product_details_cubit/product_details_cubit.dart';

class ProductImageSlider extends StatelessWidget {
  const ProductImageSlider({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    final cubit = context.read<ProductDetailsCubit>();
    final images = cubit.product.images;

    return CustomCurvedEdgeWidget(
      child: Container(
        color: isDarkMode ? YAppColors.darkerGrey : YAppColors.light,
        child: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
          buildWhen: (previous, current) =>
              previous.selectedImage != current.selectedImage,
          builder: (context, state) {
            return Stack(
              children: [
                /// Main Large Image
                SizedBox(
                  height: 400,
                  child: Padding(
                    padding: const EdgeInsets.all(
                      YSizes.productImageRadius * 2,
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Image(
                          key: ValueKey(state.selectedImage),
                          image: AppImage.provider(state.selectedImage),
                        ),
                      ),
                    ),
                  ),
                ),

                /// Image Thumbnails (only when there is more than one image)
                if (images.length > 1)
                  Positioned(
                    right: 0,
                    bottom: 30,
                    left: YSizes.defaultSpace,
                    child: SizedBox(
                      height: 80,
                      child: ListView.separated(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: images.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: YSizes.spaceBtwItems),
                        itemBuilder: (_, index) {
                          final image = images[index];
                          final isSelected = image == state.selectedImage;
                          return RoundedImage(
                            width: 80,
                            backgroundColor: isDarkMode
                                ? YAppColors.black
                                : YAppColors.white,
                            border: Border.all(
                              color: isSelected
                                  ? YAppColors.primary
                                  : Colors.transparent,
                            ),
                            padding: const EdgeInsets.all(YSizes.sm),
                            imageURL: image,
                            onPressed: () => cubit.selectImage(image),
                          );
                        },
                      ),
                    ),
                  ),

                /// Appbar Icons
                CustomAppBar(
                  showBackArrow: true,
                  actions: [FavoriteIcon(productId: cubit.product.id)],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
