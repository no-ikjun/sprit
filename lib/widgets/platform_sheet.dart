import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/ios/native_components.dart';

Future<void> showPlatformSheet(BuildContext context, Widget child,
    {bool roundBottom = true}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: usesUIKit ? Colors.transparent : Colors.white,
    constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
    shape: RoundedRectangleBorder(
      borderRadius: roundBottom
          ? BorderRadius.circular(20)
          : const BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        usesUIKit ? NativeSurface(sheet: true, child: child) : child,
  );
}
