import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/scalable_inkwell.dart';

/// Illustrated cards belong to the Flutter home, including on iOS.
class HomeActions extends StatelessWidget {
  const HomeActions({super.key, required this.onAdd, required this.onStart});

  final VoidCallback onAdd;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Scaler.width(0.85, context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _action(context, onAdd, '기록 추가하기', '이전에 읽은 책을\n기록으로 남기세요!',
              'assets/images/3d_book.png', 0.11, 10),
          _action(context, onStart, '독서 시작하기', '독서 타이머와 함께\n기록을 시작하세요!',
              'assets/images/3d_clock.png', 0.10, 12),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, VoidCallback onTap, String title,
      String description, String asset, double iconWidth, double iconTop) {
    return ScalableInkWell(
      onTap: onTap,
      child: Container(
        width: Scaler.width(0.41, context),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 3)],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyles.homeButtonTitleStyle),
                const SizedBox(height: 3),
                Text(description, style: TextStyles.homeButtonLabelStyle),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(top: iconTop),
              child: Align(
                alignment: Alignment.topRight,
                child:
                    Image.asset(asset, width: Scaler.width(iconWidth, context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
