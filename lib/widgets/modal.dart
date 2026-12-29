import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/modal_style.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

class Modal extends StatelessWidget {
  final Widget content;
  final bool closeButton;
  final double verticalPadding;
  final double horizontalPadding;
  const Modal({
    super.key,
    required this.content,
    this.closeButton = false,
    this.verticalPadding = ModalStyle.inset,
    this.horizontalPadding = ModalStyle.inset,
  });

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      final layout = WindowLayout.of(context);
      if (layout.regular || layout.bar != null) {
        // showDialog already consumed the safe area, but Scaler still sees
        // the full display. Size the dialog and its content to the same pane.
        return LayoutBuilder(builder: (context, constraints) {
          final media = MediaQuery.of(context);
          final fold = layout.division;
          var inset = EdgeInsets.zero;
          if (fold != null) {
            // Leave the fold clear. DialogRoute's SafeArea already removed the
            // outer system insets from these constraints.
            if (fold.height > fold.width) {
              inset = EdgeInsets.only(right: media.size.width - fold.left);
            } else {
              inset = EdgeInsets.only(bottom: media.size.height - fold.top);
            }
          }
          final width =
              (constraints.maxWidth - inset.horizontal).clamp(0.0, 480.0);
          return Padding(
            padding: inset,
            child: MediaQuery(
              data: media.copyWith(size: Size(width, media.size.height)),
              child: Builder(builder: _iosDialog),
            ),
          );
        });
      }
      return _iosDialog(context);
    }
    return _materialDialog(context);
  }

  Widget _iosDialog(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(vertical: 16),
      child: SizedBox(
        width: Scaler.width(0.85, context),
        child: NativeSurface(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (closeButton)
                  Align(
                    alignment: Alignment.centerRight,
                    child: NativeButton(
                      symbol: 'xmark',
                      label: '닫기',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _materialDialog(BuildContext context) {
    return Dialog(
      backgroundColor: ColorSet.white,
      insetPadding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(12),
        ),
      ),
      child: Wrap(
        children: [
          SizedBox(
            width: Scaler.width(0.85, context),
            child: AlertDialog(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(12),
                ),
              ),
              insetPadding: EdgeInsets.zero,
              contentPadding: EdgeInsets.symmetric(
                vertical: verticalPadding,
                horizontal: horizontalPadding,
              ),
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              content: Column(
                children: [
                  closeButton
                      ? SizedBox(
                          height: 20,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                splashRadius: 22,
                                iconSize: 23,
                                style: ButtonStyle(
                                  padding: WidgetStateProperty.all(
                                    const EdgeInsets.all(0),
                                  ),
                                  splashFactory: NoSplash.splashFactory,
                                ),
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.close,
                                  color: ColorSet.lightGrey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(
                          height: 0,
                        ),
                  content,
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
