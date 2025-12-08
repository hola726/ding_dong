import 'package:equatable/equatable.dart';

/// 위치 기반 알림 실행 조건 (Location Trigger)
///
/// 특정 위치에 진입(Enter)하거나 이탈(Exit)할 때 알림을 발생시키기 위한
/// 지리적 정보와 트리거 조건을 정의합니다.
class LocationTrigger extends Equatable {
  /// 위도 (Latitude)
  final double latitude;

  /// 경도 (Longitude)
  final double longitude;

  /// 감지 반경 (미터 단위)
  /// 기본값: 100m
  final double radius;

  /// 진입 시 트리거 여부
  /// - `true`: 해당 반경에 진입할 때 알림 발생 (On Enter)
  /// - `false`: 해당 반경에서 나갈 때 알림 발생 (On Exit)
  final bool triggersOnEnter;

  /// 사람이 읽을 수 있는 주소 또는 장소명 (예: "집", "강남역 10번 출구")
  /// UI 표시 용도로 사용됩니다.
  final String? address;

  const LocationTrigger({
    required this.latitude,
    required this.longitude,
    this.radius = 100.0,
    this.triggersOnEnter = true,
    this.address,
  });

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    radius,
    triggersOnEnter,
    address,
  ];
}
