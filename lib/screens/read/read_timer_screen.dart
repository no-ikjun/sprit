import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/core/reading_widgets.dart';
import 'package:sprit/popups/read/close_confirm.dart';
import 'package:sprit/popups/read/end_page.dart';
import 'package:sprit/popups/read/end_time.dart';
import 'package:sprit/providers/selected_book.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/read/widgets/phrase_modal.dart';
import 'package:sprit/screens/read/widgets/selected_book.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/platform_sheet.dart';
import 'package:sprit/widgets/remove_glow.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';

class ReadTimerScreen extends StatefulWidget {
  const ReadTimerScreen(
      {super.key,
      this.initialElapsed = Duration.zero,
      this.initiallyPaused = false});
  final bool initiallyPaused;
  final Duration initialElapsed;

  @override
  State<ReadTimerScreen> createState() => _ReadTimerScreenState();
}

class _ReadTimerScreenState extends State<ReadTimerScreen>
    with WidgetsBindingObserver {
  late final RecordInfo _session;
  bool _discarding = false;
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isRunning = true;
  DateTime? _lastPausedTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _session = context.read<SelectedRecordInfoState>().getSelectedRecordInfo;
    _elapsedSeconds = widget.initialElapsed.inSeconds;
    if (widget.initiallyPaused) {
      _isRunning = false;
      _syncActivity();
    } else {
      _startTimer();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused && _lastPausedTime == null) {
      _timer?.cancel();
      _lastPausedTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed && _lastPausedTime != null) {
      final paused = DateTime.now().difference(_lastPausedTime!);
      _lastPausedTime = null;
      if (_isRunning) {
        if (!paused.isNegative) _elapsedSeconds += paused.inSeconds;
        _startTimer();
      }
    }
  }

  void _syncActivity() {
    if (!usesUIKit ||
        !identical(_session,
            context.read<SelectedRecordInfoState>().getSelectedRecordInfo)) {
      return;
    }
    ReadingWidgets.sync(
      id: _session.recordUuid,
      title: context.read<SelectedBookInfoState>().getSelectedBookInfo.title,
      elapsed: _elapsedSeconds,
      running: _isRunning,
      timed: _session.goalType == 'TIME',
      goal: _session.goalScale,
      firstPage: _session.pageStart,
    );
  }

  void _startTimer() {
    _timer?.cancel();
    if (_lastPausedTime != null) return;
    final start = _elapsedSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _elapsedSeconds = start + timer.tick);
    });
    setState(() => _isRunning = true);
    _syncActivity();
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
    _syncActivity();
  }

  Future<void> _discardRecord() async {
    if (_discarding) return;
    setState(() => _discarding = true);
    final records = context.read<SelectedRecordInfoState>();
    final id = records.getSelectedRecordInfo.recordUuid;
    try {
      await RecordService.deleteRecord(id);
      ReadingWidgets.end(id);
    } catch (_) {
      if (mounted) {
        setState(() => _discarding = false);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('기록을 중지하지 못했어요. 다시 시도해주세요.')));
      }
      return;
    }
    if (!mounted || records.getSelectedRecordInfo.recordUuid != id) return;
    _timer?.cancel();
    records.removeSelectedRecord();
    if (ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  String _formatTime(int seconds) {
    final int hours = seconds ~/ 3600;
    final int minutes = (seconds % 3600) ~/ 60;
    final int secondsLeft = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secondsLeft.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final RecordInfo selectedRecordInfo =
        context.read<SelectedRecordInfoState>().getSelectedRecordInfo;

    Future<void> confirmClose() async {
      if (_discarding) return;
      AmplitudeService().logEvent(
        AmplitudeEvent.recordCloseButton,
        properties: {
          'userUuid': context.read<UserInfoState>().userInfo.userUuid,
          'recordUuid': selectedRecordInfo.recordUuid,
        },
      );
      final discard = await showModal<bool>(
        context,
        CloseConfirm(
          onLeftPressed: () => Navigator.pop(context, false),
          onRightPressed: () => Navigator.pop(context, true),
        ),
        false,
      );
      if (discard == true &&
          context.mounted &&
          ModalRoute.of(context)?.isCurrent == true) {
        await _discardRecord();
      }
    }

    void confirmEnd() {
      if (_discarding) return;
      AmplitudeService().logEvent(
        AmplitudeEvent.recordEndButton,
        properties: {
          'userUuid': context.read<UserInfoState>().userInfo.userUuid,
        },
      );
      showModal(
          context,
          selectedRecordInfo.goalType == 'TIME'
              ? EndTime(time: _elapsedSeconds)
              : EndPage(time: _elapsedSeconds),
          false);
    }

    return PopScope(
      canPop: false,
      child: AbsorbPointer(
          absorbing: _discarding,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: ColorSet.background,
            body: ScrollEdgePage(
              header: const CustomAppBar(
                label: '독서 기록',
                onlyLabel: true,
              ),
              behavior: RemoveGlow(),
              child: Column(
                children: [
                  const SelectedBook(
                    padding: 10,
                    isLoading: false,
                  ),
                  SizedBox(
                    height: Scaler.height(0.03, context),
                  ),
                  Text(
                    _isRunning ? '독서 기록 중 🔥' : '잠시 쉬는 중 😴',
                    style: TextStyles.readRecordTitleStyle,
                  ),
                  SizedBox(
                    height: Scaler.height(0.03, context),
                  ),
                  Container(
                    width: Scaler.width(0.6, context),
                    height: Scaler.width(0.6, context),
                    decoration: BoxDecoration(
                      color: ColorSet.white,
                      borderRadius: BorderRadius.circular(
                        Scaler.width(0.63, context),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: ColorSet.primary.withValues(alpha: 0.3),
                          offset: const Offset(0, 0),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 25),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              const Text(
                                '독서 목표',
                                style: TextStyles.timerGoalTitleStyle,
                              ),
                              const SizedBox(
                                height: 2,
                              ),
                              Text(
                                getGoalString(
                                  selectedRecordInfo.goalType,
                                  selectedRecordInfo.goalScale,
                                ),
                                style: TextStyles.timerGoalDescriptionStyle,
                              ),
                            ],
                          ),
                          Text(
                            _formatTime(_elapsedSeconds),
                            style: TextStyles.timerTimeStyle,
                          ),
                          Column(
                            children: [
                              const SizedBox(
                                height: 6,
                              ),
                              InkWell(
                                onTap: () {
                                  AmplitudeService().logEvent(
                                    _isRunning
                                        ? AmplitudeEvent.recordPauseButton
                                        : AmplitudeEvent.recordPlayButton,
                                    properties: {
                                      'userUuid': context
                                          .read<UserInfoState>()
                                          .userInfo
                                          .userUuid,
                                      'recordUuid':
                                          selectedRecordInfo.recordUuid,
                                    },
                                  );
                                  if (_isRunning) {
                                    _stopTimer();
                                  } else {
                                    _startTimer();
                                  }
                                },
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                child: SvgPicture.asset(
                                  _isRunning
                                      ? 'assets/images/pause_button.svg'
                                      : 'assets/images/play_button.svg',
                                  width: Scaler.width(0.6, context) * 0.2,
                                  height: Scaler.width(0.6, context) * 0.2,
                                  semanticsLabel: _isRunning ? '일시정지' : '독서 재개',
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: Scaler.height(0.03, context),
                  ),
                  Column(
                    children: [
                      Text(
                        '기억하고 싶은 내용이 있다면?',
                        style: TextStyles.timerLeaveMentStyle,
                      ),
                      const SizedBox(
                        height: 9,
                      ),
                      InkWell(
                        onTap: () {
                          AmplitudeService().logEvent(
                            AmplitudeEvent.recordAddPhraseButton,
                            properties: {
                              'userUuid': context
                                  .read<UserInfoState>()
                                  .userInfo
                                  .userUuid,
                              'recordUuid': selectedRecordInfo.recordUuid,
                            },
                          );
                          showPlatformSheet(
                              context,
                              PhraseModal(
                                  bookUuid: context
                                      .read<SelectedBookInfoState>()
                                      .getSelectedBookInfo
                                      .bookUuid),
                              roundBottom: false);
                        },
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: ColorSet.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                offset: const Offset(0, 0),
                                blurRadius: 4,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '문구 남기기',
                                style: TextStyles.timerLeaveButtonStyle,
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              SvgPicture.asset(
                                'assets/images/write_icon.svg',
                                width: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: Scaler.height(0.03, context),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (usesUIKit)
                        CustomButton(
                          role: ButtonRole.secondary,
                          width: Scaler.width(.28, context),
                          height: 46,
                          onPressed: confirmClose,
                          child: const Text('닫기',
                              style: TextStyles.buttonLabelStyle),
                        )
                      else
                        InkWell(
                          onTap: confirmClose,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Container(
                            height: Scaler.height(0.07, context),
                            decoration: BoxDecoration(
                              color: ColorSet.lightGrey,
                              borderRadius: BorderRadius.circular(
                                Scaler.height(0.035, context),
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: Scaler.height(0.04, context),
                            ),
                            child: const Center(
                              child: Text(
                                '닫기',
                                style: TextStyles.timerEndingButtonStyle,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(
                        width: 10,
                      ),
                      if (usesUIKit)
                        CustomButton(
                          role: ButtonRole.primary,
                          width: Scaler.width(.54, context),
                          height: 46,
                          onPressed: confirmEnd,
                          child: const Text('저장 및 독서 종료',
                              style: TextStyles.buttonLabelStyle),
                        )
                      else
                        InkWell(
                          onTap: confirmEnd,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Container(
                            height: Scaler.height(0.07, context),
                            decoration: BoxDecoration(
                              color: ColorSet.primary,
                              borderRadius: BorderRadius.circular(
                                Scaler.height(0.035, context),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      ColorSet.primary.withValues(alpha: 0.3),
                                  offset: const Offset(0, 4),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: Scaler.height(0.015, context),
                            ),
                            child: const Center(
                              child: Text(
                                '저장 및 독서 종료',
                                style: TextStyles.timerEndingButtonStyle,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
