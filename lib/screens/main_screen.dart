import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/providers/navigation.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/analytics/analytics_screen.dart';
import 'package:sprit/screens/home/home_screen.dart';
import 'package:sprit/screens/library/my_library_screen.dart';
import 'package:sprit/screens/social/social_screen.dart';
import 'package:sprit/widgets/bottom_navigation_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/nav_drawer.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<String> _tabClickEvents = [
    AmplitudeEvent.menuHomeClick,
    AmplitudeEvent.menuAnalyticsClick,
    AmplitudeEvent.menuSocialClick,
    AmplitudeEvent.menuLibraryClick,
  ];

  void _onTabTap(int index) {
    AmplitudeService().logEvent(
      _tabClickEvents[index],
      properties: {
        'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      },
    );
    context.read<NavigationProvider>().selectTab(index);
  }

  void _onRecordTap() {
    AmplitudeService().logEvent(
      AmplitudeEvent.menuRecordClick,
      properties: {
        'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      },
    );
    Navigator.pushNamed(context, RouteName.recordSetting, arguments: '');
  }

  Widget _getTabWidget(int index) {
    switch (index) {
      case 0:
        return const HomePage();
      case 1:
        return const AnalyticsScreen();
      case 2:
        return const SocialScreen();
      case 3:
        return const MyLibraryScreen();
      default:
        return const Text('Other Tab');
    }
  }

  @override
  void initState() {
    super.initState();
    AmplitudeService().logEvent(
      'Sign Up',
      properties: {
        'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      },
    );
  }

  Widget _buildIOSScaffold(NavigationProvider navigationProvider) {
    final layout = WindowLayout.of(context);
    final media = MediaQuery.of(context);
    final rail = layout.bar;
    final available = media.size.width - media.padding.horizontal;
    final column = layout.columnWidth(media);
    final width = layout.singleWidth(column);
    final margin = column == available ? (available - width) / 2 : 0.0;
    final bottomWidth = layout.regular ? width.clamp(0.0, 480.0) : width;
    final hinge = layout.division;
    final barLeft = hinge != null && hinge.height > hinge.width
        ? media.padding.left
        : (media.size.width -
                bottomWidth +
                media.padding.left -
                media.padding.right) /
            2;
    final menu = layout.action(0);
    final onLeft = menu != null && menu.center.dx < media.size.width / 2;
    final drawer = MediaQuery(
      data: media.copyWith(
        size: Size(width, media.size.height),
        padding: onLeft
            ? media.padding.copyWith(left: media.padding.left + margin)
            : media.padding.copyWith(right: media.padding.right + margin),
      ),
      child: NavDrawer(onLeft: onLeft),
    );
    final atStart = menu != null &&
        onLeft == (Directionality.of(context) == TextDirection.ltr);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: ColorSet.background,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorSet.background,
        drawer: atStart ? drawer : null,
        endDrawer: atStart ? null : drawer,
        body: Stack(
          children: [
            Positioned.fill(
                child: WindowContent(
                    tabs: true,
                    child: _getTabWidget(navigationProvider.selectedIndex))),
            Positioned(
              left: rail?.left ?? barLeft,
              width: rail?.width ?? bottomWidth,
              top: rail?.top,
              height: rail?.height,
              bottom: rail == null ? 0 : null,
              child: NativeTabBar(
                vertical: rail != null,
                index: navigationProvider.selectedIndex,
                onTab: _onTabTap,
                onRecord: _onRecordTap,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigationProvider = Provider.of<NavigationProvider>(context);
    if (usesUIKit) {
      return _buildIOSScaffold(navigationProvider);
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: ColorSet.background,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorSet.background,
        endDrawer: const NavDrawer(),
        bottomNavigationBar: ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: 90,
          ),
          child: Container(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: ColorSet.primary.withValues(alpha: 0.1),
                  spreadRadius: 0,
                  blurRadius: 4,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: CustomBottomNavigationBar(
              selectedIndex: navigationProvider.selectedIndex,
              onTab: _onTabTap,
              onRecord: _onRecordTap,
            ),
          ),
        ),
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: ColorSet.background,
          ),
          child: _getTabWidget(navigationProvider.selectedIndex),
        ),
      ),
    );
  }
}
