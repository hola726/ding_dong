import '../entities/todo.dart';

/// 할 일(Todo) 데이터 저장소 인터페이스
///
/// 도메인 계층(Domain Layer)에서 데이터를 주고받는 규약을 정의합니다.
/// 실제 구현(Data Layer)은 Hive, API 등 구체적인 방식에 따라 달라질 수 있습니다.
abstract class TodoRepository {
  /// 모든 할 일 목록을 스트림으로 제공합니다.
  /// 데이터가 변경될 때마다 새로운 리스트를 방출해야 합니다.
  Stream<List<Todo>> getTodos();

  /// 특정 ID의 할 일을 조회합니다.
  Future<Todo?> getTodoById(String id);

  /// 할 일을 생성하거나 수정합니다.
  /// ID가 이미 존재하면 덮어쓰고(Update), 없으면 새로 생성(Create)합니다.
  Future<void> saveTodo(Todo todo);

  /// 특정 ID의 할 일을 삭제합니다.
  Future<void> deleteTodo(String id);

  /// -------------------------------------------------------
  /// 편의 메서드 (Optional methods for convenience)
  /// -------------------------------------------------------

  /// 특정 기간(시작~끝)에 해당하는 할 일 목록을 조회합니다.
  /// 날짜 필터링이 필요한 화면(캘린더 등)에서 사용합니다.
  Future<List<Todo>> getTodosByDateRange(DateTime start, DateTime end);
}
