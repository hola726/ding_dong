import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/usecases/tag_usecases.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/repositories/tag_repository.dart';
import 'package:ding_dong/domain/repositories/todo_repository.dart';

class MockTagRepository extends Mock implements TagRepository {}

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  late DeleteTagUseCase deleteTagUseCase;
  late MockTagRepository mockTagRepository;
  late MockTodoRepository mockTodoRepository;

  setUpAll(() {
    registerFallbackValue(
      Todo(id: 'fake', title: 'fake', createdAt: DateTime.now()),
    );
  });

  setUp(() {
    mockTagRepository = MockTagRepository();
    mockTodoRepository = MockTodoRepository();
    deleteTagUseCase = DeleteTagUseCase(mockTagRepository, mockTodoRepository);
  });

  group('Tag Deletion Performance/Correctness Test', () {
    test(
      'should handle thousands of todos and update only relevant ones',
      () async {
        final tagIdToDelete = 'target-tag';

        // Create 1000 todos, only 50 have the tag
        final todos = List.generate(1000, (i) {
          return Todo(
            id: 'todo-$i',
            title: 'Task $i',
            createdAt: DateTime.now(),
            tagIds: i < 50 ? [tagIdToDelete] : [],
          );
        });

        when(
          () => mockTagRepository.deleteTag(any()),
        ).thenAnswer((_) async => {});
        when(
          () => mockTodoRepository.getTodos(),
        ).thenAnswer((_) => Stream.value(todos));
        when(
          () => mockTodoRepository.saveTodo(any()),
        ).thenAnswer((_) async => {});

        final stopwatch = Stopwatch()..start();
        await deleteTagUseCase(tagIdToDelete);
        stopwatch.stop();

        print(
          'Deletion of tag across 1000 todos (50 hits) took: ${stopwatch.elapsedMilliseconds}ms',
        );

        verify(() => mockTagRepository.deleteTag(tagIdToDelete)).called(1);
        // saveTodo should be called exactly 50 times
        verify(() => mockTodoRepository.saveTodo(any())).called(50);
      },
    );
  });
}
