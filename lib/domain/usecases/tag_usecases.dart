import '../entities/tag.dart';
import '../repositories/tag_repository.dart';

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

/// 태그 삭제 유즈케이스
class DeleteTagUseCase {
  final TagRepository _repository;

  DeleteTagUseCase(this._repository);

  Future<void> call(String id) async {
    await _repository.deleteTag(id);
  }
}
