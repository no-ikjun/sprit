import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/popups/read/end_reading_form.dart';
import 'package:sprit/widgets/ios/native_control.dart';

class EndTime extends StatefulWidget {
  const EndTime({
    super.key,
    required this.time,
  });

  final int time;

  @override
  State<EndTime> createState() => _EndTimeState();
}

class _EndTimeState extends State<EndTime> {
  double _value = 1;
  @override
  Widget build(BuildContext context) {
    final seconds = (widget.time * _value).round();
    return EndReadingForm(seconds: seconds, children: [
      Text(
        '총 독서 시간',
        style: TextStyles.notificationConfirmModalDescriptionStyle.copyWith(
          color: ColorSet.secondary(ColorSet.semiDarkGrey),
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
      Text(
        formatReadingDuration(seconds),
        style: TextStyles.endReadingTimeStyle,
        textAlign: TextAlign.center,
      ),
      if (usesUIKit)
        SizedBox(
          height: 48,
          child: NativeControl(
            'slider',
            captureDrag: true,
            properties: {'value': _value},
            onEvent: (_, value) => setState(() => _value = value as double),
          ),
        )
      else
        Slider(
          value: _value,
          onChanged: (value) {
            setState(() {
              _value = value;
            });
          },
          min: 0,
          max: 1,
          activeColor: ColorSet.primary,
          inactiveColor: ColorSet.superLightGrey,
          thumbColor: ColorSet.primary,
          overlayColor: WidgetStateColor.resolveWith(
            (states) => ColorSet.white.withValues(alpha: 0),
          ),
        ),
      const SizedBox(
        height: 10,
      ),
    ]);
  }
}
