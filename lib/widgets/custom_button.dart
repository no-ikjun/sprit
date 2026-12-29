import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/modal_style.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';

/// iOS uses semantic fills. Flutter callers retain their original colors.
enum ButtonRole {
  primary,
  selection,
  secondary,
  destructive,
  choice,
  destructiveChoice,
  provider
}

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final ButtonRole role;
  final Color color;
  final Color borderColor;
  final double width;
  final double height;
  final double borderRadius;
  final Widget child;
  final String? nativeTitle;
  final String? nativeAsset;
  final String? pickerSymbol;

  const CustomButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.role = ButtonRole.primary,
    this.nativeTitle,
    this.nativeAsset,
    this.pickerSymbol,
    this.color = ColorSet.primary,
    this.width = 300,
    this.height = 50,
    this.borderRadius = 8,
    this.borderColor = ColorSet.primary,
  });

  @override
  Widget build(BuildContext context) {
    final title = nativeTitle ?? (child is Text ? (child as Text).data : null);
    if (usesUIKit && title != null) {
      // A paired modal action has the same prominence as a full-width action.
      final highContrast = MediaQuery.highContrastOf(context);
      final modalAccent = ModalStyle.accentOf(context);
      final prominent = role == ButtonRole.primary &&
          (modalAccent != null || (width >= 200 && !highContrast));
      final (fill, foreground) = switch (role) {
        ButtonRole.primary => (
            modalAccent ??
                (prominent ? ColorSet.actionProminent : ColorSet.actionFilled),
            ColorSet.textOnFilled
          ),
        ButtonRole.selection => (ColorSet.surfaceCard, ColorSet.textPrimary),
        ButtonRole.secondary => (ColorSet.surfaceControl, ColorSet.textBody),
        ButtonRole.destructive => (
            ColorSet.actionDestructive,
            ColorSet.textOnFilled
          ),
        ButtonRole.choice => (
            ColorSet.surfaceChoice,
            highContrast ? ColorSet.textAction : ColorSet.textChoice
          ),
        ButtonRole.destructiveChoice => (
            ColorSet.surfaceRemove,
            highContrast ? ColorSet.actionDestructive : ColorSet.textRemove
          ),
        ButtonRole.provider => (color, null),
      };
      return NativeButton(
        title: title,
        asset: nativeAsset,
        pickerSymbol: role == ButtonRole.selection ? pickerSymbol : null,
        radius: role == ButtonRole.provider
            ? borderRadius
            : ModalStyle.buttonRadius,
        foregroundColor: foreground,
        fontSize: prominent
            ? 18
            : role == ButtonRole.selection
                ? 15
                : (child is Text ? (child as Text).style?.fontSize : null),
        width: width,
        height: height,
        color: fill,
        onPressed: onPressed,
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          side: BorderSide(
            color: borderColor,
            width: 1,
          ),
        ),
        child: child,
      ),
    );
  }
}
