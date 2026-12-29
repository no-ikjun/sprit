import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

class CustomAppBar extends StatelessWidget {
  final String label;
  final bool isHomeScreen;
  final Widget leftIcon;
  final List<Widget> rightIcons;
  final bool onlyLabel;
  final bool logoShown;

  const CustomAppBar({
    super.key,
    this.label = '',
    this.isHomeScreen = false,
    this.leftIcon = const Icon(
      Icons.arrow_back_ios,
      color: Color(0xff7c7c7c),
      size: 20,
    ),
    this.rightIcons = const [],
    this.onlyLabel = false,
    this.logoShown = true,
  });

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      final side = WindowLayout.of(context).action(0);
      if (!isHomeScreen && side != null) {
        final title = Padding(
          padding:
              EdgeInsets.only(left: Scaler.width(.075, context), right: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              header: true,
              child: Text(label,
                  style: TextStyles.appBarLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
          ),
        );
        final actions = [
          if (!onlyLabel)
            NativeButton(
              barAction: true,
              symbol: 'chevron.backward',
              label: '뒤로',
              onPressed: () => Navigator.maybePop(context),
            ),
          ...rightIcons,
        ];
        if (actions.isEmpty) {
          return SizedBox(height: kToolbarHeight, child: title);
        }
        final last =
            WindowLayout.of(context).action(actions.length - 1) ?? side;
        return SizedBox(
          height: kToolbarHeight,
          child: WindowAction(
            rect: side.expandToInclude(last),
            placeholder: title,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final action in actions)
                  SizedBox.square(dimension: side.width, child: action),
              ],
            ),
          ),
        );
      }
      return SizedBox(
        height: kToolbarHeight,
        child: isHomeScreen
            ? Row(
                children: [
                  if (logoShown)
                    Padding(
                      padding:
                          EdgeInsets.only(left: Scaler.width(0.075, context)),
                      child: SizedBox(
                        width: 69,
                        height: 18,
                        child:
                            SvgPicture.asset('assets/images/app_bar_icon.svg'),
                      ),
                    ),
                  const Spacer(),
                  ...rightIcons,
                ],
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: NativeControl(
                  'navigation',
                  properties: {'title': label, 'back': !onlyLabel},
                  onEvent: (event, _) {
                    if (event == 'back') Navigator.maybePop(context);
                  },
                )),
      );
    }
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      leadingWidth: isHomeScreen
          ? 69 + Scaler.width(0.075, context)
          : 30 + Scaler.width(0.075, context),
      leading: onlyLabel
          ? Container()
          : isHomeScreen
              ? logoShown
                  ? Padding(
                      padding:
                          EdgeInsets.only(left: Scaler.width(0.075, context)),
                      child: SvgPicture.asset(
                        'assets/images/app_bar_icon.svg',
                        width: 69,
                        height: 30,
                      ),
                    )
                  : Container()
              : IconButton(
                  iconSize: 20,
                  splashColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  padding: const EdgeInsets.only(left: 20),
                  icon: leftIcon,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
      title: Text(
        label,
        style: TextStyles.appBarLabel,
      ),
      actions: onlyLabel
          ? [Container()]
          : isHomeScreen
              ? rightIcons
              : [],
    );
  }
}
