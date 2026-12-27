import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_alert.dart';

class CloseConfirm extends SystemAlert {
  final Function onLeftPressed;
  final Function onRightPressed;
  const CloseConfirm({
    super.key,
    required this.onLeftPressed,
    required this.onRightPressed,
  });

  @override
  String get alertTitle => '기록 중지';
  @override
  String get alertMessage => '기록을 중지할게요\n중지 시 기록은 저장되지 않아요';

  @override
  String get confirmLabel => '중지';
  @override
  bool get cancellable => true;
  @override
  bool get destructive => true;
  @override
  void cancel(BuildContext context) => onLeftPressed();
  @override
  void confirm(BuildContext context) => onRightPressed();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          height: 22,
        ),
        Text(
          alertTitle,
          style: TextStyles.notificationConfirmModalTitleStyle,
        ),
        const SizedBox(
          height: 14,
        ),
        Text(
          alertMessage,
          style: TextStyles.notificationConfirmModalDescriptionStyle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(
          height: 22,
        ),
        SizedBox(
          width: Scaler.width(0.85, context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomButton(
                role: ButtonRole.secondary,
                width: Scaler.width(0.8, context) * 0.5 - 5,
                height: 50,
                color: ColorSet.lightGrey,
                borderColor: ColorSet.lightGrey,
                onPressed: () {
                  onLeftPressed();
                },
                child: const Text('취소', style: TextStyles.buttonLabelStyle),
              ),
              CustomButton(
                width: Scaler.width(0.8, context) * 0.5 - 5,
                height: 50,
                onPressed: () {
                  onRightPressed();
                },
                child: const Text('중지', style: TextStyles.buttonLabelStyle),
              ),
            ],
          ),
        )
      ],
    );
  }
}
