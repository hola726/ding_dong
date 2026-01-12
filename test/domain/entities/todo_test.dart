import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('Todo Entity Test', () {
    final id = const Uuid().v4();
    final now = DateTime.now();

    test('copyWith should return a new object with updated values', () {
      final todo = Todo(
        id: id,
        title: 'Original Title',
        isCompleted: false,
        createdAt: now,
      );

      final updatedTodo = todo.copyWith(
        title: 'Updated Title',
        isCompleted: true,
      );

      expect(updatedTodo.id, id);
      expect(updatedTodo.title, 'Updated Title');
      expect(updatedTodo.isCompleted, true);
      expect(updatedTodo.createdAt, now);
    });

    test('equality should work based on props (Equatable)', () {
      final todo1 = Todo(
        id: id,
        title: 'Same Title',
        isCompleted: false,
        createdAt: now,
      );

      final todo2 = Todo(
        id: id,
        title: 'Same Title',
        isCompleted: false,
        createdAt: now,
      );

      expect(todo1, todo2);
    });
  });
}
