import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_local_data_source.dart';
import '../models/todo_hive_model.dart';

/// Todo 저장소 구현체 (Repository Implementation)
///
/// Domain Layer의 [TodoRepository] 인터페이스를 구현합니다.
/// [TodoLocalDataSource]를 통해 Hive DB에서 데이터를 가져오고,
/// 이를 [Todo] 엔티티로 변환하여 Domain Layer로 전달합니다.
class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource _localDataSource;

  TodoRepositoryImpl(this._localDataSource);

  @override
  Stream<List<Todo>> getTodos() async* {
    // 1. 초기 데이터 즉시 방출
    final initialModels = await _localDataSource.getTodos();
    yield initialModels.map((m) => m.toEntity()).toList();

    // 2. 이후 변경사항 관찰하여 방출 (yield*)
    yield* _localDataSource.watchTodos().map((models) {
      return models.map((m) => m.toEntity()).toList();
    });
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    final hiveModel = await _localDataSource.getTodoById(id);
    return hiveModel?.toEntity();
  }

  @override
  Future<void> saveTodo(Todo todo) async {
    // Entity -> HiveModel 변환 후 저장
    final hiveModel = TodoHiveModel.fromEntity(todo);
    await _localDataSource.saveTodo(hiveModel);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _localDataSource.deleteTodo(id);
  }

  @override
  Future<List<Todo>> getTodosByDateRange(DateTime start, DateTime end) async {
    final hiveModels = await _localDataSource.getTodosByDateRange(start, end);
    return hiveModels.map((model) => model.toEntity()).toList();
  }
}
