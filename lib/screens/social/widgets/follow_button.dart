import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_control.dart';

class FollowButton extends StatelessWidget {
  final bool isFollowing;
  final VoidCallback onPressed;

  const FollowButton({
    super.key,
    required this.isFollowing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      if (isFollowing) {
        return SizedBox(
          width: 104,
          height: 44,
          child: NativeControl('menu', properties: {
            'shortTitle': '팔로잉',
            'label': '팔로잉 관리',
            'items': const ['팔로우 해제'],
            'destructive': 0,
            'foreground': ColorSet.textAction.toARGB32(),
            'background': ColorSet.surfaceSelected.toARGB32(),
          }, onEvent: (event, index) {
            if (event == 'change' && index == 0) onPressed();
          }),
        );
      }
      return CustomButton(
        role: ButtonRole.primary,
        width: 78,
        height: 44,
        onPressed: onPressed,
        child: const Text('팔로우', style: TextStyles.followButtonStyle),
      );
    }
    return SizedBox(
      height: 34,
      child: OutlinedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(
            isFollowing ? ColorSet.superLightGrey : ColorSet.primary,
          ),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          side: WidgetStateProperty.all<BorderSide>(
            BorderSide(
              color: isFollowing ? ColorSet.superLightGrey : ColorSet.primary,
            ),
          ),
          splashFactory: NoSplash.splashFactory,
        ),
        child: Text(
          isFollowing ? '취소' : '팔로우',
          style: TextStyles.followButtonStyle.copyWith(
            color: isFollowing ? ColorSet.text : ColorSet.white,
          ),
        ),
      ),
    );
  }
}
