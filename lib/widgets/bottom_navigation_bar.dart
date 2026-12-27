import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/scalable_inkwell.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onRecord;

  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onTab,
    required this.onRecord,
  });

  Widget _tab(int index, String title, String asset, double height) {
    final selected = selectedIndex == index;
    final variant = selected ? 'blue' : 'grey';
    return ScalableInkWell(
      onTap: () => onTab(index),
      scale: 0.85,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          SvgPicture.asset('assets/images/${asset}_icon_$variant.svg',
              height: height),
          const SizedBox(height: 4),
          Text(title,
              style: TextStyles.bottomAppBarLabelStyle.copyWith(
                color: selected ? ColorSet.primaryLight : ColorSet.grey,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              )),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      notchMargin: 6.0,
      padding: EdgeInsets.zero,
      color: Colors.transparent,
      elevation: 0,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        fit: StackFit.loose,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _tab(0, '홈', 'home', 26),
              _tab(1, '기록', 'graph', 26),
              const SizedBox(width: 23),
              _tab(2, '소셜', 'social', 24),
              _tab(3, '내 서재', 'bookmark', 24),
            ],
          ),
          Positioned(
            top: -10,
            child: ScalableInkWell(
              onTap: onRecord,
              child: Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ColorSet.primary,
                  boxShadow: [
                    BoxShadow(
                      color: ColorSet.primary.withValues(alpha: 0.3),
                      spreadRadius: 0,
                      blurRadius: 4,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SvgPicture.asset(
                  'assets/images/timer_icon.svg',
                  width: 30,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
