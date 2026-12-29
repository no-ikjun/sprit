import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/util/platform.dart';

/// The guide and fold use UIKit points in the root view's coordinate space.
/// Ignore stale positions while the Flutter view is being resized.
class WindowLayout {
  const WindowLayout({this.guide, this.division, this.regular = false});
  final Rect? guide;

  // Header actions start just below the status controls. Keep one slot
  // clear above the five tab targets even when the system guide shrinks.
  Rect? action(int slot) {
    final area = guide;
    if (area == null || area.width < 44) return null;
    // UIKit narrows the side guide to 44 pt in folded landscape.
    final size = math.min(48.0, area.width);
    final top = math.max(12.0, area.top) + slot * 58;
    if (top + size > area.bottom) return null;
    return Rect.fromLTWH(area.center.dx - size / 2, top, size, size);
  }

  Rect? get bar {
    final area = guide;
    if (area == null || area.width < 44) return null;
    final height = math.min(330.0, area.bottom - math.max(12.0, area.top) - 58);
    if (height < 250) return null;
    return Rect.fromCenter(
      center: Offset(area.center.dx, area.bottom - height / 2),
      width: math.min(64, area.width),
      height: height,
    );
  }

  final Rect? division;
  final bool regular;

  static WindowLayout of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WindowScope>()?.layout ??
      const WindowLayout();

  factory WindowLayout.resolve(Size size, Map? event) {
    if (event == null ||
        event['width'] == null ||
        (event['width'] - size.width).abs() > 1 ||
        (event['height'] - size.height).abs() > 1) {
      return const WindowLayout();
    }
    Rect? rect(String key) {
      final values = (event[key] as List?)?.cast<num>();
      if (values == null) return null;
      final r = Rect.fromLTWH(values[0].toDouble(), values[1].toDouble(),
              values[2].toDouble(), values[3].toDouble())
          .intersect(Offset.zero & size);
      return r.isEmpty ? null : r;
    }

    return WindowLayout(
        guide: rect('bar'),
        division: rect('division'),
        regular: event['regular'] == true);
  }

  double singleWidth(double width) => regular ? math.min(width, 540) : width;

  /// A single column needs space for the existing reading cards and controls.
  /// Use equal columns, keeping both clear of an off-centre fold.
  double columnWidth(MediaQueryData media) {
    final available = media.size.width - media.padding.horizontal;
    if (!regular) return available;
    var column = available / 2;
    final fold = division;
    if (fold != null && fold.height > fold.width) {
      column = math.min(fold.left - media.padding.left,
          media.size.width - media.padding.right - fold.right);
    }
    return column >= 370 ? column : available;
  }
}

class WindowObserver extends StatefulWidget {
  const WindowObserver({super.key, required this.child});
  final Widget child;

  @override
  State<WindowObserver> createState() => _WindowObserverState();
}

class _WindowObserverState extends State<WindowObserver> {
  late final events =
      const EventChannel('sprit/windowLayout').receiveBroadcastStream();

  @override
  Widget build(BuildContext context) {
    if (!usesUIKit) return widget.child;
    final size = MediaQuery.sizeOf(context);
    return StreamBuilder<dynamic>(
      stream: events,
      builder: (context, snapshot) => _WindowScope(
          layout: WindowLayout.resolve(size, snapshot.data),
          child: widget.child),
    );
  }
}

class _WindowScope extends InheritedWidget {
  const _WindowScope({required this.layout, required super.child});
  final WindowLayout layout;

  @override
  bool updateShouldNotify(_WindowScope oldWidget) =>
      oldWidget.layout.regular != layout.regular ||
      oldWidget.layout.guide != layout.guide ||
      oldWidget.layout.division != layout.division;
}

/// Scaler reads MediaQuery rather than local constraints. Consume side insets
/// once and make proportional widths refer to a single usable column.
class WindowContent extends StatelessWidget {
  const WindowContent({super.key, required this.child, this.tabs = false});
  final Widget child;
  final bool tabs;

  @override
  Widget build(BuildContext context) {
    if (!usesUIKit) return child;
    final media = MediaQuery.of(context);
    final layout = WindowLayout.of(context);
    final safe = media.padding;
    final available = media.size.width - safe.horizontal;
    final column = layout.columnWidth(media);
    final split = tabs && column < available;
    final fold = layout.division;
    final avoidFold = !split && fold != null && fold.height > fold.width;
    var left = safe.left;
    var right = safe.right;
    if (avoidFold) {
      if (fold.left - left >= media.size.width - right - fold.right) {
        right = media.size.width - fold.left;
      } else {
        left = fold.right;
      }
    }
    final width = media.size.width - left - right;
    final margin = split ? 0.0 : (width - layout.singleWidth(width)) / 2;
    final pane = split ? column : width - 2 * margin;
    // Keep the controls in this route's transition and below its drawer.
    // The overlay spans the window, while Scaler sees just the content pane.
    return Overlay.wrap(
        child: ColoredBox(
      color: ColorSet.background,
      child: Padding(
        padding: EdgeInsets.only(left: left + margin, right: right + margin),
        child: MediaQuery(
          data: media
              .removePadding(removeLeft: true, removeRight: true)
              .copyWith(size: Size(pane, media.size.height)),
          child: child,
        ),
      ),
    ));
  }
}

/// The action stays attached to its screen even when its button is outside
/// the content pane. A page's PopScope and providers remain in scope.
class WindowAction extends StatefulWidget {
  const WindowAction(
      {super.key, required this.rect, required this.child, this.placeholder});
  final Rect rect;
  final Widget child;
  final Widget? placeholder;

  @override
  State<WindowAction> createState() => _WindowActionState();
}

class _WindowActionState extends State<WindowAction> {
  final controller = OverlayPortalController()..show();

  @override
  Widget build(BuildContext context) => OverlayPortal(
        controller: controller,
        overlayChildBuilder: (_) => Positioned.fromRect(
          rect: widget.rect,
          child: widget.child,
        ),
        // OverlayPortal drops the action's accessibility subtree if its
        // in-page anchor has no area.
        child: widget.placeholder ?? const SizedBox.square(dimension: 44),
      );
}

/// Both sections stay mounted when the axis changes, with one scroll owner
/// for refresh, pagination, and status-bar scroll-to-top.
class TabSections extends StatelessWidget {
  const TabSections({super.key, required this.leading, required this.trailing});
  final List<Widget> leading, trailing;

  @override
  Widget build(BuildContext context) {
    if (!usesUIKit) return Column(children: [...leading, ...trailing]);
    final width = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(builder: (context, limits) {
      final split = WindowLayout.of(context).regular &&
          width > 0 &&
          limits.maxWidth >= 2 * width;
      return Flex(
        direction: split ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment:
            split ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: width, child: Column(children: leading)),
          SizedBox(width: split ? limits.maxWidth - 2 * width : 0),
          SizedBox(width: width, child: Column(children: trailing)),
        ],
      );
    });
  }
}
