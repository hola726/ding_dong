import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/data/models/todo_hive_model.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/entities/subtask.dart';

void main() {
  group('Subtask Stress Test', () {
    test('should handle 100 subtasks during serialization roundtrip', () {
      final now = DateTime.now();
      final subtasks = List.generate(
        100,
        (i) => Subtask(id: 's$i', title: 'Subtask $i', isCompleted: i % 2 == 0),
      );

      final original = Todo(
        id: 'stress-1',
        title: 'Massive Checklist',
        createdAt: now,
        subtasks: subtasks,
      );

      // 1. Convert to Hive model
      final model = TodoHiveModel.fromEntity(original);

      // 2. Convert back to Entity
      final roundtripped = model.toEntity();

      // assert
      expect(roundtripped.subtasks.length, 100);
      expect(roundtripped.subtasks[0].title, 'Subtask 0');
      expect(roundtripped.subtasks[99].title, 'Subtask 99');
      expect(roundtripped.subtasks[50].isCompleted, true);
    });
  });
}
