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
    // 1. 파싱
    final parts = rrule.split(';');
    String freq = '';
    int interval = 1;
    String? byDay; // 예: 2TU, -1FR

    for (final part in parts) {
      final keyValue = part.split('=');
      if (keyValue.length != 2) continue;

      final key = keyValue[0].toUpperCase();
      final value = keyValue[1].toUpperCase();

      if (key == 'FREQ') {
        freq = value;
      } else if (key == 'INTERVAL') {
        interval = int.tryParse(value) ?? 1;
      } else if (key == 'BYDAY') {
        byDay = value;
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
        // 월 단위 계산
        int newYear = nextDate.year;
        int newMonth = nextDate.month + interval;
        while (newMonth > 12) {
          newYear++;
          newMonth -= 12;
        }
        while (newMonth < 1) {
          // 혹시 모를 안전장치
          newYear--;
          newMonth += 12;
        }

        if (byDay != null) {
          // 요일 기준 반복 (예: 매월 2번째 화요일)
          final parsed = _parseByDay(byDay);
          if (parsed != null) {
            final nth = parsed.key;
            final weekday = parsed.value;
            nextDate = _getNthWeekdayOfMonth(newYear, newMonth, nth, weekday);
            // 만약 계산된 날짜가 유효하지 않거나 과거라면? (일단 단순 계산)
            // 시간 보존
            nextDate = DateTime(
              nextDate.year,
              nextDate.month,
              nextDate.day,
              currentDate.hour,
              currentDate.minute,
              currentDate.second,
            );
          } else {
            // 파싱 실패 시 기본 월 추가 로직
            nextDate = _addMonths(nextDate, interval);
          }
        } else {
          // 날짜 기준 반복 (예: 매월 15일)
          nextDate = _addMonths(nextDate, interval);
        }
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

  /// 날짜 기준 월 추가 (말일 보정 포함)
  static DateTime _addMonths(DateTime date, int months) {
    int newYear = date.year;
    int newMonth = date.month + months;
    while (newMonth > 12) {
      newYear++;
      newMonth -= 12;
    }

    int lastDay = DateTime(newYear, newMonth + 1, 0).day;
    int newDay = date.day;
    if (newDay > lastDay) {
      newDay = lastDay;
    }

    return DateTime(
      newYear,
      newMonth,
      newDay,
      date.hour,
      date.minute,
      date.second,
    );
  }

  /// BYDAY 파싱: 2TU -> MapEntry(2, DateTime.tuesday)
  static MapEntry<int, int>? _parseByDay(String byDay) {
    // 요일 문자열 추출 (마지막 2글자)
    if (byDay.length < 2) return null;
    final dayStr = byDay.substring(byDay.length - 2);
    final nthStr = byDay.substring(0, byDay.length - 2); // 앞부분

    int? weekday;
    switch (dayStr) {
      case 'MO':
        weekday = DateTime.monday;
        break;
      case 'TU':
        weekday = DateTime.tuesday;
        break;
      case 'WE':
        weekday = DateTime.wednesday;
        break;
      case 'TH':
        weekday = DateTime.thursday;
        break;
      case 'FR':
        weekday = DateTime.friday;
        break;
      case 'SA':
        weekday = DateTime.saturday;
        break;
      case 'SU':
        weekday = DateTime.sunday;
        break;
    }

    if (weekday == null) return null;

    int nth = 1; // 기본값 1
    if (nthStr.isNotEmpty) {
      nth = int.tryParse(nthStr) ?? 1;
    }

    return MapEntry(nth, weekday);
  }

  /// N번째 요일 날짜 계산
  static DateTime _getNthWeekdayOfMonth(
    int year,
    int month,
    int nth,
    int targetWeekday,
  ) {
    if (nth > 0) {
      // 앞에서부터 N번째
      DateTime firstDay = DateTime(year, month, 1);
      int firstWeekday = firstDay.weekday;

      // 첫 해당 요일과의 차이 계산
      int diff = targetWeekday - firstWeekday;
      if (diff < 0) diff += 7;

      // 첫 번째 해당 요일
      int day = 1 + diff;

      // N-1주 추가
      day += (nth - 1) * 7;

      // 해당 월을 넘어가면? (예: 5번째 금요일이 없는 경우)
      // 표준대로라면 생략되거나 하는데, 여기서는 해당 월의 마지막 날 등으로 clamp하거나
      // 다음달로 넘어가지 않도록 처리.
      // 일단 유효한 날짜가 아니면 말일로 처리하는게 안전.
      int lastDayOfMonth = DateTime(year, month + 1, 0).day;
      if (day > lastDayOfMonth) {
        // 해당 월에 존재하지 않음. 로직상 그냥 마지막 날 줌? 아니면 해당 월 스킵?
        // 일단 말일 리턴 (또는 예외 처리)
        return DateTime(year, month, lastDayOfMonth);
      }
      return DateTime(year, month, day);
    } else {
      // 뒤에서부터 N번째 (예: -1은 마지막)
      DateTime lastDay = DateTime(year, month + 1, 0); // 말일
      int lastWeekday = lastDay.weekday; // 말일의 요일

      int diff = lastWeekday - targetWeekday;
      if (diff < 0) diff += 7;

      // 마지막에서 diff만큼 뺀 날짜가 마지막 targetWeekday
      int day = lastDay.day - diff;

      // (|nth| - 1)주 빼기
      day -= (nth.abs() - 1) * 7;

      if (day < 1) return DateTime(year, month, 1); // 1일 미만이면 1일 (Fallback)

      return DateTime(year, month, day);
    }
  }
}
