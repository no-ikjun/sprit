import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';

class Loader extends StatelessWidget {
  const Loader({
    super.key,
    this.color = ColorSet.darkGrey,
    this.loadingTxt = '정보 불러오는 중...',
  });
  final Color color;
  final String loadingTxt;

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      return Center(
        child: NativeSurface(
          radius: 22,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PlatformSpinner(radius: 18),
                const SizedBox(height: 10),
                Text(loadingTxt,
                    style:
                        TextStyles.loaderText.copyWith(color: ColorSet.text)),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      color: Colors.transparent,
      child: Center(
          child: Container(
        padding: const EdgeInsets.only(
          bottom: 18,
          left: 20,
          right: 20,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(top: 10),
                  child: Image.asset(
                    'assets/images/loading_animation.gif',
                    width: 60,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 5),
                  child: Text(
                    loadingTxt,
                    style: TextStyles.loaderText,
                  ),
                ),
              ],
            ),
          ],
        ),
      )),
    );
  }
}
