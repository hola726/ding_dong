import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

/// 할 일(Todo) 관련 비즈니스 로직 모음
///
/// UseCase는 단일 책임 원칙(SRP)에 따라 하나의 기능만 수행해야 하지만,
/// 파일 관리를 위해 관련된 UseCase들을 파일 하나에 모으거나 개별 파일로 분리할 수 있습니다.
/// 여기서는 개별 클래스로 정의하되, 편의상 한 파일에 모아서 볼 수도 있게 구성하거나 개별 파일로 나눕니다.
/// (사용자 요청에 따라 주석을 상세히 달기 위해 개별 파일 권장 -> 여기서는 파일 하나에 관련 UseCase를 모아두겠습니다)

/// 모든 할 일 목록 스트림 조회 유즈케이스
class GetTodoStreamUseCase {
  final TodoRepository _repository;

  GetTodoStreamUseCase(this._repository);

  // call() 메서드를 사용하면 객체를 함수처럼 실행할 수 있습니다. 예: getTodos()
  Stream<List<Todo>> call() {
    return _repository.getTodos();
  }
}

/// 할 일 저장(생성/수정) 유즈케이스
class SaveTodoUseCase {
  final TodoRepository _repository;

  SaveTodoUseCase(this._repository);

  Future<void> call(Todo todo) async {
    // 여기에 유효성 검사 로직 등을 추가할 수 있습니다.
    // 예: 제목이 비어있으면 에러 발생
    if (todo.title.trim().isEmpty) {
      throw Exception('Title cannot be empty');
    }
    await _repository.saveTodo(todo);
  }
}

/// 할 일 삭제 유즈케이스
class DeleteTodoUseCase {
  final TodoRepository _repository;

  DeleteTodoUseCase(this._repository);

  Future<void> call(String id) async {
    await _repository.deleteTodo(id);
  }
}

/// 날짜 범위별 할 일 조회 유즈케이스 (캘린더/일별 보기용)
class GetTodosByDateUseCase {
  final TodoRepository _repository;

  GetTodosByDateUseCase(this._repository);

  Future<List<Todo>> call(DateTime date) async {
    // 해당 날짜의 00:00:00 ~ 23:59:59 범위 설정
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _repository.getTodosByDateRange(start, end);
  }
}
