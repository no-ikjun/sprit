import 'package:flutter/cupertino.dart' show CupertinoButton, CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/policy/logout.dart';
import 'package:sprit/providers/new_notice.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/ios/window_layout.dart';
import 'package:url_launcher/url_launcher.dart';

/// Keep the home menu and the drawer's close action under the same fingertip.
class HomeDrawerButton extends StatelessWidget {
  const HomeDrawerButton({super.key, required this.onPressed}) : _close = false;
  const HomeDrawerButton.close({super.key, required this.onPressed})
      : _close = true;

  final VoidCallback onPressed;
  final bool _close;

  @override
  Widget build(BuildContext context) {
    const iconSize = 30.0;
    const targetSize = 44.0;
    final inset = Scaler.width(0.075, context);
    if (_close && !usesUIKit) {
      return InkWell(
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        onTap: onPressed,
        child: const Icon(Icons.close_rounded, color: ColorSet.grey, size: 28),
      );
    }
    final hasNotice = !_close && context.watch<NewNoticeState>().newNotice;
    final label = hasNotice ? '메뉴, 새 공지 있음' : '메뉴';
    final menu = Stack(
      alignment: Alignment.topRight,
      children: [
        if (hasNotice)
          const DecoratedBox(
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: ColorSet.primary),
            child: SizedBox.square(dimension: 5),
          ),
        SvgPicture.asset('assets/images/hamburger_icon.svg', width: iconSize),
      ],
    );
    if (!usesUIKit) {
      return IconButton(
        tooltip: label,
        iconSize: iconSize,
        splashColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        padding: EdgeInsets.only(right: inset),
        icon: menu,
        onPressed: onPressed,
      );
    }

    final side = WindowLayout.of(context).action(0);
    if (side != null) {
      // A Flutter control keeps the drawer contents above the page throughout
      // the slide animation. The X occupies exactly the same spot as the menu.
      final button = DecoratedBox(
        decoration: const BoxDecoration(
          color: ColorSet.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
        ),
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          child: _close
              ? const Icon(CupertinoIcons.xmark,
                  size: 20, color: ColorSet.textPrimary, semanticLabel: '닫기')
              : Tooltip(
                  message: label,
                  child: Stack(
                    alignment: Alignment.topRight,
                    children: [
                      const Icon(CupertinoIcons.line_horizontal_3,
                          size: 23, color: ColorSet.textPrimary),
                      if (hasNotice)
                        const CircleAvatar(
                            radius: 3, backgroundColor: ColorSet.primary),
                    ],
                  )),
        ),
      );
      return _close ? button : WindowAction(rect: side, child: button);
    }

    // Keep the original icon inset while expanding the hit area on both sides.
    // An embedded UIKit view here can obscure the Flutter rows in the drawer.
    return Padding(
      padding: EdgeInsets.only(right: inset - (targetSize - iconSize) / 2),
      child: SizedBox.square(
        dimension: targetSize,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          child: _close
              ? const Icon(CupertinoIcons.xmark,
                  size: 22, color: ColorSet.textPrimary, semanticLabel: '닫기')
              : Tooltip(message: label, child: menu),
        ),
      ),
    );
  }
}

class NavDrawer extends StatelessWidget {
  const NavDrawer({super.key, this.onLeft = false});
  final bool onLeft;

  @override
  Widget build(BuildContext context) {
    final side = WindowLayout.of(context).action(0);
    final view = View.of(context);
    final screenWidth = view.physicalSize.width / view.devicePixelRatio;
    final safe = MediaQuery.paddingOf(context);
    final width = Scaler.width(0.66, context) +
        (usesUIKit ? (onLeft ? safe.left : safe.right) : 0);
    final menu = _menu(context, side == null);
    return Drawer(
      width: width,
      elevation: 0,
      backgroundColor: ColorSet.white,
      child: side == null
          ? menu
          : Stack(
              fit: StackFit.expand,
              children: [
                menu,
                Positioned(
                  top: side.top,
                  left:
                      onLeft ? side.left.clamp(0.0, width - side.width) : null,
                  right: onLeft
                      ? null
                      : (screenWidth - side.right)
                          .clamp(0.0, width - side.width),
                  width: side.width,
                  height: side.height,
                  child: HomeDrawerButton.close(
                      onPressed: () => Navigator.pop(context)),
                ),
              ],
            ),
    );
  }

