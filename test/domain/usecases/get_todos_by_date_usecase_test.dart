import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/domain/repositories/todo_repository.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  late GetTodosByDateUseCase useCase;
  late MockTodoRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(DateTime.now());
  });

  setUp(() {
    mockRepository = MockTodoRepository();
    useCase = GetTodosByDateUseCase(mockRepository);
  });

  test('should call repository with correct start and end of day', () async {
    // arrange
    final targetDate = DateTime(2023, 10, 10, 15, 30); // Middle of the day
    final expectedStart = DateTime(2023, 10, 10, 0, 0, 0);
    final expectedEnd = DateTime(2023, 10, 10, 23, 59, 59);

    when(
      () => mockRepository.getTodosByDateRange(any(), any()),
    ).thenAnswer((_) async => []);

    // act
    await useCase(targetDate);

    // assert
    verify(
      () => mockRepository.getTodosByDateRange(expectedStart, expectedEnd),
    ).called(1);
  });
}
