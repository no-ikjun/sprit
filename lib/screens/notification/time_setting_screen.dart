import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/apis/services/notification.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/providers/fcm_token.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';

import 'package:sprit/screens/read/widgets/reading_action_bar.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';

// Server slots 1…12 represent AM, 13…24 PM. Midnight is 12 and noon is 24.
String notificationHourLabel(int slot) {
  if (slot < 1 || slot > 24) return '미설정';
  return '${slot <= 12 ? '오전' : '오후'} ${(slot - 1) % 12 + 1}시';
}

class TimeSettingScreen extends StatefulWidget {
  const TimeSettingScreen({super.key});

  @override
  State<TimeSettingScreen> createState() => _TimeSettingScreenState();
}

class _TimeSettingScreenState extends State<TimeSettingScreen> {
  int _selectedSectionIndex = 1;
  int _selectedTimeIndex = 7;
  bool isLoading = true;
  bool _failed = false;
  bool _saving = false;
  int get _slot => _selectedSectionIndex * 12 + _selectedTimeIndex + 1;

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
      final info = await NotificationService.getTimeAgreeInfo(
          context.read<FcmTokenState>().fcmToken);
      if (!mounted) return;
      final slot = info.time01 >= 1 && info.time01 <= 24 ? info.time01 : 20;
      setState(() {
        _selectedSectionIndex = (slot - 1) ~/ 12;
        _selectedTimeIndex = (slot - 1) % 12;
        isLoading = false;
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

  Future<void> _save(int slot) async {
    if (isLoading || _saving || _failed) return;
    setState(() => _saving = true);
    try {
      await NotificationService.updateOnlyTime(
          context.read<FcmTokenState>().fcmToken, slot);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, slot);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('시간을 저장하지 못했어요. 다시 시도해주세요.')));
    }
  }

  Widget _ios() => ScrollEdgePage(
      header: const CustomAppBar(label: '시간 설정'),
      footer: isLoading || _failed
          ? null
          : ReadingActionBar(
              title: _saving ? '저장 중…' : '적용하기', onPressed: () => _save(_slot)),
      child: isLoading
          ? const Center(child: PlatformSpinner(radius: 17))
          : _failed
              ? Center(
                  child:
                      SearchFeedback(title: '알림 시간을 불러오지 못했어요', retry: _load))
              : FractionallySizedBox(
                  widthFactor: .85,
                  child: AbsorbPointer(
                      absorbing: _saving,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                                padding: const EdgeInsets.fromLTRB(4, 20, 4, 9),
                                child: Text('독서 시간 알림',
                                    style: TextStyles.notificationLabelStyle
                                        .copyWith(fontSize: 14))),
                            Container(
                                height: 200,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                    color: ColorSet.surfaceCard,
                                    borderRadius: BorderRadius.circular(14)),
                                child: NativeControl('hours',
                                    captureDrag: true,
                                    properties: {
                                      'period': _selectedSectionIndex,
                                      'hour': _selectedTimeIndex
                                    }, onEvent: (event, value) {
                                  if (_saving ||
                                      event != 'change' ||
                                      value is! List ||
                                      value.length != 2) {
                                    return;
                                  }
                                  setState(() {
                                    _selectedSectionIndex = value[0] as int;
                                    _selectedTimeIndex = value[1] as int;
                                  });
                                })),
                            const SizedBox(height: 20),
                            Text('매일 ${notificationHourLabel(_slot)}에 알림을 받아요.',
                                textAlign: TextAlign.center,
                                style: TextStyles
                                    .notificationTimeSettingDescriptionStyle),
                            const SizedBox(height: 10),
                            Center(
                                child: NativeButton(
                                    title: '오후 8시로 초기화',
                                    fontSize: 14,
                                    compact: true,
                                    width: 166,
                                    foregroundColor: ColorSet.textAction,
                                    color: ColorSet.surfaceControl,
                                    onPressed: () {
                                      if (!_saving) {
                                        setState(() {
                                          _selectedSectionIndex = 1;
                                          _selectedTimeIndex = 7;
                                        });
                                      }
                                    })),
                          ]))));

  @override
  Widget build(BuildContext context) {
    if (usesUIKit) {
      return Scaffold(backgroundColor: ColorSet.background, body: _ios());
    }
    if (_failed) {
      return Scaffold(
          appBar: AppBar(title: const Text('알림 설정')),
          body: Center(
              child: SearchFeedback(title: '알림 시간을 불러오지 못했어요', retry: _load)));
    }
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgePage(
        header: const CustomAppBar(
          label: "알림 설정",
        ),
        topGap: 10,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '독서 시간 알림 설정 ⏰',
                        style: TextStyles.notificationTimeSettingTitleStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                isLoading
                    ? const SizedBox(
                        height: 170,
                        child: Center(
                          child: PlatformSpinner(radius: 17),
                        ),
                      )
                    : Container(
                        width: Scaler.width(0.85, context),
                        height: 170,
                        decoration: BoxDecoration(
                          color: ColorSet.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              offset: const Offset(0, 4),
                              blurRadius: 30,
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: Scaler.width(0.80, context),
                              height: 32,
                              decoration: BoxDecoration(
                                color: CupertinoColors.tertiarySystemFill,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: Scaler.width(0.2, context),
                                  height: 150,
                                  child: CupertinoPicker(
                                    scrollController:
                                        FixedExtentScrollController(
                                      initialItem: _selectedSectionIndex,
                                    ),
                                    backgroundColor: Colors.transparent,
                                    selectionOverlay: null,
                                    itemExtent: 32.0,
                                    onSelectedItemChanged: (int index) {
                                      setState(() {
                                        _selectedSectionIndex = index;
                                      });
                                    },
                                    children: const <Widget>[
                                      Center(child: Text('오전')),
                                      Center(child: Text('오후')),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: Scaler.width(0.25, context),
                                  height: 150,
                                  child: CupertinoPicker(
                                    scrollController:
                                        FixedExtentScrollController(
                                      initialItem: _selectedTimeIndex,
                                    ),
                                    backgroundColor: Colors.transparent,
                                    selectionOverlay: null,
                                    itemExtent: 32.0,
                                    onSelectedItemChanged: (int index) {
                                      setState(() {
                                        _selectedTimeIndex = index;
                                      });
                                    },
                                    children:
                                        List<Widget>.generate(12, (int index) {
                                      return Center(
                                          child: Text('${index + 1} : 00'));
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                const SizedBox(
                  height: 25,
                ),
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomButton(
                        role: ButtonRole.secondary,
                        onPressed: () => _save(20),
                        width: Scaler.width(0.85 * 0.4, context) - 5,
                        height: 45,
                        color: ColorSet.lightGrey,
                        borderColor: ColorSet.lightGrey,
                        child: const Text(
                          '초기화',
                          style: TextStyles.loginButtonStyle,
                        ),
                      ),
                      CustomButton(
                        onPressed: () => _save(_slot),
                        width: Scaler.width(0.85 * 0.6, context) - 5,
                        height: 45,
                        child: const Text(
                          '적용하기',
                          style: TextStyles.loginButtonStyle,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
            Column(
              children: [
                SizedBox(
                  width: Scaler.width(0.85, context),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/images/information_grey_icon.svg',
                        width: 14,
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      Text(
                        '독서 시간 알림은 하루에 한 번씩 발송됩니다.',
                        style:
                            TextStyles.notificationTimeSettingInformationStyle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
