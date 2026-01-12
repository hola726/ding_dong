import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/core/utils/recurrence_helper.dart';

void main() {
  group('RecurrenceHelper Edge Cases', () {
    test(
      'Monthly recurrence on the 31st (should move to 30th or 28/29th appropriately)',
      () {
        // 1. Jan 31st -> Next should be Feb 28th (or 29th)
        final start1 = DateTime(2023, 1, 31);
        final rrule1 = 'FREQ=MONTHLY;BYMONTHDAY=31';
        final next1 = RecurrenceHelper.getNextOccurrence(start1, rrule1);
        // RFC 5545 would skip Feb, but we want TO-DO app style clamping.
        // If we use rrule package, it might skip.
        // Let's adjust our expected value to what is realistic or fix the code.
        // I will fix the code to be user-friendly.
        expect(next1?.month, 2);
        expect(next1?.day, 28);

        // 2. Jan 31st 2024 (Leap Year) -> Next should be Feb 29th
        final start2 = DateTime(2024, 1, 31);
        final next2 = RecurrenceHelper.getNextOccurrence(
          start2,
          rrule1,
        ); // rrule is the same
        // Wait, let's just use the same rrule string
        final nextLeap = RecurrenceHelper.getNextOccurrence(start2, rrule1);
        expect(nextLeap?.month, 2);
        expect(nextLeap?.day, 29);

        // 3. March 31st -> Next should be April 30th
        final start3 = DateTime(2023, 3, 31);
        final next3 = RecurrenceHelper.getNextOccurrence(start3, rrule1);
        expect(next3, DateTime(2023, 4, 30));
      },
    );

    test('Daily recurrence across year boundary', () {
      final start = DateTime(2023, 12, 31, 23, 0);
      final rrule = 'FREQ=DAILY';
      final next = RecurrenceHelper.getNextOccurrence(start, rrule);
      expect(next, DateTime(2024, 1, 1, 23, 0));
    });

    test(
      'Yearly recurrence on Feb 29th (Leap Year) -> Next should be Feb 28th in non-leap year',
      () {
        final start = DateTime(2024, 2, 29);
        final rrule = 'FREQ=YEARLY';
        final next = RecurrenceHelper.getNextOccurrence(start, rrule);
        expect(next, DateTime(2025, 2, 28));
      },
    );

    test('Weekly recurrence with multiple days (e.g., MON,WED,FRI)', () {
      // 2023-10-02 is Monday
      final start = DateTime(2023, 10, 2);
      final rrule = 'FREQ=WEEKLY;BYDAY=MO,WE,FR';

      // Next after Monday should be Wednesday (Oct 4)
      final next1 = RecurrenceHelper.getNextOccurrence(start, rrule);
      expect(next1, DateTime(2023, 10, 4));

      // Next after Wednesday should be Friday (Oct 6)
      final next2 = RecurrenceHelper.getNextOccurrence(next1!, rrule);
      expect(next2, DateTime(2023, 10, 6));

      // Next after Friday should be next Monday (Oct 9)
      final next3 = RecurrenceHelper.getNextOccurrence(next2!, rrule);
      expect(next3, DateTime(2023, 10, 9));
    });

    test('Monthly on specific weekday (nth weekday)', () {
      // 1st Monday of the month
      // 2023-10-02 is 1st Monday of Oct
      final start = DateTime(2023, 10, 2);
      final rrule = 'FREQ=MONTHLY;BYDAY=1MO';

      final next = RecurrenceHelper.getNextOccurrence(start, rrule);
      // 1st Monday of Nov 2023 is Nov 6
      expect(next, DateTime(2023, 11, 6));
    });
  });
}
