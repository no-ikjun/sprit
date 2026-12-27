import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/platform.dart';

class ReadingWriteButton extends StatelessWidget {
  const ReadingWriteButton(
      {super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.timerLeaveButtonStyle;
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: usesUIKit ? 2 : 0),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: ColorSet.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: usesUIKit ? 10 : 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: style),
              const SizedBox(width: 5),
              SvgPicture.asset(
                'assets/images/write_icon.svg',
                width: 20,
                excludeFromSemantics: true,
                colorFilter: ColorFilter.mode(style.color!, BlendMode.srcIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
