/// 반복 규칙(RRULE)을 파싱하여 다음 일정 날짜를 계산하는 헬퍼 클래스
class RecurrenceHelper {
  /// 다음 반복 날짜를 계산합니다.
  /// [currentDate]: 기준이 되는 현재 날짜 (보통 dueDate)
  /// [rrule]: RRULE 문자열 (예: "FREQ=DAILY;INTERVAL=1")
  ///
  /// 지원하는 포맷:
  /// - FREQ=DAILY
  /// - FREQ=WEEKLY
  /// - FREQ=MONTHLY
  /// - FREQ=YEARLY
  /// - INTERVAL 지원 (기본값 1)
  static DateTime? getNextOccurrence(DateTime currentDate, String rrule) {
    // 1. 파싱 (단순화된 파서)
    final parts = rrule.split(';');
    String freq = '';
    int interval = 1;

    for (final part in parts) {
      final keyValue = part.split('=');
      if (keyValue.length != 2) continue;

      final key = keyValue[0].toUpperCase();
      final value = keyValue[1].toUpperCase();

      if (key == 'FREQ') {
        freq = value;
      } else if (key == 'INTERVAL') {
        interval = int.tryParse(value) ?? 1;
      }
    }

    if (freq.isEmpty) return null;

    // 2. 계산
    DateTime nextDate = currentDate;

    switch (freq) {
      case 'DAILY':
        nextDate = nextDate.add(Duration(days: interval));
        break;
      case 'WEEKLY':
        nextDate = nextDate.add(Duration(days: 7 * interval));
        break;
      case 'MONTHLY':
        // 월 단위 계산 (단순히 Month + interval)
        // 말일 처리 로직 필요 (예: 1/31 -> 2/28)
        // Dart의 DateTime 생성자는 월이 넘어가면 자동으로 연도를 넘기고 날짜를 보정함.
        // 하지만 1월 31일 + 1달 = 2월 28일 or 3월 2일?
        // Dart DateTime(2023, 2, 31) -> 2023-03-03이 됨. (Overflow)
        // 기획서상 말일 자동 보정(2/28)을 원한다면 추가 로직 필요.
        // 여기서는 일단 단순 DateTime add logic을 사용하되, Overflow 방지는 추후 고도화.
        // 'Jiffy' 같은 라이브러리 없이 직접 구현은 복잡하므로,
        // 현재는 DateTime의 기본 동작(넘치면 다음달 초)을 따르거나,
        // 간단히 '일'을 유지하되 해당 월의 마지막 날을 넘지 않게 클램핑.

        int newYear = nextDate.year;
        int newMonth = nextDate.month + interval;
        while (newMonth > 12) {
          newYear++;
          newMonth -= 12;
        }

        // 해당 월의 마지막 날짜 구하기
        int lastDayOfMonth = DateTime(newYear, newMonth + 1, 0).day;
        int newDay = nextDate.day;
        if (newDay > lastDayOfMonth) {
          newDay = lastDayOfMonth; // 말일 보정
        }

        nextDate = DateTime(
          newYear,
          newMonth,
          newDay,
          nextDate.hour,
          nextDate.minute,
          nextDate.second,
        );
        break;
      case 'YEARLY':
        nextDate = DateTime(
          nextDate.year + interval,
          nextDate.month,
          nextDate.day,
          nextDate.hour,
          nextDate.minute,
          nextDate.second,
        );
        break;
      default:
        return null;
    }

    return nextDate;
  }
}
