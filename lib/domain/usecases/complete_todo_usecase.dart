import 'package:uuid/uuid.dart';
import '../../core/utils/recurrence_helper.dart'; // import Helper
import '../../domain/entities/todo.dart';

import 'todo_usecases.dart'; // import SaveTodoUseCase

/// 할 일 완료 처리 유즈케이스
///
/// 단순 완료 처리뿐만 아니라, 반복 일정(Recurring Task)인 경우
/// 다음 반복 할 일을 생성하는 로직을 포함합니다.
class CompleteTodoUseCase {
  final SaveTodoUseCase _saveTodoUseCase;

  CompleteTodoUseCase(this._saveTodoUseCase);

  Future<void> call(Todo todo) async {
    // 0. 이미 완료된 할 일이면 중복 처리 방지 (중요!)
    if (todo.isCompleted) return;

    // 1. 현재 할 일 완료 처리 (isCompleted = true)
    final completedTodo = todo.copyWith(isCompleted: true);
    // SaveTodoUseCase 내부에서 알림 취소 로직이 포함되어 있으므로 알림도 함께 관리됨
    await _saveTodoUseCase(completedTodo);

    // 2. 반복 일정인지 확인
    if (todo.recurrenceRule != null && todo.recurrenceRule!.isNotEmpty) {
      try {
        // 다음 일정 계산
        // 기준일은 dueDate가 있다면 dueDate, 없다면 완료 시점(오늘)?
        // 보통 일정은 dueDate 기준으로 반복됨.
        final baseDate = todo.dueDate ?? DateTime.now();

        final nextDate = RecurrenceHelper.getNextOccurrence(
          baseDate,
          todo.recurrenceRule!,
        );

        if (nextDate != null) {
          // 마감기한과 알림 시간 사이의 상대적 간격 계산 (예: 10분 전 알림 등)
          DateTime? nextRemindAt;
          if (todo.remindAt != null && todo.dueDate != null) {
            final offset = todo.remindAt!.difference(todo.dueDate!);
            nextRemindAt = nextDate.add(offset);
          } else if (todo.remindAt != null) {
            // 마감일은 없지만 알림 시간만 있는 경우, 다음 날짜 기준 동일 시간 등으로 처리 가능하나
            // 여기서는 단순 offset 유지 (이미 nextDate가 rrule에 의해 계산됨)
            final offset = todo.remindAt!.difference(baseDate);
            nextRemindAt = nextDate.add(offset);
          }

          // 3. 다음 할 일 생성
          final nextTodo = Todo(
            id: const Uuid().v4(), // 새로운 ID 생성
            title: todo.title, // 제목 동일
            memo: todo.memo, // 메모 복사 (선택)
            isCompleted: false, // 미완료 상태
            dueDate: nextDate,
            remindAt: nextRemindAt,
            subtasks: todo.subtasks
                .map(
                  (s) => s.copyWith(
                    id: const Uuid().v4(), // 새 ID 부여로 정합성 확보
                    isCompleted: false,
                  ),
                )
                .toList(), // 서브태스크 리셋 및 ID 재생성
            tagIds: todo.tagIds,
            location: todo.location,
            recurrenceRule: todo.recurrenceRule, // 반복 규칙 유지
            createdAt: DateTime.now(),
          );

          // 4. 다음 할 일 저장
          await _saveTodoUseCase(nextTodo);
        }
      } catch (e) {
        // 복구 전략: 다음 일정 생성 실패 시 로그를 남기고 알림.
        // 트랜잭션이 없으므로, 사용자에게 알리거나 재시도 큐에 넣는 것이 최선.
        // 여기서는 에러를 전파하여 Bloc에서 처리하게 함.
        throw Exception("Failed to spawn next occurrence: $e");
      }
    }
  }
}
