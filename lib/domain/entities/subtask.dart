import 'package:equatable/equatable.dart';

/// 하위 할 일 (Subtask)
///
/// 하나의 [Todo]에 포함되는 작은 체크리스트 항목입니다.
/// 예: "장보기" Todo의 하위 항목으로 "우유", "계란", "빵" 등.
class Subtask extends Equatable {
  /// 서브태스크 고유 ID (UUID)
  final String id;

  /// 서브태스크 내용
  final String title;

  /// 완료 여부
  /// - `true`: 완료됨
  /// - `false`: 미완료
  final bool isCompleted;

  const Subtask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  /// 불변 객체의 속성을 변경한 복사본을 생성합니다.
  Subtask copyWith({String? id, String? title, bool? isCompleted}) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object> get props => [id, title, isCompleted];
}
