import 'dart:math';

import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';

Future<List<int>> getRecordCount(int count) async {
  try {
    return await RecordService.getRecordCount(count);
  } catch (e) {
    return [];
  }
}

Future<int> getDailyTotalTime(int backDate) async {
  try {
    return await RecordService.getDailyTotalTime(backDate);
  } catch (e) {
    return 0;
  }
}

class GrassWidget extends StatefulWidget {
  const GrassWidget({super.key});

  @override
  State<GrassWidget> createState() => _GrassWidgetState();
}

class _GrassWidgetState extends State<GrassWidget> {
  int _recordDays = 63;

  _addValueBasedOnDayOfWeek() {
    DateTime now = DateTime.now();
    int dayOfWeek = now.weekday;
    int valueToAdd = dayOfWeek % 7 + 1;
    setState(() {
      _recordDays += valueToAdd;
    });
  }

  final List<int> _recordCount = [];
  final List<int> _maxAndMin = [0, 0];
  final List<int> _dailyTotalTime = [0, 0];

  Future<void> _getData() async {
    final results = await Future.wait([
      getRecordCount(_recordDays),
    ]);
    if (!mounted || results[0].isEmpty) return;
    setState(() {
      _recordCount.addAll(results[0]);
      var nonZero = _recordCount.where((element) => element != 0);
      if (nonZero.isEmpty) return;
      _maxAndMin[0] = nonZero.reduce(max);
      _maxAndMin[1] = nonZero.reduce(min);
    });
  }

  @override
  void initState() {
    super.initState();
    _addValueBasedOnDayOfWeek();
    _getData().then((value) async {
      if (!mounted || _maxAndMin[0] == 0) return;
      int maxBackDate = _recordDays -
          1 -
          _recordCount.indexWhere((element) => element == _maxAndMin[0]);
      int minBackDate = _recordDays -
          1 -
          _recordCount.indexWhere((element) => element == _maxAndMin[1]);
      int maxTotalTime = await getDailyTotalTime(maxBackDate);
      int minTotalTime = await getDailyTotalTime(minBackDate);
      if (!mounted) return;
      setState(() {
        _dailyTotalTime[0] = maxTotalTime;
        _dailyTotalTime[1] = minTotalTime;
      });
    });
  }

  Widget _rank(int index) {
    final count = _maxAndMin[index];
    final offset = _recordCount.length - 1 - _recordCount.indexOf(count);
    final date = DateTime.now().subtract(Duration(days: offset));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(index == 0 ? '가장 많이 읽은 날' : '가장 적게 읽은 날',
          style: TextStyles.analyticsGrassTextStyle),
      const SizedBox(height: 2),
      Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                      color: index == 0
                          ? GrassColor.grass5th
                          : GrassColor.grass1st,
                      shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text('$count번${getFormattedTime(_dailyTotalTime[index])}',
                  style: TextStyles.analyticsGrassRankStyle),
            ]),
            if (count > 0)
              Text('${date.month}월 ${date.day}일',
                  style: TextStyles.analyticsGrassRankDateStyle),
          ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return _recordCount.isEmpty
        ? Container()
        : Container(
            width: Scaler.width(0.85, context),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  spreadRadius: 0,
                  blurRadius: 4,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: (Scaler.width(0.85, context) - 24) * 0.5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate((_recordCount.length / 7).ceil(),
                        (indexRow) {
                      return Column(
                        children: List.generate(
                            indexRow == _recordCount.length ~/ 7
                                ? _recordCount.length % 7
                                : 7, (indexColumn) {
                          int readingAmount =
                              _recordCount[indexRow * 7 + indexColumn];
                          return Column(
                            children: [
                              Container(
                                width: Scaler.width(0.03308, context),
                                height: Scaler.width(0.03308, context),
                                decoration: BoxDecoration(
                                  color: getColorForValue(
                                      readingAmount, _maxAndMin[0]),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              indexColumn != 6
                                  ? SizedBox(
                                      height:
                                          Scaler.width(0.007633587786, context),
                                    )
                                  : Container(),
                            ],
                          );
                        }),
                      );
                    }),
                  ),
                ),
                SizedBox(
                    width: MediaQuery.sizeOf(context).width < 360 ? 10 : 16),
                Expanded(
                    child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minHeight: Scaler.width(0.007633587786, context) * 6 +
                          Scaler.width(0.03308, context) * 7),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                                '독서기록 ${_recordCount.reduce((value, element) => value + element)}개',
                                style: TextStyles.analyticsGrassTitleStyle),
                            Text(' / $_recordDays일',
                                style:
                                    TextStyles.analyticsGrassDescriptionStyle),
                          ]),
                      _rank(0),
                      _rank(1),
                    ],
                  ),
                )),
              ],
            ),
          );
  }
}
