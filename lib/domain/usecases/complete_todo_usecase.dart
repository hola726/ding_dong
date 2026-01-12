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
          // 3. 다음 할 일 생성
          final nextTodo = Todo(
            id: const Uuid().v4(), // 새로운 ID 생성
            title: todo.title, // 제목 동일
            memo: todo.memo, // 메모 복사 (선택)
            isCompleted: false, // 미완료 상태
            dueDate: nextDate,
            remindAt:
                null, // 알림 시간은 리셋? 아니면 dueDate 기준으로 다시 설정되어야 함. (SaveTodoUseCase가 처리하게 둠)
            // remindAt은 보통 dueDate와 연동되거나 별도 오프셋이 있음.
            // 여기서는 null로 두면 SaveTodoUseCase가 dueDate 기준으로 스케줄링 시도할 것임(로직 확인 필요).
            // SaveTodoUseCase 로직: scheduleTime = todo.remindAt ?? todo.dueDate;
            // 따라서 dueDate만 있어도 알림이 감. OK.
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
