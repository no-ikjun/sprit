import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

Future<void> showPlatformSheet(BuildContext context, Widget child,
    {bool roundBottom = true}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: usesUIKit ? Colors.transparent : Colors.white,
    constraints: usesUIKit
        ? const BoxConstraints()
        : BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
    shape: RoundedRectangleBorder(
      borderRadius: roundBottom
          ? BorderRadius.circular(20)
          : const BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => usesUIKit ? _IOSSheet(child: child) : child,
  );
}

class _IOSSheet extends StatelessWidget {
  const _IOSSheet({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layout = WindowLayout.of(context);
    final media = MediaQuery.of(context);
    return LayoutBuilder(builder: (context, limits) {
      final fold = layout.division;
      var inset = EdgeInsets.zero;
      if (fold != null && fold.height > fold.width) {
        // On a partially opened display, use the pane away from the side bar.
        inset = media.padding.left > media.padding.right
            ? EdgeInsets.only(left: fold.right)
            : EdgeInsets.only(right: limits.maxWidth - fold.left);
      }
      final guide = layout.guide;
      final landscape = guide != null && limits.maxWidth > limits.maxHeight;
      final available = limits.maxWidth - inset.horizontal;
      final width = landscape && !layout.regular
          ? available.clamp(0.0, 480.0)
          : layout.singleWidth(available);
      final top = guide != null && width == limits.maxWidth ? guide.top : 0.0;
      // The sheet overlays the page's side bar. SafeArea and Scaler must
      // both see the sheet's own width, including when the keyboard opens.
      return Padding(
        padding: inset,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: width,
            maxWidth: width,
            maxHeight: limits.maxHeight - top,
          ),
          child: MediaQuery(
            data: media
                .removePadding(removeLeft: true, removeRight: true)
                .copyWith(size: Size(width, media.size.height)),
            child: NativeSurface(sheet: true, child: child),
          ),
        ),
      );
    });
  }
}
