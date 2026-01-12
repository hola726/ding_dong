import '../../core/services/notification_service.dart';
import '../../core/utils/notification_id_helper.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

/// 할 일(Todo) 관련 비즈니스 로직 모음
///
/// UseCase는 단일 책임 원칙(SRP)에 따라 하나의 기능만 수행해야 하지만,
/// 파일 관리를 위해 관련된 UseCase들을 파일 하나에 모으거나 개별 파일로 분리할 수 있습니다.
/// 여기서는 개별 클래스로 정의하되, 편의상 한 파일에 모아서 볼 수도 있게 구성하거나 개별 파일로 나눕니다.
/// (사용자 요청에 따라 주석을 상세히 달기 위해 개별 파일 권장 -> 여기서는 파일 하나에 관련 UseCase를 모아두겠습니다)

/// 모든 할 일 목록 스트림 조회 유즈케이스
class GetTodoStreamUseCase {
  final TodoRepository _repository;

  GetTodoStreamUseCase(this._repository);

  // call() 메서드를 사용하면 객체를 함수처럼 실행할 수 있습니다. 예: getTodos()
  Stream<List<Todo>> call() {
    return _repository.getTodos();
  }
}

/// 할 일 저장(생성/수정) 유즈케이스
class SaveTodoUseCase {
  final TodoRepository _repository;
  final NotificationService _notificationService;

  SaveTodoUseCase(this._repository, this._notificationService);

  Future<void> call(Todo todo) async {
    // 유효성 검사
    if (todo.title.trim().isEmpty) {
      throw Exception('Title cannot be empty');
    }

    // 1. DB 저장
    await _repository.saveTodo(todo);

    // 2. 알림 갱신 로직
    final notificationId = NotificationIdHelper.getBaseId(todo.id);

    // dueDate와 remindAt 등을 고려하여 알림 스케줄링
    // 기획서상 remindAt(snooze)이 있으면 그것을 우선, 아니면 dueDate 사용
    final scheduleTime = todo.remindAt ?? todo.dueDate;

    if (scheduleTime != null && !todo.isCompleted) {
      // 미래 시간인 경우에만 스케줄링 (NotificationService 내부에서 과거 체크 함)
      await _notificationService.scheduleNotification(
        id: notificationId,
        title: '딩동! 할 일 할 시간이에요 🔔',
        body: todo.title,
        scheduledDate: scheduleTime,
        payload: todo.id,
      );
    } else {
      // 날짜가 없거나 완료된 경우 기존 알림 취소
      await _notificationService.cancelNotification(notificationId);
    }
  }
}

/// 할 일 삭제 유즈케이스
class DeleteTodoUseCase {
  final TodoRepository _repository;
  final NotificationService _notificationService;

  DeleteTodoUseCase(this._repository, this._notificationService);

  Future<void> call(String id) async {
    // 1. DB 삭제
    await _repository.deleteTodo(id);

    // 2. 알림 취소 (모든 종류의 알림 취소)
    await _notificationService.cancelNotification(
      NotificationIdHelper.getBaseId(id),
    );
    await _notificationService.cancelNotification(
      NotificationIdHelper.getReshowId(id),
    );
    await _notificationService.cancelNotification(
      NotificationIdHelper.getSnoozeId(id),
    );
  }
}

/// 날짜 범위별 할 일 조회 유즈케이스 (캘린더/일별 보기용)
class GetTodosByDateUseCase {
  final TodoRepository _repository;

  GetTodosByDateUseCase(this._repository);

  Future<List<Todo>> call(DateTime date) async {
    // 해당 날짜의 00:00:00 ~ 23:59:59 범위 설정
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _repository.getTodosByDateRange(start, end);
  }
}
