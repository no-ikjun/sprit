import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/custom_button.dart';

class ReadingDialog extends StatelessWidget {
  const ReadingDialog({
    super.key,
    required this.saving,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.children,
    this.canPop = true,
    this.error,
  });

  final bool saving;
  final bool canPop;
  final String? error;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final buttonWidth = Scaler.width(0.8, context) * 0.5 - 5;
    return PopScope(
        canPop: canPop && !saving,
        child: AbsorbPointer(
            absorbing: saving,
            child: Column(
              children: [
                const SizedBox(height: 22),
                const Text('독서 종료',
                    style: TextStyles.notificationConfirmModalTitleStyle),
                const SizedBox(height: 14),
                ...children,
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(error!,
                        style: TextStyles.endReadingPageValidationStyle),
                  ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomButton(
                        role: ButtonRole.secondary,
                        width: buttonWidth,
                        height: 50,
                        color: ColorSet.lightGrey,
                        borderColor: ColorSet.lightGrey,
                        onPressed: onSecondary,
                        child: Text(secondaryLabel,
                            style: TextStyles.buttonLabelStyle),
                      ),
                      CustomButton(
                        width: buttonWidth,
                        height: 50,
                        onPressed: onPrimary,
                        child: Text(primaryLabel,
                            style: TextStyles.buttonLabelStyle),
                      ),
                    ],
                  ),
                )
              ],
            )));
  }
}
