import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/core/utils/recurrence_helper.dart';

void main() {
  group('RecurrenceHelper Test', () {
    final baseDate = DateTime(2024, 1, 1, 10, 0); // 2024년 1월 1일 (월요일) 10:00

    test('DAILY recurrence calculates correctly', () {
      const rrule = 'FREQ=DAILY;INTERVAL=2';
      final next = RecurrenceHelper.getNextOccurrence(baseDate, rrule);

      expect(next, DateTime(2024, 1, 3, 10, 0));
    });

    test('WEEKLY recurrence calculates correctly', () {
      const rrule = 'FREQ=WEEKLY;INTERVAL=1';
      final next = RecurrenceHelper.getNextOccurrence(baseDate, rrule);

      expect(next, DateTime(2024, 1, 8, 10, 0));
    });

    test('MONTHLY date-based recurrence handles month end correctly', () {
      final jan31 = DateTime(2024, 1, 31, 10, 0);
      const rrule = 'FREQ=MONTHLY;INTERVAL=1';
      final next = RecurrenceHelper.getNextOccurrence(jan31, rrule);

      // 2월은 31일이 없으므로 29일(윤년)로 보정되어야 함
      expect(next, DateTime(2024, 2, 29, 10, 0));
    });

    test('MONTHLY nth weekday recurrence (2nd Tuesday)', () {
      // 2024년 1월 1일은 월요일. 첫 화요일은 1/2. 두번째 화요일은 1/9.
      // 2월달의 두번째 화요일은? 2/1(목), 첫 화요일 2/6, 두번째 화요일 2/13.
      final current = DateTime(2024, 1, 9, 10, 0);
      const rrule = 'FREQ=MONTHLY;BYDAY=2TU';
      final next = RecurrenceHelper.getNextOccurrence(current, rrule);

      expect(next, DateTime(2024, 2, 13, 10, 0));
    });

    test('MONTHLY last weekday recurrence (-1nd Monday)', () {
      // 2024년 1월의 마지막 월요일은 1/29.
      // 2024년 2월의 마지막 월요일은? 2/29(목)이므로 2/26.
      final current = DateTime(2024, 1, 29, 10, 0);
      const rrule = 'FREQ=MONTHLY;BYDAY=-1MO';
      final next = RecurrenceHelper.getNextOccurrence(current, rrule);

      expect(next, DateTime(2024, 2, 26, 10, 0));
    });

    test('YEARLY recurrence calculates correctly', () {
      const rrule = 'FREQ=YEARLY;INTERVAL=1';
      final next = RecurrenceHelper.getNextOccurrence(baseDate, rrule);

      expect(next, DateTime(2025, 1, 1, 10, 0));
    });
  });
}
