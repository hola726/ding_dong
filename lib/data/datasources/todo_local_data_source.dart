import '../../core/services/hive_service.dart';

import '../models/todo_hive_model.dart';

/// Todo 로컬 데이터 소스 (Hive 구현체)
///
/// [HiveService]를 통해 열려있는 Box에 접근하여
/// 실제 데이터를 읽고 쓰는 저수준 작업을 수행합니다.
class TodoLocalDataSource {
  /// 모든 할 일 목록 조회
  ///
  /// Box에 저장된 모든 값을 List 형태로 반환합니다.
  /// (데이터가 없으면 더미 데이터를 초기화합니다 - 개발용)
  Future<List<TodoHiveModel>> getTodos() async {
    final box = HiveService.todoBox;
    return box.values.toList();
  }

  /// 할 일 목록 변경 감시 스트림
  Stream<List<TodoHiveModel>> watchTodos() {
    final box = HiveService.todoBox;
    // watch() 는 BoxEvent를 방출하므로, 이벤트가 올 때마다 전체 리스트를 다시 내보냅니다.
    return box.watch().map((_) => box.values.toList());
  }

  /// ID로 특정 할 일 조회
  ///
  /// [id]를 Key로 사용하여 데이터를 찾습니다.
  Future<TodoHiveModel?> getTodoById(String id) async {
    final box = HiveService.todoBox;
    // Hive는 put(key, value)로 저장했을 경우 key로 조회 가능
    return box.get(id);
  }

  /// 할 일 저장 (생성 및 수정)
  ///
  /// [todoModel.id]를 Key로 사용하여 데이터를 저장합니다.
  /// 이미 존재하는 Key라면 덮어쓰기(Update) 됩니다.
  Future<void> saveTodo(TodoHiveModel todoModel) async {
    final box = HiveService.todoBox;
    await box.put(todoModel.id, todoModel);
  }

  /// 할 일 삭제
  Future<void> deleteTodo(String id) async {
    final box = HiveService.todoBox;
    await box.delete(id);
  }

  /// 날짜 범위 필터링 조회 (Helper)
  ///
  /// [start]와 [end] 사이에 있는 [dueDate]를 가진 할 일만 필터링합니다.
  Future<List<TodoHiveModel>> getTodosByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final box = HiveService.todoBox;
    final allTodos = box.values;

    return allTodos.where((todo) {
      if (todo.dueDate == null) return false;
      // 시간 범위 비교 (초 단위 오차 보정)
      return todo.dueDate!.isAfter(
            start.subtract(const Duration(seconds: 1)),
          ) &&
          todo.dueDate!.isBefore(end.add(const Duration(seconds: 1)));
    }).toList();
  }
}
