import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/ios/native_control.dart';

/// The scroll view fills the screen on iOS. Apply [body]'s insets *inside* the
/// scrollable so its first and last items can rest clear of the controls.
class ScrollEdgeLayout extends StatelessWidget {
  const ScrollEdgeLayout({
    super.key,
    required this.header,
    required this.body,
    this.headerHeight = kToolbarHeight,
    this.fadeHeight,
    this.footer,
    this.footerFollowsContent = false,
    this.overlay,
  });

  final Widget header;
  final double headerHeight;

  /// Optional narrow fade centered on the toolbar's lower edge.
  /// The header above it is opaque. Content and hit areas stay in place.
  final double? fadeHeight;
  final Widget Function(EdgeInsets insets) body;
  final Widget? footer;

  /// Keep the footer directly below a short scroll view. A long scroll
  /// view still gets only the space above the footer.
  final bool footerFollowsContent;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final top = safe.top + headerHeight;
    final insets = EdgeInsets.only(
      top: top,
      bottom: footer == null ? MediaQuery.viewPaddingOf(context).bottom : 0,
    );
    return SafeArea(
      top: !usesUIKit,
      bottom: !usesUIKit,
      maintainBottomViewPadding: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              if (!usesUIKit) header,
              Flexible(
                fit: footerFollowsContent ? FlexFit.loose : FlexFit.tight,
                child: usesUIKit
                    ? _ScrollEdgeViewport(
                        header: header,
                        headerTop: safe.top,
                        headerBottom: top,
                        fadeHeight: fadeHeight,
                        fit: footerFollowsContent
                            ? StackFit.loose
                            : StackFit.expand,
                        child: body(insets),
                      )
                    : body(EdgeInsets.zero),
              ),
              if (footer != null) footer!,
            ],
          ),
          if (overlay != null) overlay!,
        ],
      ),
    );
  }
}

class _ScrollEdgeViewport extends StatefulWidget {
  const _ScrollEdgeViewport({
    required this.header,
    required this.headerTop,
    required this.headerBottom,
    required this.fadeHeight,
    required this.fit,
    required this.child,
  });

  final Widget header, child;
  final double headerTop, headerBottom;
  final double? fadeHeight;
  final StackFit fit;

  @override
  State<_ScrollEdgeViewport> createState() => _ScrollEdgeViewportState();
}

class _ScrollEdgeViewportState extends State<_ScrollEdgeViewport> {
  bool _scrolledUnder = false;

  bool _onScroll(ViewportNotificationMixin notification) {
    if (notification.depth != 0) return false;
    // Metrics also cover restored offsets and content that shrinks after resize.
    final metrics = switch (notification) {
      ScrollNotification n => n.metrics,
      ScrollMetricsNotification n => n.metrics,
      _ => null,
    };
    if (metrics == null || metrics.axis != Axis.vertical) return false;
    final scrolledUnder = metrics.extentBefore > 0;
    if (scrolledUnder != _scrolledUnder) {
      setState(() => _scrolledUnder = scrolledUnder);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final fadeHeight = widget.fadeHeight;
    return Stack(
      fit: widget.fit,
      children: [
        NotificationListener<ViewportNotificationMixin>(
          onNotification: _onScroll,
          child: SizedBox(width: double.infinity, child: widget.child),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: widget.headerBottom + (fadeHeight ?? 0) / 2,
          child: IgnorePointer(
            child: NativeControl('scrollEdge',
                key: ValueKey(fadeHeight),
                properties: {
                  'canvas': ColorSet.surfaceCanvas.toARGB32(),
                  'scrolledUnder': _scrolledUnder,
                  if (fadeHeight != null) 'fadeHeight': fadeHeight,
                }),
          ),
        ),
        Positioned(
          top: widget.headerTop,
          left: 0,
          right: 0,
          child:
              Listener(behavior: HitTestBehavior.opaque, child: widget.header),
        ),
      ],
    );
  }
}

/// Keep the iOS indicator below the pinned header while the list scrolls under it.
class ScrollEdgeScrollbar extends StatelessWidget {
  const ScrollEdgeScrollbar({
    super.key,
    required this.insets,
    required this.controller,
    required this.child,
  });

  final EdgeInsets insets;
  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!usesUIKit) return Scrollbar(controller: controller, child: child);

    // CupertinoScrollbar reads its track padding from MediaQuery. Restore the
    // original values for the list, which already applies its content insets.
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(padding: media.padding.copyWith(top: insets.top)),
      child: Scrollbar(
        controller: controller,
        child: MediaQuery(data: media, child: child),
      ),
    );
  }
}

/// A detail page with one vertical scroll view. Its content keeps the original
/// safe viewport as a minimum size and can grow on small screens.
class ScrollEdgePage extends StatelessWidget {
  const ScrollEdgePage(
      {super.key,
      required this.header,
      required this.child,
      this.controller,
      this.footer,
      this.behavior,
      this.topGap = 0});
  final Widget header, child;
  final Widget? footer;
  final ScrollController? controller;
  final ScrollBehavior? behavior;
  final double topGap;

  @override
  Widget build(BuildContext context) => ScrollEdgeLayout(
        header: header,
        footer: footer,
        body: (insets) => LayoutBuilder(builder: (context, limits) {
          final padding = insets + EdgeInsets.only(top: topGap);
          final scroll = SingleChildScrollView(
            controller: controller,
            padding: padding,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minHeight: (limits.maxHeight - padding.vertical)
                            .clamp(0.0, double.infinity)),
                    child: child),
              ),
            ),
          );
          return behavior == null
              ? scroll
              : ScrollConfiguration(behavior: behavior!, child: scroll);
        }),
      );
}
