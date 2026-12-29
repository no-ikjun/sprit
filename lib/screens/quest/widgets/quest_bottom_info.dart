import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/quest.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/screens/quest/quest_availability.dart';
import 'package:sprit/popups/quest/already_applied.dart';
import 'package:sprit/popups/quest/apply_phone.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/native_components.dart';

class QuestBottomInfo extends StatefulWidget {
  final QuestInfo quest;
  const QuestBottomInfo({super.key, required this.quest});

  @override
  State<QuestBottomInfo> createState() => _QuestBottomInfoState();
}

class _QuestBottomInfoState extends State<QuestBottomInfo> {
  Timer? _timer;
  bool _checking = false;
  QuestAvailability get _status => widget.quest.availabilityAt(DateTime.now());

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(QuestBottomInfo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quest != widget.quest) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final wait = widget.quest.nextUpdate(DateTime.now());
    if (wait == null) return;
    _timer = Timer(wait, () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_checking || _status != QuestAvailability.open) return;
    _checking = true;
    try {
      final info = await QuestService.findQuestApply(widget.quest.questUuid);
      if (!mounted || _status != QuestAvailability.open) return;
      if (info.applyUuid.isNotEmpty) {
        await showModal(context, const AlreadyAppliedQuest(), false);
        return;
      }
      AmplitudeService().logEvent(AmplitudeEvent.questApplyButton, properties: {
        'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      });
      await showModal(
          context, QuestApplyPhone(questUuid: widget.quest.questUuid), false);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('참여 정보를 확인하지 못했어요. 다시 시도해주세요.')));
      }
    } finally {
      _checking = false;
    }
  }

  Widget _closed(QuestAvailability status) => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 12),
          child: FractionallySizedBox(
              widthFactor: .85,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Expanded(
                      child: Text(status.description,
                          style: TextStyles.questDetailBottomDatatyle
                              .copyWith(fontSize: 17))),
                  const SizedBox(width: 8),
                  Text('참여 ${widget.quest.applyCount}명',
                      style: TextStyles.questDetailBottomMenuStyle
                          .copyWith(color: ColorSet.textSecondary)),
                ]),
                const SizedBox(height: 16),
                Semantics(
                    button: true,
                    enabled: false,
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: ColorSet.surfaceControl,
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(status.caption,
                          style: TextStyles.questDetailBottomDatatyle
                              .copyWith(color: ColorSet.textBody)),
                    )),
              ]))));

  @override
  Widget build(BuildContext context) {
    final status = _status;
    if (status != QuestAvailability.open) return _closed(status);
    final double progress = widget.quest.limit > 0
        ? (widget.quest.applyCount / widget.quest.limit).clamp(0.0, 1.0)
        : 0.0;
    final bool isAlmostFull = progress >= 0.8;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 15),
          SizedBox(
            width: Scaler.width(0.85, context),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 마감까지 섹션
                Expanded(
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/images/clock_icon.svg',
                        width: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '마감까지',
                              style: TextStyles.questDetailBottomMenuStyle,
                            ),
                            Text(
                              getRemainingTime(
                                  DateTime.parse(widget.quest.startDate)),
                              style: TextStyles.questDetailBottomDatatyle,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: ColorSet.lightGrey,
                ),
                // 공유 버튼
                Builder(
                  builder: (context) {
                    return InkWell(
                      onTap: () {
                        final box = context.findRenderObject() as RenderBox?;
                        final String storeUrl = Platform.isIOS
                            ? 'https://apps.apple.com/us/app/%EC%8A%A4%ED%94%84%EB%A6%BF-%EA%BE%B8%EC%A4%80%ED%95%9C-%EB%8F%85%EC%84%9C%EC%8A%B5%EA%B4%80-%EB%A7%8C%EB%93%A4%EA%B8%B0/id6475924225'
                            : 'https://play.google.com/store/apps/details?id=com.ikjunchoi_android.sprit';
                        Share.share(
                          '📚 스프릿 퀘스트에 함께 참여해요!\n\n"${widget.quest.title}"\n\n👉 앱 다운로드\n$storeUrl',
                          subject: '스프릿 퀘스트 공유',
                          sharePositionOrigin:
                              box!.localToGlobal(Offset.zero) & box.size,
                        );
                      },
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorSet.superLightGrey,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.ios_share_rounded,
                          size: 22,
                          color: ColorSet.darkGrey,
                        ),
                      ),
                    ).platformButton(
                        symbol: 'square.and.arrow.up', label: '퀘스트 공유');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 참여 현황 프로그레스 바
          SizedBox(
            width: Scaler.width(0.85, context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/people_icon.svg',
                          width: 18,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '참여 현황',
                          style: TextStyles.questDetailBottomMenuStyle,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          '${widget.quest.applyCount}',
                          style: TextStyles.questDetailBottomDatatyle.copyWith(
                            color: isAlmostFull
                                ? ColorSet.primary
                                : ColorSet.darkGrey,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' / ${widget.quest.limit}명',
                          style: TextStyles.questDetailBottomMenuStyle,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    // 배경 바
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: ColorSet.superLightGrey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    // 진행 바
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      height: 8,
                      width: Scaler.width(0.85, context) * progress,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isAlmostFull
                              ? [ColorSet.primary, const Color(0xFFFF6B6B)]
                              : [ColorSet.primary, ColorSet.primary],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                if (isAlmostFull)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF6B6B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '마감 임박!',
                          style: TextStyles.questDetailBottomMenuStyle.copyWith(
                            color: const Color(0xFFFF6B6B),
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          CustomButton(
            onPressed: _apply,
            width: Scaler.width(0.85, context),
            height: 50,
            child: const Text(
              '참여 신청하기',
              style: TextStyles.loginButtonStyle,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
