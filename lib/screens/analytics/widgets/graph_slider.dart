import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/providers/analytics_index.dart';

class GraphSliderWidget extends StatelessWidget {
  const GraphSliderWidget({
    super.key,
    required this.dailyTotalTimes,
    required this.bookRecordHistory,
    required this.toggleValue,
  });
  final List<List<BookRecordHistory>> bookRecordHistory;
  final List<int> dailyTotalTimes;
  final String toggleValue;

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<AnalyticsIndex>().index;
    final peak = dailyTotalTimes.fold<int>(1, max);
    final week = toggleValue == 'week';
    const days = ['일', '월', '화', '수', '목', '금', '토'];
    final width = MediaQuery.sizeOf(context).width * .05598;

    Widget day(int index) {
      final available = index < dailyTotalTimes.length;
      final total = available ? dailyTotalTimes[index] : 0;
      final achieved = index < bookRecordHistory.length
          ? bookRecordHistory[index]
              .where((r) => r.goalAchieved)
              .fold<int>(0, (sum, r) => sum + r.totalTime)
          : 0;
      final active = selected == index && !week && available;
      final interactive = available && (!week || !usesUIKit);
      final label = days[index];
      Widget bar(int seconds, Color color) => Container(
            width: width,
            height: 90 * seconds / peak,
            color: week || active
                ? color
                : (usesUIKit
                    ? ColorSet.chartInactive
                    : ColorSet.superLightGrey),
          );
      return Semantics(
        label: '$label요일',
        value: available ? getFormattedTimeWithUnit(total) : null,
        button: interactive,
        selected: active,
        child: InkWell(
          onTap: interactive
              ? () => context.read<AnalyticsIndex>().updateIndex(index)
              : null,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: ExcludeSemantics(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
                height: 90,
                child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        bar(total - achieved,
                            usesUIKit ? ColorSet.chartMissed : ColorSet.red),
                        bar(
                            achieved,
                            usesUIKit
                                ? ColorSet.chartAchieved
                                : ColorSet.green),
                      ]),
                    ))),
            SizedBox(height: usesUIKit ? 5 : 7),
            Container(
              width: usesUIKit ? 28 : width,
              height: usesUIKit ? 24 : null,
              alignment: Alignment.center,
              decoration: usesUIKit && active
                  ? BoxDecoration(
                      color: ColorSet.surfaceSelected,
                      borderRadius: BorderRadius.circular(12))
                  : null,
              child: Text(label,
                  style: TextStyles.analyticsGraphDateIndicatorStyle.copyWith(
                    fontSize: usesUIKit ? 13 : null,
                    color: usesUIKit && active ? ColorSet.textAction : null,
                  )),
            ),
          ])),
        ),
      );
    }

    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      for (int i = 0; i < 7; i++)
        if (usesUIKit)
          Expanded(child: day(i))
        else
          SizedBox(width: width, child: day(i)),
    ]);
  }
}
