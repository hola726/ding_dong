import '../entities/tag.dart';

/// 태그(Tag) 데이터 저장소 인터페이스
abstract class TagRepository {
  /// 저장된 모든 태그 목록을 스트림으로 제공합니다.
  Stream<List<Tag>> getTags();

  /// 태그를 생성하거나 수정합니다.
  Future<void> saveTag(Tag tag);

  /// 특정 ID의 태그를 삭제합니다.
  Future<void> deleteTag(String id);
}
