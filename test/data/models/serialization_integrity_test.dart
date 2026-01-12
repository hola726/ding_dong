import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/data/models/todo_hive_model.dart';
import 'package:ding_dong/data/models/subtask_hive_model.dart';
import 'package:ding_dong/data/models/location_trigger_hive_model.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/entities/subtask.dart';
import 'package:ding_dong/domain/entities/location_trigger.dart';

void main() {
  group('Serialization Integrity Roundtrip', () {
    final now = DateTime(2023, 10, 10, 10, 0);

    test('TodoHiveModel serialization roundtrip (fromEntity/toEntity)', () {
      final original = Todo(
        id: '1',
        title: 'Complete Task',
        memo: 'Check all details',
        isCompleted: true,
        dueDate: now.add(const Duration(days: 1)),
        remindAt: now.add(const Duration(hours: 1)),
        subtasks: [Subtask(id: 's1', title: 'Sub 1', isCompleted: false)],
        tagIds: ['tag1', 'tag2'],
        location: const LocationTrigger(
          latitude: 37.5,
          longitude: 127.0,
          radius: 100.0,
          triggersOnEnter: true,
          address: 'Seoul Base',
        ),
        recurrenceRule: 'FREQ=DAILY',
        createdAt: now,
      );

      // 1. Entity -> HiveModel
      final model = TodoHiveModel.fromEntity(original);

      // 2. HiveModel -> Entity
      final roundtripped = model.toEntity();

      // assert
      expect(roundtripped, original);
      expect(roundtripped.location, original.location);
      expect(roundtripped.subtasks, original.subtasks);
    });

    test('LocationTriggerHiveModel serialization roundtrip', () {
      const original = LocationTrigger(
        latitude: 1.23,
        longitude: 4.56,
        radius: 50.0,
        triggersOnEnter: false,
        address: 'Office',
      );

      final model = LocationTriggerHiveModel.fromEntity(original);
      final roundtripped = model.toEntity();

      expect(roundtripped, original);
    });
  });
}
