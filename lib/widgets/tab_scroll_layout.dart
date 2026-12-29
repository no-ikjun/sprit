import 'dart:io';

import 'package:flutter/material.dart';
import 'package:scrolls_to_top/scrolls_to_top.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

/// A tab scrolls behind the status bar and the floating tab bar. Keep the
/// refresh sliver first so it still receives the viewport's overscroll.
class TabScrollLayout extends StatelessWidget {
  const TabScrollLayout({
    super.key,
    required this.controller,
    required this.onRefresh,
    required this.child,
    this.header,
    this.overlay,
    this.behavior,
    this.refreshColor,
  });

  final ScrollController controller;
  final RefreshCallback onRefresh;
  final Widget child;
  final Widget? header, overlay;
  final ScrollBehavior? behavior;
  final Color? refreshColor;

  @override
  Widget build(BuildContext context) {
    return ScrollEdgeLayout(
      header: header ?? const SizedBox.shrink(),
      headerHeight: header == null ? 0 : kToolbarHeight,
      // The home wordmark needs a solid background through the logo row.
      fadeHeight: header == null ? null : 20,
      overlay: overlay,
      body: (insets) {
        Widget scroll = CustomScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            PlatformRefresh(onRefresh: onRefresh, indicatorOffset: insets.top),
            if (usesUIKit)
              SliverToBoxAdapter(child: SizedBox(height: insets.top)),
            SliverToBoxAdapter(child: child),
            if (usesUIKit)
              SliverToBoxAdapter(
                  child: SizedBox(
                      height: (WindowLayout.of(context).bar == null
                              ? NativeTabBar.height
                              : 0) +
                          insets.bottom)),
            if (header == null)
              const SliverFillRemaining(
                  hasScrollBody: false, child: SizedBox.shrink()),
          ],
        );
        if (Platform.isAndroid) {
          scroll = RefreshIndicator(
            onRefresh: onRefresh,
            color: refreshColor,
            child: scroll,
          );
        }
        final view = ScrollsToTop(
          onScrollsToTop: (_) async {
            if (!context.mounted || !controller.hasClients) return;
            await controller.animateTo(
              controller.position.minScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          },
          child: scroll,
        );
        return behavior == null
            ? view
            : ScrollConfiguration(behavior: behavior!, child: view);
      },
    );
  }
}
