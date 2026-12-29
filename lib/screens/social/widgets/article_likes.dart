import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';

class ArticleLikes extends StatelessWidget {
  const ArticleLikes({super.key, required this.liked, required this.count});
  final bool liked;
  final int count;

  @override
  Widget build(BuildContext context) {
    final countColor =
        liked ? ColorSet.red : ColorSet.secondary(ColorSet.lightGrey);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.favorite,
          color: liked ? ColorSet.red : ColorSet.lightGrey, size: 26),
      const SizedBox(width: 6),
      Text('$count',
          style: TextStyles.articleFavoriteStyle.copyWith(color: countColor)),
    ]);
  }
}
