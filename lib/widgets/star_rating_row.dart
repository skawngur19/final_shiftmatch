import 'package:flutter/material.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class StarRatingRow extends StatelessWidget {
  const StarRatingRow({
    super.key,
    required this.rating,
    this.size = 18,
  });

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        IconData icon;
        if (rating >= starNumber - 0.25) {
          icon = Icons.star_rounded;
        } else if (rating >= starNumber - 0.75) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(
          icon,
          size: size,
          color: AppColors.starGold,
        );
      }),
    );
  }
}
