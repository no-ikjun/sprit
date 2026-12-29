import 'package:flutter/material.dart';
import 'package:sprit/apis/services/quest.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/widgets/confirmation_dialog.dart';
import 'package:sprit/widgets/ios/native_alert.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/modal.dart';

Future<T?> showModal<T>(
    BuildContext context, Widget content, bool closeButton) {
  final modal = Modal(content: content, closeButton: closeButton);
  if (usesUIKit && content is SystemAlert && !closeButton) {
    return showDialog<T>(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (_) => NativeAlert(alert: content, fallback: modal),
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: !usesUIKit || content is! ConfirmationPrompt,
    builder: (_) => modal,
  );
}

getColorForValue(int value, int maxValue) {
  double step = (maxValue > 0 ? maxValue : 1) / 5;
  if (value == 0) return GrassColor.grassDefault;
  if (value <= step) return GrassColor.grass1st;
  if (value <= step * 2) return GrassColor.grass2nd;
  if (value <= step * 3) return GrassColor.grass3rd;
  if (value <= step * 4) return GrassColor.grass4th;
  return GrassColor.grass5th;
}

String getFormattedTime(int time) {
  if (time == 0) return '';
  if (time < 60) return '($time초)';
  if (time < 3600) return '(${time ~/ 60}분)';
  return '(${(time / 3600).toStringAsFixed(1)}시간)';
}

String formatReadingDuration(int seconds) {
  if (seconds < 60) return '$seconds초';
  if (seconds < 3600) return '${seconds ~/ 60}분 ${seconds % 60}초';
  return '${seconds ~/ 3600}시간 ${seconds ~/ 60 % 60}분';
}

String getFormattedTimeWithUnit(int time) {
  final hours = time ~/ 3600;
  final minutes = time ~/ 60 % 60;
  final seconds = time % 60;
  if (hours > 0) return minutes == 0 ? '$hours시간' : '$hours시간 $minutes분';
  if (minutes > 0) return seconds == 0 ? '$minutes분' : '$minutes분 $seconds초';
  return '$seconds초';
}

getRemainingTime(DateTime startDate) {
  final now = DateTime.now();
  final difference = startDate.difference(now);
  if (difference.isNegative) {
    return '0시간 0분 0초';
  }
  final days = difference.inDays;
  final hours = difference.inHours % 24;
  final minutes = difference.inMinutes % 60;
  final seconds = difference.inSeconds % 60;
  if (days > 0) {
    return '$days일 $hours시간 $minutes분';
  } else {
    return '$hours시간 $minutes분 $seconds초';
  }
}

getPastTime(String timeData) {
  final now = DateTime.now();
  final time = DateTime.parse(timeData);
  final difference = now.difference(time);
  if (difference.inDays > 30) {
    return '${difference.inDays ~/ 30}개월 전';
  } else if (difference.inDays > 0) {
    return '${difference.inDays}일 전';
  } else if (difference.inHours > 0) {
    return '${difference.inHours}시간 전';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes}분 전';
  } else {
    return '방금 전';
  }
}

getGoingtime(String timeData) {
  final now = DateTime.now();
  final time = DateTime.parse(timeData);
  final difference = now.difference(time);
  if (difference.inDays > 0) {
    return '${difference.inDays}일째';
  } else if (difference.inHours > 0) {
    return '${difference.inHours}시간째';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes}분째';
  } else {
    return '방금 시작';
  }
}

getFormattedDateTime(String timeData) {
  final time = DateTime.parse(timeData);
  final year = time.year;
  final month = time.month;
  final day = time.day;
  return '$year년 $month월 $day일';
}

getWeekFormat(int backWeek) {
  final now = DateTime.now();
  int adjustForSundayStart = now.weekday % 7;
  final startOfWeek =
      now.subtract(Duration(days: adjustForSundayStart + 7 * backWeek));
  final endOfWeek = startOfWeek.add(const Duration(days: 6));
  if (backWeek == 0) {
    return '이번주';
  } else if (backWeek == 1) {
    return '저번주';
  } else {
    String formattedStart = "${startOfWeek.month}월 ${startOfWeek.day}일";
    String formattedEnd = "${endOfWeek.month}월 ${endOfWeek.day}일";
    return "$formattedStart ~ $formattedEnd";
  }
}

getSelectedDayFormat(int backWeek, int selectedIndex) {
  final now = DateTime.now();
  int adjustForSundayStart = now.weekday % 7;
  final startOfWeek =
      now.subtract(Duration(days: adjustForSundayStart + 7 * backWeek));
  final selectedDay = startOfWeek.add(Duration(days: selectedIndex));
  final year = selectedDay.year;
  final month = selectedDay.month;
  final day = selectedDay.day;
  return '$year년 $month월 $day일';
}

getQuestStatusMent(QuestApplyInfo questApplyInfo) {
  if (questApplyInfo.state == 'APPLY') {
    return '시작일';
  } else if (questApplyInfo.state == 'SUCCESS' ||
      questApplyInfo.state == 'FAIL' ||
      questApplyInfo.state == 'CHECKING') {
    return '종료일';
  } else {
    return '시작한지';
  }
}

getQuestStatusData(QuestInfo questInfo, QuestApplyInfo questApplyInfo) {
  if (questApplyInfo.state == 'APPLY') {
    return questInfo.startDate.substring(0, 10);
  } else if (questApplyInfo.state == 'SUCCESS' ||
      questApplyInfo.state == 'FAIL' ||
      questApplyInfo.state == 'CHECKING') {
    return getPastTime(questInfo.endDate);
  } else {
    return getGoingtime(questInfo.startDate);
  }
}

getGoalString(String type, int goalSale) {
  if (type == 'PAGE') {
    return '$goalSale페이지';
  } else if (type == 'TIME') {
    if (goalSale < 60) {
      return '$goalSale분';
    } else {
      if (goalSale % 60 == 0) {
        return '${goalSale ~/ 60}시간';
      } else {
        return '${goalSale ~/ 60}시간 ${goalSale % 60}분';
      }
    }
  } else {
    return '';
  }
}