  Widget _menu(BuildContext context, bool inlineClose) => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (usesUIKit && inlineClose)
              SizedBox(
                height: kToolbarHeight,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: HomeDrawerButton.close(
                      onPressed: () => Navigator.pop(context)),
                ),
              ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: Scaler.width(0.075, context),
                  vertical: Scaler.height(0.01, context),
                ),
                children: [
                  if (!usesUIKit) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: HomeDrawerButton.close(
                          onPressed: () => Navigator.pop(context)),
                    ),
                  ],
                  const SizedBox(
                    height: 20,
                  ),
                  InkWell(
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () {
                      AmplitudeService().logEvent(
                        AmplitudeEvent.drawerNoticeClick,
                        properties: {
                          'userUuid':
                              context.read<UserInfoState>().userInfo.userUuid,
                        },
                      );
                      Navigator.pop(context);
                      Navigator.pushNamed(context, RouteName.notice);
                    },
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Row(
                          children: [
                            Stack(
                              children: [
                                SvgPicture.asset(
                                  'assets/images/bell_icon.svg',
                                  height: 18,
                                ),
                                context.watch<NewNoticeState>().newNotice
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                        ),
                                        child: Container(
                                          width: 5,
                                          height: 5,
                                          decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(2.5),
                                            ),
                                            color: ColorSet.primary,
                                          ),
                                        ),
                                      )
                                    : Container(),
                              ],
                            ),
                            const SizedBox(
                              width: 15,
                            ),
                            const Text(
                              '공지사항',
                              style: TextStyles.navDrawerLabelStyle,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 23,
                  ),
                  InkWell(
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () {
                      AmplitudeService().logEvent(
                        AmplitudeEvent.drawerSettingClick,
                        properties: {
                          'userUuid':
                              context.read<UserInfoState>().userInfo.userUuid,
                        },
                      );
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/notification');
                    },
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/setting_semidark.svg',
                          width: 18,
                        ),
                        const SizedBox(
                          width: 15,
                        ),
                        const Text(
                          '알림설정',
                          style: TextStyles.navDrawerLabelStyle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 23,
                  ),
                  InkWell(
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () {
                      AmplitudeService().logEvent(
                        AmplitudeEvent.drawerProfileClick,
                        properties: {
                          'userUuid':
                              context.read<UserInfoState>().userInfo.userUuid,
                        },
                      );
                      Navigator.pop(context);
                      Navigator.pushNamed(context, RouteName.profile);
                    },
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/info_icon.svg',
                          width: 17,
                        ),
                        const SizedBox(
                          width: 15,
                        ),
                        const Text(
                          '회원정보 확인',
                          style: TextStyles.navDrawerLabelStyle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 23,
                  ),
                  InkWell(
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () {
                      AmplitudeService().logEvent(
                        AmplitudeEvent.drawerQuestionClick,
                        properties: {
                          'userUuid':
                              context.read<UserInfoState>().userInfo.userUuid,
                        },
                      );
                      Uri url = Uri(
                        scheme: 'mailto',
                        path: "sprit@ikjun.com",
                        queryParameters: {
                          'subject': 'SPRIT문의',
                          'body': '',
                        },
                      );
                      Navigator.pop(context);
                      launchUrl(url);
                    },
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/chat_icon.svg',
                          width: 17,
                        ),
                        const SizedBox(
                          width: 15,
                        ),
                        const Text(
                          '문의하기',
                          style: TextStyles.navDrawerLabelStyle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 23,
                  ),
                  InkWell(
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    onTap: () async {
                      AmplitudeService().logEvent(
                        AmplitudeEvent.drawerLogoutClick,
                        properties: {
                          'userUuid':
                              context.read<UserInfoState>().userInfo.userUuid,
                        },
                      );
                      showModal(context, const LogoutConfirm(), false);
                    },
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/logout_icon.svg',
                          width: 17,
                        ),
                        const SizedBox(
                          width: 15,
                        ),
                        const Text(
                          '로그아웃',
                          style: TextStyles.navDrawerLabelStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
