import 'package:hive/hive.dart';
import '../../core/constants/hive_constants.dart';
import '../../domain/entities/subtask.dart';

/// Hive 저장용 Subtask 모델
///
/// [Subtask] 엔티티의 데이터를 로컬 DB(Hive)에 저장하기 위한 형태입니다.
/// HiveObject를 상속받아 Hive의 부가 기능(save, delete 등)을 사용할 수 있습니다.
class SubtaskHiveModel extends HiveObject {
  /// 서브태스크 고유 ID
  String id;

  /// 서브태스크 내용
  String title;

  /// 완료 여부
  bool isCompleted;

  SubtaskHiveModel({
    required this.id,
    required this.title,
    required this.isCompleted,
  });

  /// Domain Entity -> Hive Model 변환
  ///
  /// 비즈니스 로직에서 사용하는 [Subtask] 객체를
  /// 데이터베이스 저장용 모델로 변환합니다.
  factory SubtaskHiveModel.fromEntity(Subtask entity) {
    return SubtaskHiveModel(
      id: entity.id,
      title: entity.title,
      isCompleted: entity.isCompleted,
    );
  }

  /// Hive Model -> Domain Entity 변환
  ///
  /// 데이터베이스에서 불러온 모델을
  /// 비즈니스 로직용 [Subtask] 객체로 변환합니다.
  Subtask toEntity() {
    return Subtask(id: id, title: title, isCompleted: isCompleted);
  }
}

/// 수동으로 작성한 Hive TypeAdapter (Code Gen 대체)
///
/// [SubtaskHiveModel] 객체를 바이너리 데이터로 직렬화(Write)하거나
/// 역직렬화(Read)하는 역할을 수행합니다.
class SubtaskAdapter extends TypeAdapter<SubtaskHiveModel> {
  @override
  final int typeId = HiveConstants.subtaskTypeId;

  @override
  SubtaskHiveModel read(BinaryReader reader) {
    return SubtaskHiveModel(
      id: reader.readString(),
      title: reader.readString(),
      isCompleted: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, SubtaskHiveModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeBool(obj.isCompleted);
  }
}
