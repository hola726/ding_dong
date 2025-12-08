import 'package:equatable/equatable.dart';

/// 태그 (Tag)
///
/// 할 일([Todo])을 분류하기 위한 라벨입니다.
/// 색상(`colorHex`) 정보를 포함하여 UI에서 시각적으로 구분할 수 있습니다.
class Tag extends Equatable {
  /// 태그 고유 ID (UUID)
  final String id;

  /// 태그 이름 (예: "업무", "개인", "운동")
  final String name;

  /// 태그 색상 코드 (Hex String, 예: "#FF0000")
  final String colorHex;

  const Tag({required this.id, required this.name, required this.colorHex});

  @override
  List<Object> get props => [id, name, colorHex];
}
