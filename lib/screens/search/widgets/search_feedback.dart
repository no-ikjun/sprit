import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';

/// Place inside the scroll viewport so a small keyboard-height viewport can
/// still reach the message and the retry action.
class SearchFeedback extends StatelessWidget {
  const SearchFeedback(
      {super.key, required this.title, this.message, this.retry});
  final String title;
  final String? message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        520;
    return Padding(
      padding:
          EdgeInsets.symmetric(vertical: compact ? 16 : 48, horizontal: 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (retry == null && usesUIKit) ...[
          Image.asset('assets/images/3d_magnifier.png',
              height: compact ? 64 : 108, excludeFromSemantics: true),
          const SizedBox(height: 12),
        ],
        Text(title,
            textAlign: TextAlign.center,
            style: TextStyles.appBarLabel
                .copyWith(fontSize: 18, color: ColorSet.textPrimary)),
        if (message != null) ...[
          const SizedBox(height: 6),
          Text(message!,
              textAlign: TextAlign.center,
              style: TextStyles.textFieldStyle.copyWith(
                  fontSize: 14, height: 1.45, color: ColorSet.textSecondary)),
        ],
        if (retry != null) ...[
          const SizedBox(height: 12),
          if (usesUIKit)
            NativeButton(
                title: '다시 시도',
                onPressed: retry!,
                width: 116,
                foregroundColor: ColorSet.textAction,
                color: ColorSet.surfaceSelected,
                fontSize: 15)
          else
            TextButton(onPressed: retry, child: const Text('다시 시도')),
        ],
      ]),
    );
  }
}
