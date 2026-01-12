import '../entities/tag.dart';
import '../repositories/tag_repository.dart';
import '../repositories/todo_repository.dart';

/// 태그(Tag) 관련 비즈니스 로직 모음

/// 태그 목록 스트림 조회 유즈케이스
class GetTagStreamUseCase {
  final TagRepository _repository;

  GetTagStreamUseCase(this._repository);

  Stream<List<Tag>> call() {
    return _repository.getTags();
  }
}

/// 태그 저장(생성/수정) 유즈케이스
class SaveTagUseCase {
  final TagRepository _repository;

  SaveTagUseCase(this._repository);

  Future<void> call(Tag tag) async {
    if (tag.name.trim().isEmpty) {
      throw Exception('Tag name cannot be empty');
    }
    await _repository.saveTag(tag);
  }
}

/// 태그 삭제 유즈케이스 (참조 무결성 유지 포함)
class DeleteTagUseCase {
  final TagRepository _tagRepository;
  final TodoRepository _todoRepository;

  DeleteTagUseCase(this._tagRepository, this._todoRepository);

  Future<void> call(String id) async {
    // 1. 태그 삭제
    await _tagRepository.deleteTag(id);

    // 2. 참조 무결성 유지: 모든 Todo를 확인하여 삭제된 태그 ID를 가지고 있으면 제거
    // 주의: 효율성을 위해 전체 목록을 한 번에 가져와서 처리합니다.
    // 실무에서는 DB Query 수준(WHERE tagIds CONTAINS id)에서 처리하는 것이 좋으나,
    // 현재 Hive 추상화 계층에서는 전체 목록 필터링 후 저장을 수행합니다.
    final allTodos = await _todoRepository.getTodos().first;
    for (final todo in allTodos) {
      if (todo.tagIds.contains(id)) {
        final updatedTodo = todo.copyWith(
          tagIds: todo.tagIds.where((tagId) => tagId != id).toList(),
        );
        await _todoRepository.saveTodo(updatedTodo);
      }
    }
  }
}
