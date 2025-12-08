import 'package:hive/hive.dart';
import '../../core/constants/hive_constants.dart';
import '../../domain/entities/location_trigger.dart';

/// Hive 저장용 LocationTrigger 모델
///
/// [LocationTrigger] 엔티티의 데이터를 로컬 DB에 저장하기 위한 모델입니다.
class LocationTriggerHiveModel extends HiveObject {
  /// 위도
  double latitude;

  /// 경도
  double longitude;

  /// 감지 반경 (m)
  double radius;

  /// 진입 시 트리거 여부 (true: 진입, false: 이탈)
  bool triggersOnEnter;

  /// 주소 또는 장소명 (Nullable)
  String? address;

  LocationTriggerHiveModel({
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.triggersOnEnter,
    this.address,
  });

  /// Domain Entity -> Hive Model 변환
  factory LocationTriggerHiveModel.fromEntity(LocationTrigger entity) {
    return LocationTriggerHiveModel(
      latitude: entity.latitude,
      longitude: entity.longitude,
      radius: entity.radius,
      triggersOnEnter: entity.triggersOnEnter,
      address: entity.address,
    );
  }

  /// Hive Model -> Domain Entity 변환
  LocationTrigger toEntity() {
    return LocationTrigger(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      triggersOnEnter: triggersOnEnter,
      address: address,
    );
  }
}

/// LocationTriggerHiveModel용 수동 TypeAdapter
class LocationTriggerAdapter extends TypeAdapter<LocationTriggerHiveModel> {
  @override
  final int typeId = HiveConstants.locationTriggerTypeId;

  @override
  LocationTriggerHiveModel read(BinaryReader reader) {
    return LocationTriggerHiveModel(
      latitude: reader.readDouble(),
      longitude: reader.readDouble(),
      radius: reader.readDouble(),
      triggersOnEnter: reader.readBool(),
      address: reader.read(), // Nullable 읽기
    );
  }

  @override
  void write(BinaryWriter writer, LocationTriggerHiveModel obj) {
    writer.writeDouble(obj.latitude);
    writer.writeDouble(obj.longitude);
    writer.writeDouble(obj.radius);
    writer.writeBool(obj.triggersOnEnter);
    writer.write(obj.address); // Nullable 쓰기
  }
}
