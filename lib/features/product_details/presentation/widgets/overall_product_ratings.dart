import 'package:flutter/material.dart';

import 'product_rating_progress_indicator.dart';

class OverallProductRatings extends StatelessWidget {
  final double rating;

  const OverallProductRatings({super.key, required this.rating});

  /// Share of reviews per star (5 to 1). Higher ratings lean towards 5 stars.
  List<double> get _distribution => rating >= 4.5
      ? const [0.8, 0.12, 0.05, 0.02, 0.01]
      : const [0.55, 0.25, 0.1, 0.06, 0.04];

  @override
  Widget build(BuildContext context) {
    final distribution = _distribution;

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Text(
            rating.toStringAsFixed(1),
            style: Theme.of(context).textTheme.displayLarge,
          ),
        ),
        Expanded(
          flex: 7,
          child: Column(
            children: [
              for (int star = 5; star >= 1; star--)
                ProductRatingProgressIndicator(
                  text: "$star",
                  value: distribution[5 - star],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
