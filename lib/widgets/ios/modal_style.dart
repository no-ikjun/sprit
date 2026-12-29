import 'package:flutter/widgets.dart';
import 'package:sprit/common/ui/color_set.dart';

/// The inner and outer corners share a center around the dialog inset.
class ModalStyle extends InheritedWidget {
  const ModalStyle({super.key, required super.child});

  static const double inset = 12;
  static const double buttonRadius = 10;
  static const double radius = buttonRadius + inset;

  static Color? accentOf(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<ModalStyle>() == null) {
      return null;
    }
    return MediaQuery.highContrastOf(context)
        ? ColorSet.actionFilled
        : ColorSet.actionProminent;
  }

  @override
  bool updateShouldNotify(ModalStyle oldWidget) => false;
}
