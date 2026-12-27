import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/native_control.dart';

class CustomSwitch extends StatelessWidget {
  final Function() onToggle;
  final bool switchValue;
  final String? label;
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
    this.enabled = true,
    this.width = 44,
    this.height = 26,
    this.padding = 3,
    this.toggleSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      return SizedBox(
        width: 54,
        height: 34,
        child: NativeControl(
          'switch',
          captureDrag: true,
          properties: {
            'value': switchValue,
            'label': label,
            'enabled': enabled
          },
          onEvent: (_, value) {
            if (enabled && value != switchValue) onToggle();
          },
        ),
      );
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
