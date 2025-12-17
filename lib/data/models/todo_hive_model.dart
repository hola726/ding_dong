import 'package:hive/hive.dart';
import '../../core/constants/hive_constants.dart';
import '../../domain/entities/todo.dart';
import 'location_trigger_hive_model.dart';
import 'subtask_hive_model.dart';

/// Hive 저장용 Todo 모델
///
/// [Todo] 엔티티의 모든 데이터를 포함하며,
/// 하위 객체들([SubtaskHiveModel], [LocationTriggerHiveModel])도 함께 관리합니다.
class TodoHiveModel extends HiveObject {
  /// 할 일 고유 ID
  String id;

  /// 제목
  String title;

  /// 메모 (Nullable)
  String? memo;

  /// 완료 여부
  bool isCompleted;

  /// 마감 기한 (Nullable)
  DateTime? dueDate;

  /// 알림 발송 시간 (Nullable, Snooze 반영)
  DateTime? remindAt;

  /// 하위 태스크 목록
  List<SubtaskHiveModel> subtasks;

  /// 태그 ID 목록
  List<String> tagIds;

  /// 위치 트리거 정보 (Nullable)
  LocationTriggerHiveModel? location;

  /// 반복 규칙 문자열 (Nullable)
  String? recurrenceRule;

  /// 생성 일시
  DateTime createdAt;

  TodoHiveModel({
    required this.id,
    required this.title,
    this.memo,
    required this.isCompleted,
    this.dueDate,
    this.remindAt,
    required this.subtasks,
    required this.tagIds,
    this.location,
    this.recurrenceRule,
    required this.createdAt,
  });

  /// Domain Entity -> Hive Model 변환
  factory TodoHiveModel.fromEntity(Todo entity) {
    return TodoHiveModel(
      id: entity.id,
      title: entity.title,
      memo: entity.memo,
      isCompleted: entity.isCompleted,
      dueDate: entity.dueDate,
      remindAt: entity.remindAt,
      // 리스트 내부의 객체들도 HiveModel로 변환
      subtasks: entity.subtasks
          .map((e) => SubtaskHiveModel.fromEntity(e))
          .toList(),
      tagIds: entity.tagIds,
      location: entity.location != null
          ? LocationTriggerHiveModel.fromEntity(entity.location!)
          : null,
      recurrenceRule: entity.recurrenceRule,
      createdAt: entity.createdAt,
    );
  }

  /// Hive Model -> Domain Entity 변환
  Todo toEntity() {
    return Todo(
      id: id,
      title: title,
      memo: memo,
      isCompleted: isCompleted,
      dueDate: dueDate,
      remindAt: remindAt,
      // 리스트 내부의 객체들도 Entity로 변환
      subtasks: subtasks.map((e) => e.toEntity()).toList(),
      tagIds: tagIds,
      location: location?.toEntity(),
      recurrenceRule: recurrenceRule,
      createdAt: createdAt,
    );
  }
}

/// TodoHiveModel용 수동 TypeAdapter
class TodoAdapter extends TypeAdapter<TodoHiveModel> {
  @override
  final int typeId = HiveConstants.todoTypeId;

  @override
  TodoHiveModel read(BinaryReader reader) {
    // Helper function to read nullable DateTime from int milliseconds
    DateTime? _readDate(dynamic value) {
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return null;
    }

    return TodoHiveModel(
      id: reader.readString(),
      title: reader.readString(),
      memo: reader.read(), // Nullable String
      isCompleted: reader.readBool(),
      // DateTime은 int(milliseconds)로 저장되므로 변환 필요 (nullable 체크)
      dueDate: _readDate(reader.read()),
      remindAt: _readDate(reader.read()),
      // List 타입 캐스팅 주의
      subtasks: (reader.readList()).cast<SubtaskHiveModel>(),
      tagIds: (reader.readList()).cast<String>(),
      location: reader.read(), // Nullable Object
      recurrenceRule: reader.read(), // Nullable String
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, TodoHiveModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.write(obj.memo);
    writer.writeBool(obj.isCompleted);
    writer.write(obj.dueDate?.millisecondsSinceEpoch); // DateTime -> int
    writer.write(obj.remindAt?.millisecondsSinceEpoch);
    writer.writeList(obj.subtasks);
    writer.writeList(obj.tagIds);
    writer.write(obj.location);
    writer.write(obj.recurrenceRule);
    writer.writeInt(
      obj.createdAt.millisecondsSinceEpoch,
    ); // non-nullable DateTime
  }
}
