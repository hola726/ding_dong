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
    // Hive의 watch() 기능을 활용하거나, 단순 호출 후 Stream으로 변환할 수 있습니다.
    // 여기서는 단순 호출 방식을 사용하며, 추후 Hive의 watch 기능을 붙여 리액티브하게 만들 수 있습니다.
    // 일단은 1회성 데이터를 Stream으로 내보냅니다.
    // (실제 앱에서는 RxDart나 Hive의 watch()를 써서 실시간 업데이트를 반영해야 함)

    // 1. 데이터소스에서 HiveModel 리스트 조회
    final hiveModels = await _localDataSource.getTodos();

    // 2. HiveModel -> Entity 변환
    final entities = hiveModels.map((model) => model.toEntity()).toList();

    // 3. 스트림으로 방출
    yield entities;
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
