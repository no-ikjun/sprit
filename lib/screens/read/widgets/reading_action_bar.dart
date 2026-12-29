import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/custom_button.dart';

/// A sibling of the scroll viewport, so the last row remains reachable.
class ReadingActionBar extends StatelessWidget {
  const ReadingActionBar({
    super.key,
    required this.title,
    required this.onPressed,
    this.separated = false,
  });

  final String title;
  final VoidCallback onPressed;
  final bool separated;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: separated ? ColorSet.surfaceCard : ColorSet.surfaceCanvas,
        border: separated
            ? const Border(top: BorderSide(color: ColorSet.borderSubtle))
            : null,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
              top: separated ? 20 : 12, bottom: separated ? 12 : 19),
          child: FractionallySizedBox(
            widthFactor: .85,
            child: CustomButton(
              onPressed: onPressed,
              width: double.infinity,
              height: 46,
              child: Text(title, style: const TextStyle(fontSize: 15)),
            ),
          ),
        ),
      ),
    );
  }
}
