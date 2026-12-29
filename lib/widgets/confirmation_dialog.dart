import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/modal_actions.dart';

/// A two-action prompt keeps its route open until the reader chooses a button.
abstract class ConfirmationPrompt extends StatelessWidget {
  const ConfirmationPrompt({super.key});

  String get alertTitle;
  String get alertMessage;
  String get confirmLabel;
  bool get destructive => false;
  bool get bookTitleAsHeading => false;

  void cancel(BuildContext context) => Navigator.pop(context);
  FutureOr<void> confirm(BuildContext context);

  @override
  Widget build(BuildContext context) => ConfirmationDialog(
        title: alertTitle,
        message: alertMessage,
        confirmLabel: confirmLabel,
        destructive: destructive,
        bookTitleAsHeading: bookTitleAsHeading,
        onCancel: () => cancel(context),
        onConfirm: () => confirm(context),
      );
}

/// App confirmations use the same pair of UIKit buttons as editing forms.
class ConfirmationDialog extends StatefulWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    required this.onCancel,
    this.destructive = false,
    this.bookTitleAsHeading = false,
  });

  final String title, message, confirmLabel;
  final bool destructive, bookTitleAsHeading;
  final FutureOr<void> Function() onConfirm;
  final VoidCallback onCancel;

  @override
  State<ConfirmationDialog> createState() => _ConfirmationDialogState();
}

class _ConfirmationDialogState extends State<ConfirmationDialog> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _confirm() async {
    if (_busy || ModalRoute.of(context)?.isCurrent == false) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.onConfirm();
    } on Exception {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: AbsorbPointer(
        absorbing: _busy,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 22),
          Text(widget.title,
              textAlign: TextAlign.center,
              maxLines: widget.bookTitleAsHeading ? (usesUIKit ? 2 : 1) : null,
              overflow:
                  widget.bookTitleAsHeading ? TextOverflow.ellipsis : null,
              style: TextStyles.notificationConfirmModalTitleStyle),
          const SizedBox(height: 14),
          Text(widget.message,
              textAlign: TextAlign.center,
              style: TextStyles.notificationConfirmModalDescriptionStyle),
          if (_failed) ...[
            const SizedBox(height: 8),
            Text('요청을 처리하지 못했어요. 다시 시도해 주세요.',
                textAlign: TextAlign.center,
                style: TextStyles.endReadingPageValidationStyle),
          ],
          const SizedBox(height: 20),
          ModalActions(
            left: CustomButton(
              role: ButtonRole.secondary,
              color: ColorSet.lightGrey,
              borderColor: ColorSet.lightGrey,
              onPressed: () {
                if (_busy || ModalRoute.of(context)?.isCurrent == false) return;
                widget.onCancel();
              },
              child: const Text('취소', style: TextStyles.buttonLabelStyle),
            ),
            right: CustomButton(
              role: widget.destructive
                  ? ButtonRole.destructive
                  : ButtonRole.primary,
              color: widget.destructive
                  ? ColorSet.red.withValues(alpha: 0.7)
                  : ColorSet.primary,
              borderColor: widget.destructive
                  ? ColorSet.red.withValues(alpha: 0.2)
                  : ColorSet.primary,
              onPressed: _confirm,
              child:
                  Text(widget.confirmLabel, style: TextStyles.buttonLabelStyle),
            ),
          ),
        ]),
      ),
    );
  }
}
