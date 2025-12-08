import '../../core/services/hive_service.dart';
import '../../core/utils/dummy_data_generator.dart';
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

    // 더미 데이터 주입 로직 (개발 편의성)
    if (box.isEmpty) {
      // 순환 참조 방지를 위해 지연 import 또는 직접 모델 생성 필요하지만,
      // 여기서는 DummyDataGenerator를 사용하여 주입
      // (실제 프로덕션에서는 제거해야 할 로직)
      final dummyTodos = _generateDummyModels();
      for (final todo in dummyTodos) {
        await box.put(todo.id, todo);
      }
    }

    return box.values.toList();
  }

  // ---------------------------------------------------------------------------
  // Private Helper (Dummy Injection)
  // ---------------------------------------------------------------------------
  List<TodoHiveModel> _generateDummyModels() {
    // 임시 더미 데이터 생성 (Utils 의존성 없이 간단히 처리하거나 Utils import 필요)
    // 여기서는 간단하게 Utils 없이 직접 모델 몇 개 생성 (import 복잡도 회피)
    // 또는 상단에 import 추가 후 사용.

    // NOTE: 실제로는 DummyDataGenerator를 쓰고 싶지만,
    // DataSource가 Core Utils를 의존하는 것은 괜찮음.
    // 하지만 import를 추가해야 하므로, 아래와 같이 처리.
    return []; // 실제 구현은 replace_file_content에서 import 추가와 함께 진행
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
