import 'package:equatable/equatable.dart';
import 'location_trigger.dart';
import 'subtask.dart';

/// 할 일 (Todo) - 핵심 도메인 엔티티
///
/// 앱의 가장 기본이 되는 '할 일' 단위입니다.
/// 단순한 텍스트 보 외에 알림, 위치, 서브태스크 등 복합적인 정보를 담고 있습니다.
class Todo extends Equatable {
  /// 할 일 고유 ID (UUID)
  final String id;

  /// 할 일 제목 (필수)
  final String title;

  /// 추가 메모 (선택)
  final String? memo;

  /// 완료 여부
  /// - `true`: 완료됨
  /// - `false`: 미완료
  final bool isCompleted;

  /// 마감 기한 (Due Date)
  /// - 사용자가 설정한 원래의 할 일 수행 시간입니다.
  /// - 알림 기준 시간이 될 수 있습니다.
  final DateTime? dueDate;

  /// 실제 알림 발송 시간 (Remind At)
  /// - '미루기(Snooze)' 기능 사용 시 업데이트 됩니다.
  /// - `dueDate`가 지나더라도 `remindAt`이 미래라면 알림이 울립니다.
  final DateTime? remindAt;

  /// 하위 태스크 목록 (Checklist)
  final List<Subtask> subtasks;

  /// 연결된 태그 ID 목록
  /// [Tag] 엔티티의 ID를 참조합니다.
  final List<String> tagIds;

  /// 위치 기반 알림 설정 (Geofencing)
  /// 특정 위치 진입/이탈 시 알림을 트리거합니다.
  final LocationTrigger? location;

  /// 반복 규칙 (Recurrence Rule)
  /// - 표준 iCalendar RRULE 포맷 문자열을 따르는 것을 권장합니다.
  /// - 예: "FREQ=DAILY;INTERVAL=1" (매일)
  final String? recurrenceRule;

  /// 생성 일시
  final DateTime createdAt;

  const Todo({
    required this.id,
    required this.title,
    this.memo,
    this.isCompleted = false,
    this.dueDate,
    this.remindAt,
    this.subtasks = const [],
    this.tagIds = const [],
    this.location,
    this.recurrenceRule,
    required this.createdAt,
  });

  /// 불변 객체의 속성을 변경한 복사본을 생성합니다.
  /// (State Management에서 상태 업데이트 시 주로 사용됨)
  Todo copyWith({
    String? id,
    String? title,
    String? memo,
    bool? isCompleted,
    DateTime? dueDate,
    DateTime? remindAt,
    List<Subtask>? subtasks,
    List<String>? tagIds,
    LocationTrigger? location,
    Object? recurrenceRule = _undefined, // null을 명시적으로 넘기기 위해 Object? 사용
    DateTime? createdAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      memo: memo ?? this.memo,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      remindAt: remindAt ?? this.remindAt,
      subtasks: subtasks ?? this.subtasks,
      tagIds: tagIds ?? this.tagIds,
      location: location ?? this.location,
      recurrenceRule: recurrenceRule == _undefined
          ? this.recurrenceRule
          : recurrenceRule as String?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static const _undefined = Object();

  @override
  List<Object?> get props => [
    id,
    title,
    memo,
    isCompleted,
    dueDate,
    remindAt,
    subtasks,
    tagIds,
    location,
    recurrenceRule,
    createdAt,
  ];
}
