import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/repositories/todo_repository.dart';
import 'package:ding_dong/domain/repositories/tag_repository.dart';
import 'package:ding_dong/domain/usecases/tag_usecases.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

class MockTagRepository extends Mock implements TagRepository {}

class _FakeTodo extends Fake implements Todo {}

void main() {
  late DeleteTagUseCase useCase;
  late MockTodoRepository mockTodoRepository;
  late MockTagRepository mockTagRepository;

  setUpAll(() {
    registerFallbackValue(_FakeTodo());
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    mockTagRepository = MockTagRepository();
    useCase = DeleteTagUseCase(mockTagRepository, mockTodoRepository);
  });

  final tagId = 'tag123';
  final tTodoMatch = Todo(
    id: '1',
    title: 'Match',
    isCompleted: false,
    createdAt: DateTime.now(),
    tagIds: [tagId, 'otherTag'],
  );
  final tTodoNoMatch = Todo(
    id: '2',
    title: 'No Match',
    isCompleted: false,
    createdAt: DateTime.now(),
    tagIds: ['otherTag'],
  );

  test(
    'should delete tag and remove its ID from todos (Referential Integrity)',
    () async {
      // arrange
      when(
        () => mockTagRepository.deleteTag(any()),
      ).thenAnswer((_) async => {});
      when(
        () => mockTodoRepository.getTodos(),
      ).thenAnswer((_) => Stream.value([tTodoMatch, tTodoNoMatch]));
      when(
        () => mockTodoRepository.saveTodo(any()),
      ).thenAnswer((_) async => {});

      // act
      await useCase(tagId);

      // assert
      verify(() => mockTagRepository.deleteTag(tagId)).called(1);

      // Check if saveTodo was called only for the matching todo
      // and the tagId was removed.
      final capturedTodos = verify(
        () => mockTodoRepository.saveTodo(captureAny()),
      ).captured;
      expect(capturedTodos.length, 1);
      final savedTodo = capturedTodos.first as Todo;
      expect(savedTodo.id, '1');
      expect(savedTodo.tagIds, ['otherTag']);
      expect(savedTodo.tagIds.contains(tagId), isFalse);
    },
  );
}
