import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/platform.dart';

class ReadingFilterLabel extends StatelessWidget {
  const ReadingFilterLabel(
      {super.key, required this.selected, required this.title});
  final bool selected;
  final String title;

  @override
  Widget build(BuildContext context) {
    final (fill, text) = usesUIKit
        ? selected
            ? (ColorSet.surfaceSelected, ColorSet.textAction)
            : (ColorSet.surfaceControl, ColorSet.textBody)
        : selected
            ? (ColorSet.primary.withValues(alpha: 0.8), ColorSet.white)
            : (ColorSet.superLightGrey, ColorSet.semiDarkGrey);
    // The parent InkWell includes the padding around the 34 pt pill.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: usesUIKit ? 5 : 0),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(17),
        ),
        alignment: Alignment.center,
        child: Text(title,
            style: TextStyles.readBookSelectButtonStyle.copyWith(color: text)),
      ),
    );
  }
}
