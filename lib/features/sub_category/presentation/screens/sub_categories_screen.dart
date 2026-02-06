import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/horizental_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class SubCategoriesScreen extends StatelessWidget {
  const SubCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Sports", style: Theme.of(context).textTheme.headlineSmall),
      ),

      /// Body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// Banner
              const RoundedImage(
                imageURL: YImageStrings.banner3,
                applyImageRadius: true,
                width: double.infinity,
              ),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// Sub Categories
              for (int i = 0; i < 2; i++)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Heading
                    SectionHeading(
                      title: "Popualar Products",
                      onPressed: () {},
                    ),
                    const SizedBox(height: YSizes.spaceBtwItmes / 2),

                    /// Horizental Product Card
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 4,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: YSizes.spaceBtwItmes),
                        itemBuilder: (_, index) =>
                            const HorizentalProductCard(),
                      ),
                    ),
                    const SizedBox(height: YSizes.spaceBtwSections),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
