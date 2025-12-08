import '../../domain/entities/tag.dart';
import '../../domain/repositories/tag_repository.dart';
import '../datasources/tag_local_data_source.dart';
import '../models/tag_hive_model.dart';

/// Tag 저장소 구현체 (Repository Implementation)
class TagRepositoryImpl implements TagRepository {
  final TagLocalDataSource _localDataSource;

  TagRepositoryImpl(this._localDataSource);

  @override
  Stream<List<Tag>> getTags() async* {
    final hiveModels = await _localDataSource.getTags();
    final entities = hiveModels.map((model) => model.toEntity()).toList();
    yield entities;
  }

  @override
  Future<void> saveTag(Tag tag) async {
    final hiveModel = TagHiveModel.fromEntity(tag);
    await _localDataSource.saveTag(hiveModel);
  }

  @override
  Future<void> deleteTag(String id) async {
    await _localDataSource.deleteTag(id);
  }
}
