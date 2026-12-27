import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/book_library.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/read/review.dart';
import 'package:sprit/providers/selected_book.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/read/widgets/book_report_modal.dart';
import 'package:sprit/screens/read/widgets/record_share_modal.dart';
import 'package:sprit/screens/read/widgets/selected_book.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/platform_sheet.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';

class ReadCompleteScreen extends StatefulWidget {
  final int goalAmount;
  const ReadCompleteScreen({super.key, required this.goalAmount});

  @override
  State<ReadCompleteScreen> createState() => _ReadCompleteScreenState();
}

class _ReadCompleteScreenState extends State<ReadCompleteScreen> {
  bool _leaving = false;

  Future<void> _goHome() async {
    if (_leaving) return;
    _leaving = true;
    AmplitudeService().logEvent(AmplitudeEvent.recordGoHome, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid,
    });
    final completed = _bookFinished;
    if (completed) {
      final book = context.read<SelectedBookInfoState>().getSelectedBookInfo;
      try {
        await BookLibraryService.updateBookLibrary(book.bookUuid, 'AFTER');
      } catch (_) {
        // The reading record is saved independently of the library status.
      }
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      _leaving = false;
      return;
    }
    context.read<SelectedRecordInfoState>().removeSelectedRecord();
    Navigator.pushReplacementNamed(context, RouteName.home);
    if (completed) showModal(context, const ReviewModal(), false);
  }

  bool _bookFinished = false;
  @override
  Widget build(BuildContext context) {
    final record =
        context.read<SelectedRecordInfoState>().getSelectedRecordInfo;
    final timed = record.goalType == 'TIME';
    final amount = timed
        ? formatReadingDuration(widget.goalAmount)
        : '${widget.goalAmount}페이지';
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorSet.background,
        body: ScrollEdgePage(
          header: const CustomAppBar(
            label: '독서 기록',
            onlyLabel: true,
          ),
          child: Column(
            children: [
              const SelectedBook(
                padding: 10,
                isLoading: false,
              ),
              SizedBox(
                height: Scaler.height(0.03, context),
              ),
              const Text(
                '독서 완료 👏',
                style: TextStyles.readRecordTitleStyle,
              ),
              SizedBox(
                height: Scaler.height(0.01, context),
              ),
              Text(timed ? '총 $amount간 독서했어요' : '총 $amount만큼 독서했어요',
                  style: TextStyles.readRecordDescriptionStyle),
              SizedBox(
                height: Scaler.height(0.025, context),
              ),
              SvgPicture.asset(
                  record.goalAchieved
                      ? 'assets/images/read_complete_badge.svg'
                      : 'assets/images/read_fail_badge.svg',
                  width: Scaler.width(0.38, context)),
              SizedBox(
                height: Scaler.height(0.03, context),
              ),
              Text(
                record.goalAchieved
                    ? '🎉 목표 독서량을 달성했어요!'
                    : '목표 독서량을 달성하지 못했어요 🥲',
                style: TextStyles.readRecordTitleStyle.copyWith(fontSize: 22),
              ),
              SizedBox(
                height: Scaler.height(0.02, context),
              ),
              InkWell(
                onTap: () {
                  AmplitudeService().logEvent(
                    AmplitudeEvent.recordCompleteButton,
                    properties: {
                      'userUuid':
                          context.read<UserInfoState>().userInfo.userUuid,
                    },
                  );
                  setState(() {
                    _bookFinished = !_bookFinished;
                  });
                },
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '책을 끝까지 읽으셨나요?',
                      style: TextStyles.readRecordEndingTextButtonStyle,
                    ),
                    const SizedBox(
                      width: 12,
                    ),
                    SvgPicture.asset(
                      _bookFinished
                          ? 'assets/images/checkbox_blue.svg'
                          : 'assets/images/checkbox_grey.svg',
                      width: 25,
                    ),
                  ],
                ),
              ).platformButton(
                  title: '책을 끝까지 읽으셨나요?',
                  checked: _bookFinished,
                  symbol: _bookFinished ? 'checkmark.square.fill' : 'square',
                  plain: true,
                  width: 220),
              _bookFinished
                  ? Column(
                      children: [
                        SizedBox(
                          height: Scaler.height(0.01, context),
                        ),
                        InkWell(
                          onTap: () {
                            AmplitudeService().logEvent(
                              AmplitudeEvent.recordAddReportButton,
                              properties: {
                                'userUuid': context
                                    .read<UserInfoState>()
                                    .userInfo
                                    .userUuid,
                              },
                            );
                            showPlatformSheet(
                                context,
                                BookReportModal(
                                    bookUuid: context
                                        .read<SelectedBookInfoState>()
                                        .getSelectedBookInfo
                                        .bookUuid));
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
                                  '독후감 쓰기',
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
                    )
                  : Container(),
              SizedBox(
                height: Scaler.height(0.03, context),
              ),
              SizedBox(
                width: Scaler.width(0.85, context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomButton(
                      role: ButtonRole.secondary,
                      width: Scaler.width(0.85, context) * 0.5 - 5,
                      height: 50,
                      color: ColorSet.lightGrey,
                      borderColor: ColorSet.lightGrey,
                      onPressed: () {
                        AmplitudeService().logEvent(
                          AmplitudeEvent.recordShareButton,
                          properties: {
                            'userUuid':
                                context.read<UserInfoState>().userInfo.userUuid,
                          },
                        );
                        showPlatformSheet(
                            context, RecordShareModal(amount: amount));
                      },
                      child: const Text(
                        '공유하기',
                        style: TextStyles.buttonLabelStyle,
                      ),
                    ),
                    CustomButton(
                      width: Scaler.width(0.85, context) * 0.5 - 5,
                      height: 50,
                      onPressed: _goHome,
                      child:
                          const Text('홈으로', style: TextStyles.buttonLabelStyle),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
