import 'package:sprit/apis/services/quest.dart';

enum QuestAvailability {
  open('모집 중', '참여 신청하기'),
  full('모집 인원이 다 찼어요', '정원 마감'),
  running('진행 중인 퀘스트예요', '모집 마감'),
  ended('종료된 퀘스트예요', '모집 마감'),
  unknown('일정을 확인할 수 없어요', '신청 불가');

  const QuestAvailability(this.description, this.caption);
  final String description;
  final String caption;
}

extension QuestRegistration on QuestInfo {
  DateTime? get missionEnd {
    final date = DateTime.tryParse(endDate);
    if (date == null || endDate.length != 10) return date;
    // A calendar-only end date includes the final day of the mission.
    return DateTime(date.year, date.month, date.day + 1);
  }

  bool get hasValidSchedule {
    final start = DateTime.tryParse(startDate);
    final end = missionEnd;
    return start != null && end != null && end.isAfter(start);
  }

  QuestAvailability availabilityAt(DateTime now) {
    if (isEnded) return QuestAvailability.ended;
    if (!hasValidSchedule) return QuestAvailability.unknown;
    if (!now.isBefore(missionEnd!)) return QuestAvailability.ended;
    if (!now.isBefore(DateTime.parse(startDate))) {
      return QuestAvailability.running;
    }
    if (limit > 0 && applyCount >= limit) return QuestAvailability.full;
    return QuestAvailability.open;
  }

  // Only open cards show a countdown. Otherwise wake at the next status change.
  Duration? nextUpdate(DateTime now) {
    switch (availabilityAt(now)) {
      case QuestAvailability.open:
        final left = DateTime.parse(startDate).difference(now);
        return left > const Duration(seconds: 1)
            ? const Duration(seconds: 1)
            : left;
      case QuestAvailability.full:
        return DateTime.parse(startDate).difference(now);
      case QuestAvailability.running:
        return missionEnd!.difference(now);
      case QuestAvailability.ended:
      case QuestAvailability.unknown:
        return null;
    }
  }
}
