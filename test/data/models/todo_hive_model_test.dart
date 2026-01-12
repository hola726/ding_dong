import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/data/models/todo_hive_model.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/entities/subtask.dart';

void main() {
  group('TodoHiveModel Conversion Test', () {
    final now = DateTime.now();
    final tTodo = Todo(
      id: '1',
      title: 'Test',
      memo: 'Memo',
      isCompleted: false,
      createdAt: now,
      dueDate: now.add(const Duration(days: 1)),
      subtasks: [Subtask(id: 's1', title: 'Sub 1', isCompleted: true)],
      tagIds: ['tag1'],
    );

    test('should convert Entity to HiveModel and back to Entity correctly', () {
      // Entity -> Model
      final model = TodoHiveModel.fromEntity(tTodo);

      expect(model.id, tTodo.id);
      expect(model.title, tTodo.title);
      expect(model.subtasks.length, 1);
      expect(model.subtasks.first.title, 'Sub 1');
      expect(model.subtasks.first.isCompleted, isTrue);

      // Model -> Entity
      final backToEntity = model.toEntity();

      expect(backToEntity, tTodo); // Equatable should work
      expect(backToEntity.dueDate, tTodo.dueDate);
      expect(backToEntity.subtasks, tTodo.subtasks);
    });

    test('should handle nullable fields during conversion', () {
      final minimalTodo = Todo(
        id: '2',
        title: 'Minimal',
        isCompleted: true,
        createdAt: now,
      );

      final model = TodoHiveModel.fromEntity(minimalTodo);
      final entity = model.toEntity();

      expect(entity.memo, isNull);
      expect(entity.dueDate, isNull);
      expect(entity.location, isNull);
    });
  });
}
