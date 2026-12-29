import 'dart:async';

import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/quest.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/widgets/scalable_inkwell.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/screens/quest/quest_availability.dart';

class ActiveQuestsWidget extends StatefulWidget {
  const ActiveQuestsWidget({
    super.key,
    required this.activeQuests,
    required this.isLoading,
  });

  final List<QuestInfo> activeQuests;
  final bool isLoading;

  @override
  State<ActiveQuestsWidget> createState() => _ActiveQuestsWidgetState();
}

class _ActiveQuestsWidgetState extends State<ActiveQuestsWidget> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(ActiveQuestsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final now = DateTime.now();
    Duration? wait;
    for (final quest in widget.activeQuests) {
      final next = quest.nextUpdate(now);
      if (next != null && (wait == null || next < wait)) wait = next;
    }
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

  @override
  Widget build(BuildContext context) {
    final imageHeight = Scaler.width(.15, context);
    final contentHeight = usesUIKit && imageHeight < 64 ? 64.0 : imageHeight;
    return widget.activeQuests.isEmpty
        ? Column(
            children: [
              const SizedBox(
                height: 11,
              ),
              Container(
                width: Scaler.width(0.85, context),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 0),
                      ),
                    ]),
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 18,
                ),
                child: Center(
                  child: Text(
                    '새로운 퀘스트 준비 중 🔥',
                    style: TextStyles.questButtonStyle,
                  ),
                ),
              ),
              const SizedBox(
                height: 11,
              ),
            ],
          )
        : Container(
            height: contentHeight + 40,
            alignment: Alignment.center,
            width: Scaler.width(1, context),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.activeQuests.length,
              padding: EdgeInsets.symmetric(
                  horizontal: Scaler.width(0.075, context)),
              itemBuilder: (context, index) {
                final quest = widget.activeQuests[index];
                final status = quest.availabilityAt(DateTime.now());
                final open = status == QuestAvailability.open;
                return Row(
                  children: [
                    ScalableInkWell(
                      onTap: () {
                        AmplitudeService().logEvent(
                          AmplitudeEvent.questDetailClick,
                          properties: {
                            'userUuid':
                                context.read<UserInfoState>().userInfo.userUuid,
                            'questUuid': widget.activeQuests[index].questUuid,
                          },
                        );
                        Navigator.pushNamed(
                          context,
                          RouteName.questDetail,
                          arguments: widget.activeQuests[index].questUuid,
                        );
                      },
                      child: Container(
                        width: Scaler.width(
                            usesUIKit && widget.activeQuests.length == 1
                                ? 0.85
                                : 0.7,
                            context),
                        height: contentHeight + 20,
                        padding: const EdgeInsets.all(10),
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: ColorSet.primary.withValues(alpha: 0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 0),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(10),
                              ),
                              child: Image.network(
                                open ? quest.thumbnailUrl : quest.iconUrl,
                                width: Scaler.width(0.3, context),
                                height: imageHeight,
                                fit: open ? BoxFit.cover : BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: Scaler.width(0.3, context),
                                    height: imageHeight,
                                    color: ColorSet.lightGrey,
                                    child: const Center(
                                      child: Text(
                                        '이미지를 불러올 수 없습니다.',
                                        style: TextStyles
                                            .questWidgetDescriptionStyle,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (usesUIKit || !open)
                                    Flexible(
                                        child: Text(quest.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyles
                                                .questWidgetTitleStyle))
                                  else
                                    Column(
                                      children: [
                                        widget.activeQuests[index].title
                                                    .length >
                                                12
                                            ? SizedBox(
                                                width:
                                                    Scaler.width(0.4, context),
                                                height: 20,
                                                child: Marquee(
                                                  text: widget
                                                      .activeQuests[index]
                                                      .title,
                                                  style: TextStyles
                                                      .questWidgetTitleStyle,
                                                  velocity: 30.0,
                                                  blankSpace: 120,
                                                  pauseAfterRound:
                                                      const Duration(
                                                    seconds: 10,
                                                  ),
                                                  showFadingOnlyWhenScrolling:
                                                      true,
                                                  fadingEdgeStartFraction: 0.1,
                                                  fadingEdgeEndFraction: 0.1,
                                                  accelerationDuration:
                                                      const Duration(
                                                          seconds: 1),
                                                  accelerationCurve:
                                                      Curves.linear,
                                                  decelerationDuration:
                                                      const Duration(
                                                          milliseconds: 500),
                                                  decelerationCurve:
                                                      Curves.easeOut,
                                                ),
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    widget.activeQuests[index]
                                                        .title,
                                                    style: TextStyles
                                                        .questWidgetTitleStyle,
                                                  ),
                                                ],
                                              ),
                                      ],
                                    ),
                                  const SizedBox(
                                    height: 3,
                                  ),
                                  if (!open)
                                    Text(
                                        status == QuestAvailability.ended
                                            ? '종료 · 참여 ${quest.applyCount}명'
                                            : status ==
                                                    QuestAvailability.running
                                                ? '진행 중 · 모집 마감'
                                                : status.caption,
                                        style: TextStyles
                                            .questWidgetDescriptionStyle
                                            .copyWith(
                                                color: ColorSet.textSecondary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis)
                                  else
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '신청 마감까지',
                                          style: TextStyles
                                              .questWidgetDescriptionStyle
                                              .copyWith(
                                            color: ColorSet.secondary(
                                                ColorSet.semiDarkGrey),
                                          ),
                                        ),
                                        Text(
                                          getRemainingTime(DateTime.parse(widget
                                              .activeQuests[index].startDate)),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyles
                                              .questWidgetDescriptionStyle,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (index != widget.activeQuests.length - 1)
                      const SizedBox(width: 11),
                  ],
                );
              },
            ),
          );
  }
}
