import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart' show InkWell;
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/modal_style.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

class NativeButton extends StatelessWidget {
  const NativeButton({
    super.key,
    required this.onPressed,
    this.title,
    this.label,
    this.symbol,
    this.pickerSymbol,
    this.compact = false,
    this.barAction = false,
    this.asset,
    this.radius,
    this.fontSize,
    this.foregroundColor,
    this.color,
    this.width = 44,
    this.height = 44,
    this.plain = false,
    this.leading = false,
    this.checked,
  });

  final VoidCallback onPressed;
  final String? title, label, symbol, pickerSymbol, asset;

  /// Insets the visual background without shrinking the 44 pt touch target.
  final bool compact;
  final bool barAction;
  final Color? color;
  final double? radius, fontSize;
  final Color? foregroundColor;
  final double width, height;
  final bool plain, leading;
  final bool? checked;

  @override
  Widget build(BuildContext context) {
    final control = SizedBox(
      width: width < 44 ? 44 : width,
      height: height < 44 ? 44 : height,
      child: NativeControl(
        'button',
        properties: {
          'title': title,
          'label': label,
          'symbol': symbol,
          if (compact) 'compact': true,
          if (barAction) 'barAction': true,
          if (pickerSymbol != null) ...{
            'pickerSymbol': pickerSymbol,
            'pickerTint': ColorSet.textAction.toARGB32(),
            'pickerChevron': ColorSet.textSecondary.toARGB32(),
            'pickerBorder': ColorSet.borderSubtle.toARGB32(),
          },
          'asset': asset,
          'plain': plain,
          'fontSize': fontSize,
          'leading': leading,
          'checked': checked,
          'color': color?.toARGB32(),
          if (foregroundColor != null)
            'foregroundColor': foregroundColor!.toARGB32(),
          'radius': radius,
          // Choose the higher contrast of black and white on the supplied fill.
          'darkText': color == null || color!.computeLuminance() > 0.179,
        },
        onEvent: (_, __) => onPressed(),
      ),
    );
    if (!barAction) return control;
    // A vertical toolbar can contain multiple UIKit platform views. Expose a
    // distinct action for each in the surrounding Flutter semantics tree.
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      label: label,
      onTap: onPressed,
      child: control,
    );
  }
}

class PlatformSpinner extends StatelessWidget {
  const PlatformSpinner({super.key, this.radius = 10, this.color});

  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (!usesUIKit) {
      return CupertinoActivityIndicator(radius: radius, color: color);
    }
    return IgnorePointer(
      child: SizedBox.square(
        dimension: radius * 2,
        child: NativeControl('spinner', properties: {
          'radius': radius,
          'color': color?.toARGB32(),
        }),
      ),
    );
  }
}

class NativeMenu<T> extends StatelessWidget {
  const NativeMenu(
      {super.key,
      required this.items,
      required this.onChanged,
      required this.hint,
      this.outlined = false,
      this.value});
  final bool outlined;
  final Map<T, String> items;
  final String hint;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final keys = items.keys.toList();
    return SizedBox(
      height: 48,
      child: NativeControl(
        'menu',
        properties: {
          'items': items.values.toList(),
          'hint': hint,
          if (outlined) ...{
            'border': ColorSet.borderSubtle.toARGB32(),
            'foreground': ColorSet.textPrimary.toARGB32(),
            'background': ColorSet.surfaceCard.toARGB32(),
          },
          'index': value == null ? -1 : keys.indexOf(value as T),
        },
        onEvent: (_, index) {
          if (index is int && index >= 0 && index < keys.length) {
            onChanged(keys[index]);
          }
        },
      ),
    );
  }
}

class NativeSurface extends StatelessWidget {
  const NativeSurface({super.key, required this.child, this.sheet = false});
  final Widget child;
  final bool sheet;

  @override
  Widget build(BuildContext context) {
    // The sheet and its content move together during the route transition.
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ColorSet.surfaceCard,
        borderRadius: sheet
            ? const BorderRadius.vertical(
                top: Radius.circular(ModalStyle.radius))
            : BorderRadius.circular(ModalStyle.radius),
      ),
      child: ModalStyle(child: child),
    );
  }
}

Future<DateTime?> showNativePicker(DateTime initial,
    {bool time = false}) async {
  final millis = await const MethodChannel('sprit/picker').invokeMethod<int>(
    'present',
    {'initial': initial.millisecondsSinceEpoch, 'time': time},
  );
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
}

/// Use only for toolbar actions and form controls. Content actions such as
/// book covers, filter chips and article links keep their Flutter child.
extension PlatformAction on InkWell {
  Widget platformButton({
    String? title,
    String? symbol,
    String? label,
    double width = 44,
    bool plain = false,
    bool leading = false,
    bool? checked,
    Rect? barRect,
  }) {
    if (!usesUIKit || onTap == null) return this;
    if (barRect != null) {
      return WindowAction(
        rect: barRect,
        child: NativeButton(
            symbol: symbol, label: label, barAction: true, onPressed: onTap!),
      );
    }
    return NativeButton(
      title: title,
      symbol: symbol,
      label: label,
      width: width,
      plain: plain,
      leading: leading,
      checked: checked,
      onPressed: onTap!,
    );
  }
}

class NativeTabBar extends StatelessWidget {
  const NativeTabBar({
    super.key,
    required this.index,
    required this.onTab,
    required this.onRecord,
    this.vertical = false,
  });

  static const double height = 66;
  final bool vertical;
  final int index;
  final ValueChanged<int> onTab;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    // Only the SwiftUI capsule paints a backdrop. Keep the space around it
    // transparent so the feed remains visible down to the home indicator.
    return SizedBox(
      height:
          vertical ? null : height + MediaQuery.viewPaddingOf(context).bottom,
      child: NativeControl(
        'tabs',
        key: ValueKey(vertical),
        captureDrag: true,
        properties: {
          'index': index,
          if (vertical) 'vertical': true,
          'timerColor': ColorSet.actionTimer.toARGB32(),
          'timerIconColor': ColorSet.textOnMint.toARGB32(),
          'selectedColor': ColorSet.textAction.toARGB32(),
        },
        onEvent: (event, value) {
          if (event == 'record') onRecord();
          if (event == 'tab' && value is int && value >= 0 && value < 4) {
            onTab(value);
          }
        },
      ),
    );
  }
}

/// The Flutter sliver owns the scroll position. UIKit draws the indicator.
class PlatformRefresh extends StatelessWidget {
  const PlatformRefresh(
      {super.key, required this.onRefresh, this.indicatorOffset = 0});

  final double indicatorOffset;

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (!usesUIKit) return CupertinoSliverRefreshControl(onRefresh: onRefresh);
    return CupertinoSliverRefreshControl(
      onRefresh: onRefresh,
      builder: (_, mode, pulled, trigger, extent) {
        if (mode == RefreshIndicatorMode.inactive || pulled <= 0) {
          return const SizedBox.shrink();
        }
        final progress = mode == RefreshIndicatorMode.drag
            ? (pulled / trigger).clamp(0.0, 1.0)
            : 1.0;
        return Transform.translate(
          offset: Offset(0, indicatorOffset),
          child: Center(
            child: Transform.scale(
              scale: progress,
              child: const PlatformSpinner(radius: 12),
            ),
          ),
        );
      },
    );
  }
}
