import 'package:flutter/material.dart';

import 'product_rating_progress_indicator.dart';

class OverallProductRatings extends StatelessWidget {
  const OverallProductRatings({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Text("4.8", style: Theme.of(context).textTheme.displayLarge),
        ),
        const Expanded(
          flex: 7,
          child: Column(
            children: [
              ProductRatingProgressIndicator(text: "5", value: 1.0),
              ProductRatingProgressIndicator(text: "4", value: 0.8),
              ProductRatingProgressIndicator(text: "3", value: 0.6),
              ProductRatingProgressIndicator(text: "2", value: 0.4),
              ProductRatingProgressIndicator(text: "1", value: 0.2),
            ],
          ),
        ),
      ],
    );
  }
}
