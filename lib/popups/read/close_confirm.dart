import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/confirmation_dialog.dart';

class CloseConfirm extends ConfirmationPrompt {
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
  bool get destructive => usesUIKit;
  @override
  void cancel(BuildContext context) => onLeftPressed();
  @override
  void confirm(BuildContext context) => onRightPressed();
}
