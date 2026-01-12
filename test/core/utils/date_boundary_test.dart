import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/domain/usecases/todo_usecases.dart';
import 'package:ding_dong/domain/repositories/todo_repository.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  late GetTodosByDateUseCase getTodosByDateUseCase;
  late MockTodoRepository mockTodoRepository;

  setUp(() {
    mockTodoRepository = MockTodoRepository();
    getTodosByDateUseCase = GetTodosByDateUseCase(mockTodoRepository);
  });

  group('Date Boundary Test (23:59:59)', () {
    test('should include todos exactly at 23:59:59', () async {
      final targetDate = DateTime(2023, 12, 25);

      when(
        () => mockTodoRepository.getTodosByDateRange(any(), any()),
      ).thenAnswer((_) async => []);

      await getTodosByDateUseCase(targetDate);

      // Verify boundary capture
      verify(
        () => mockTodoRepository.getTodosByDateRange(
          DateTime(2023, 12, 25, 0, 0, 0),
          DateTime(2023, 12, 25, 23, 59, 59),
        ),
      ).called(1);
    });
  });
}
