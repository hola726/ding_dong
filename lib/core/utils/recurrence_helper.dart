import 'package:rrule/rrule.dart';

/// 반복 규칙(RRULE)을 파싱하여 다음 일정 날짜를 계산하는 헬퍼 클래스
class RecurrenceHelper {
  /// 다음 반복 날짜를 계산합니다.
  static DateTime? getNextOccurrence(DateTime currentDate, String rruleString) {
    try {
      String formattedRrule = rruleString.toUpperCase();
      if (!formattedRrule.startsWith('RRULE:')) {
        formattedRrule = 'RRULE:$formattedRrule';
      }

      final rrule = RecurrenceRule.fromString(formattedRrule);

      final naiveStart = DateTime.utc(
        currentDate.year,
        currentDate.month,
        currentDate.day,
        currentDate.hour,
        currentDate.minute,
        currentDate.second,
      );

      final instances = rrule.getInstances(start: naiveStart);

      for (final instance in instances) {
        if (instance.isAfter(naiveStart)) {
          final resultFinal = currentDate.isUtc
              ? DateTime.utc(
                  instance.year,
                  instance.month,
                  instance.day,
                  currentDate.hour,
                  currentDate.minute,
                  currentDate.second,
                )
              : DateTime(
                  instance.year,
                  instance.month,
                  instance.day,
                  currentDate.hour,
                  currentDate.minute,
                  currentDate.second,
                );

          // 1. MONTHLY 보정 (1/31 -> 2/28)
          if (rrule.frequency == Frequency.monthly &&
              (rrule.interval ?? 1) == 1 &&
              !formattedRrule.contains('BYDAY=')) {
            final expectedMonthCount =
                (currentDate.year * 12 + currentDate.month) + 1;
            final actualMonthCount =
                (resultFinal.year * 12 + resultFinal.month);

            if (actualMonthCount > expectedMonthCount) {
              final targetMonth = (currentDate.month % 12) + 1;
              final targetYear = (currentDate.month == 12)
                  ? currentDate.year + 1
                  : currentDate.year;
              final lastDayOfTargetMonth = DateTime(
                targetYear,
                targetMonth + 1,
                0,
                currentDate.hour,
                currentDate.minute,
                currentDate.second,
              );
              return currentDate.isUtc
                  ? lastDayOfTargetMonth.toUtc()
                  : lastDayOfTargetMonth;
            }
          }

          // 2. YEARLY 보정 (윤년 2/29 -> 평년 2/28)
          if (rrule.frequency == Frequency.yearly &&
              (rrule.interval ?? 1) == 1 &&
              currentDate.month == 2 &&
              currentDate.day == 29) {
            final expectedYear = currentDate.year + 1;
            if (resultFinal.year > expectedYear) {
              // 윤년 때문에 다음 해를 건너뛴 경우 -> 다음 해 2월 28일로 보정
              final feb28NextYear = DateTime(
                expectedYear,
                2,
                28,
                currentDate.hour,
                currentDate.minute,
                currentDate.second,
              );
              return currentDate.isUtc ? feb28NextYear.toUtc() : feb28NextYear;
            }
          }

          return resultFinal;
        }
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}
