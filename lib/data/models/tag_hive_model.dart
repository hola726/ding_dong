import 'package:hive/hive.dart';
import '../../core/constants/hive_constants.dart';
import '../../domain/entities/tag.dart';

/// Hive 저장용 Tag 모델
///
/// [Tag] 엔티티의 데이터를 로컬 DB에 저장하기 위한 모델입니다.
class TagHiveModel extends HiveObject {
  /// 태그 고유 ID
  String id;

  /// 태그 이름
  String name;

  /// 태그 색상 코드 (Hex String)
  String colorHex;

  TagHiveModel({required this.id, required this.name, required this.colorHex});

  /// Domain Entity -> Hive Model 변환
  factory TagHiveModel.fromEntity(Tag entity) {
    return TagHiveModel(
      id: entity.id,
      name: entity.name,
      colorHex: entity.colorHex,
    );
  }

  /// Hive Model -> Domain Entity 변환
  Tag toEntity() {
    return Tag(id: id, name: name, colorHex: colorHex);
  }
}

/// TagHiveModel용 수동 TypeAdapter
class TagAdapter extends TypeAdapter<TagHiveModel> {
  @override
  final int typeId = HiveConstants.tagTypeId;

  @override
  TagHiveModel read(BinaryReader reader) {
    return TagHiveModel(
      id: reader.readString(),
      name: reader.readString(),
      colorHex: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, TagHiveModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.colorHex);
  }
}
