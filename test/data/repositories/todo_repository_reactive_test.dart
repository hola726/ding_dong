import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/data/repositories/todo_repository_impl.dart';
import 'package:ding_dong/data/datasources/todo_local_data_source.dart';
import 'package:ding_dong/data/models/todo_hive_model.dart';
import 'package:ding_dong/domain/entities/todo.dart';

class MockTodoLocalDataSource extends Mock implements TodoLocalDataSource {}

void main() {
  late TodoRepositoryImpl repository;
  late MockTodoLocalDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockTodoLocalDataSource();
    repository = TodoRepositoryImpl(mockDataSource);
  });

  group('TodoRepository Reactive Stream', () {
    final tTodoModel = TodoHiveModel(
      id: '1',
      title: 'Initial',
      isCompleted: false,
      subtasks: [],
      tagIds: [],
      createdAt: DateTime.now(),
    );

    test('getTodos() should emit initial data and then watch updates', () async {
      // 1. Setup initial and stream
      when(
        () => mockDataSource.getTodos(),
      ).thenAnswer((_) async => [tTodoModel]);

      final changeController = StreamController<List<TodoHiveModel>>();
      when(
        () => mockDataSource.watchTodos(),
      ).thenAnswer((_) => changeController.stream);

      // 2. Start listening
      final stream = repository.getTodos();

      // 3. Setup expectation for BOTH initial and updated data
      final expectFuture = expectLater(
        stream,
        emitsInOrder([
          [isA<Todo>().having((t) => t.title, 'title', 'Initial')],
          [isA<Todo>().having((t) => t.title, 'title', 'Updated')],
        ]),
      );

      // 4. Trigger update in datasource (wait a bit to ensure subscription is active)
      await Future.delayed(const Duration(milliseconds: 10));
      final updatedModel = TodoHiveModel(
        id: '1',
        title: 'Updated',
        isCompleted: false,
        subtasks: [],
        tagIds: [],
        createdAt: tTodoModel.createdAt,
      );
      changeController.add([updatedModel]);

      // 5. Assert
      await expectFuture;
      changeController.close();
    });
  });
}
