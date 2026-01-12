import '../../core/services/hive_service.dart';
import '../models/tag_hive_model.dart';

/// Tag 로컬 데이터 소스 (Hive 구현체)
class TagLocalDataSource {
  /// 모든 태그 목록 조회
  Future<List<TagHiveModel>> getTags() async {
    final box = HiveService.tagBox;
    return box.values.toList();
  }

  // ---------------------------------------------------------------------------

  /// 태그 저장 (생성 및 수정)
  Future<void> saveTag(TagHiveModel tagModel) async {
    final box = HiveService.tagBox;
    await box.put(tagModel.id, tagModel);
  }

  /// 태그 목록 삭제
  Future<void> deleteTag(String id) async {
    final box = HiveService.tagBox;
    await box.delete(id);
  }

  /// 태그 목록 변경 감시
  Stream<List<TagHiveModel>> watchTags() {
    final box = HiveService.tagBox;
    return box.watch().map((_) => box.values.toList());
  }
}
