import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/native_control.dart';

class CustomSwitch extends StatelessWidget {
  final Function() onToggle;
  final bool switchValue;
  final String? label;

  /// Draw the label and description with the iOS switch in one platform view.
  final String? detail;
  final bool enabled;
  final double width;
  final double height;
  final double padding;
  final double toggleSize;
  const CustomSwitch({
    super.key,
    required this.onToggle,
    required this.switchValue,
    this.label,
    this.detail,
    this.enabled = true,
    this.width = 44,
    this.height = 26,
    this.padding = 3,
    this.toggleSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      final control = NativeControl(
        'switch',
        captureDrag: detail == null,
        properties: {
          'value': switchValue,
          'label': label,
          'enabled': enabled,
          if (detail != null) ...{
            'detail': detail,
            'ink': ColorSet.textPrimary.toARGB32(),
            'secondary': ColorSet.textSecondary.toARGB32(),
          }
        },
        onEvent: (_, value) {
          if (enabled && value != switchValue) onToggle();
        },
      );
      if (detail == null) {
        return SizedBox(width: 54, height: 34, child: control);
      }
      return LayoutBuilder(
          builder: (context, constraints) => SizedBox(
                height: constraints.maxWidth < 310 ? 64 : 46,
                child: control,
              ));
    }
    return FlutterSwitch(
      width: width,
      height: height,
      padding: padding,
      toggleSize: toggleSize,
      value: switchValue,
      onToggle: (value) async {
        onToggle();
      },
      activeColor: ColorSet.primary,
      inactiveColor: const Color(0xFFD6D6D6),
    );
  }
}
