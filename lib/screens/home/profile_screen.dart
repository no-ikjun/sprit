import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/user_info.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/popups/policy/change_nickname.dart';
import 'package:sprit/popups/policy/change_password.dart';
import 'package:sprit/popups/policy/delete_user.dart';
import 'package:sprit/popups/policy/logout.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';

import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/settings_group.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserInfoAll userInfoAll;
  bool isLoading = true;
  bool _failed = false;
  bool _editing = false;
  String? _updatedNickname;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    try {
      final info = await UserInfoService.getUserInfoAll();
      if (!mounted) return;
      setState(() {
        userInfoAll = info;
        isLoading = false;
        _failed = info.userUuid.isEmpty;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          isLoading = false;
          _failed = true;
        });
      }
    }
  }

  void _log(String name) {
    AmplitudeService().logEvent(name, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid
    });
  }

  Future<void> _nickname() async {
    if (_editing) return;
    _editing = true;
    _log(AmplitudeEvent.profileChangeNickname);
    final current = _updatedNickname ?? userInfoAll.userNickame;
    try {
      if (!usesUIKit) {
        await showModal(
            context, ChangeNickname(nickname: current, callback: _load), false);
        if (mounted) {
          _updatedNickname =
              context.read<UserInfoState>().userInfo.userNickname;
        }
        return;
      }
      final value = await const MethodChannel('sprit/alerts')
          .invokeMethod<String>('nickname', {'nickname': current});
      if (!mounted || value == null) return;
      final next = value.trim();
      if (next == current ||
          next.characters.length < 2 ||
          next.characters.length > 8) {
        return;
      }
      final user = context.read<UserInfoState>();
      await UserInfoService.changeNickname(next);
      if (user.userInfo.userUuid == userInfoAll.userUuid) {
        user.updateNickname(next);
      }
      if (mounted) setState(() => _updatedNickname = next);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('닉네임을 변경하지 못했어요. 다시 시도해주세요.')));
      }
    } finally {
      _editing = false;
    }
  }

  void _password() {
    _log(AmplitudeEvent.profileChangePassword);
    showModal(context, ChangePassword(callback: _load), false);
  }

  void _logout() {
    _log(AmplitudeEvent.profileLogoutClick);
    showModal(context, const LogoutConfirm(), false);
  }

  void _withdraw() {
    _log(AmplitudeEvent.profileDeleteClick);
    showModal(context, const DeleteUser(), false);
  }

  String get _date {
    final date = DateTime.tryParse(userInfoAll.registeredAt)?.toLocal();
    if (date == null) return '—';
    if (!usesUIKit) return userInfoAll.registeredAt.split('T').first;
    return '${date.year}년 ${date.month}월 ${date.day}일';
  }

  Widget _account() {
    final type = userInfoAll.registerType;
    final login = switch (type) {
      'LOCAL' => '아이디',
      'APPLE' => 'Apple',
      'KAKAO' => '카카오',
      _ => type
    };
    return Column(children: [
      const SizedBox(height: 28),
      SettingsGroup(title: '계정', rows: [
        SettingsRow(
            label: '닉네임',
            value: _updatedNickname ?? userInfoAll.userNickame,
            onTap: _nickname,
            hint: '닉네임 변경'),
        SettingsRow(label: '로그인 방식', value: login),
        if (type == 'LOCAL') SettingsRow(label: '비밀번호 변경', onTap: _password),
        SettingsRow(label: '가입일', value: _date),
      ]),
      const SizedBox(height: 28),
      FractionallySizedBox(
          widthFactor: .85,
          child: CustomButton(
              role: ButtonRole.secondary,
              onPressed: _logout,
              width: double.infinity,
              height: 46,
              child: const Text('로그아웃',
                  style: TextStyles.notificationControlTitleStyle))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgePage(
        header: const CustomAppBar(
          label: '회원정보',
        ),
        footer: usesUIKit
            ? SafeArea(
                top: false,
                child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                        heightFactor: 1,
                        child: NativeButton(
                            title: '회원 탈퇴',
                            plain: true,
                            width: 112,
                            fontSize: 15,
                            foregroundColor: ColorSet.actionDestructive,
                            onPressed: _withdraw))))
            : SafeArea(
                top: false,
                child: InkWell(
                  onTap: _withdraw,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '회원 탈퇴',
                        style: TextStyles.myLibraryBookReportButtonStyle,
                      ),
                      SvgPicture.asset(
                        'assets/images/right_arrow_grey.svg',
                        width: 18,
                      ),
                    ],
                  ),
                )),
        child: isLoading
            ? const Column(
                children: [
                  SizedBox(
                    height: 80,
                  ),
                  Center(
                    child: PlatformSpinner(radius: 20),
                  ),
                ],
              )
            : _failed
                ? Center(
                    child:
                        SearchFeedback(title: '회원정보를 불러오지 못했어요', retry: _load))
                : usesUIKit
                    ? _account()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 80,
                          ),
                          Text(
                            '닉네임',
                            style: TextStyles.loginLabel.copyWith(
                              color: ColorSet.secondary(ColorSet.semiDarkGrey),
                            ),
                          ),
                          const SizedBox(
                            height: 6,
                          ),
                          Container(
                            width: Scaler.width(0.85, context),
                            height: 50,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            decoration: BoxDecoration(
                              color: ColorSet.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: ColorSet.lightGrey,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context
                                      .watch<UserInfoState>()
                                      .userInfo
                                      .userNickname,
                                  style: TextStyles
                                      .myLibraryBookReportButtonStyle
                                      .copyWith(
                                    color: ColorSet.text,
                                  ),
                                ),
                                InkWell(
                                  onTap: _nickname,
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '닉네임 변경',
                                        style: TextStyles
                                            .myLibraryBookReportButtonStyle,
                                      ),
                                      SvgPicture.asset(
                                        'assets/images/right_arrow_grey.svg',
                                        width: 18,
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 18,
                          ),
                          Text(
                            userInfoAll.registerType == "LOCAL"
                                ? '비밀번호'
                                : '소셜 로그인',
                            style: TextStyles.loginLabel.copyWith(
                              color: ColorSet.secondary(ColorSet.semiDarkGrey),
                            ),
                          ),
                          const SizedBox(
                            height: 6,
                          ),
                          Container(
                            width: Scaler.width(0.85, context),
                            height: 50,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            decoration: BoxDecoration(
                              color: ColorSet.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: ColorSet.lightGrey,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                userInfoAll.registerType == "LOCAL"
                                    ? Container()
                                    : Text(
                                        userInfoAll.registerType == "APPLE"
                                            ? "Apple"
                                            : "카카오",
                                        style: TextStyles
                                            .myLibraryBookReportButtonStyle
                                            .copyWith(
                                          color: ColorSet.text,
                                        ),
                                      ),
                                userInfoAll.registerType == "LOCAL"
                                    ? InkWell(
                                        onTap: _password,
                                        splashColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '비밀번호 변경',
                                              style: TextStyles
                                                  .myLibraryBookReportButtonStyle,
                                            ),
                                            SvgPicture.asset(
                                              'assets/images/right_arrow_grey.svg',
                                              width: 18,
                                            ),
                                          ],
                                        ),
                                      )
                                    : Container()
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 18,
                          ),
                          Text(
                            '가입일',
                            style: TextStyles.loginLabel.copyWith(
                              color: ColorSet.secondary(ColorSet.semiDarkGrey),
                            ),
                          ),
                          const SizedBox(
                            height: 6,
                          ),
                          Container(
                            width: Scaler.width(0.85, context),
                            height: 50,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            decoration: BoxDecoration(
                              color: ColorSet.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: ColorSet.lightGrey,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _date,
                                  style: TextStyles
                                      .myLibraryBookReportButtonStyle
                                      .copyWith(
                                    color: ColorSet.text,
                                  ),
                                ),
                                Container()
                              ],
                            ),
                          ),
                          const SizedBox(
                            height: 40,
                          ),
                          CustomButton(
                            role: ButtonRole.secondary,
                            onPressed: _logout,
                            width: Scaler.width(0.85, context),
                            height: 45,
                            color: ColorSet.lightGrey,
                            borderColor: ColorSet.lightGrey,
                            child: const Text(
                              '로그아웃',
                              style: TextStyles.loginButtonStyle,
                            ),
                          ),
                        ],
                      ),
      ),
    );
  }
}
