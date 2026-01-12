import 'package:equatable/equatable.dart';
import '../../../domain/entities/todo.dart';

/// Todo 관련 이벤트 (UI -> BLoC)
abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

/// 초기 데이터 로드 및 스트림 구독 시작 이벤트
class LoadTodos extends TodoEvent {
  const LoadTodos();
}

/// 새로운 할 일 추가 이벤트
class AddTodo extends TodoEvent {
  final Todo todo;

  const AddTodo(this.todo);

  @override
  List<Object?> get props => [todo];
}

/// 기존 할 일 수정 이벤트 (완료 처리, 내용 변경 등)
class UpdateTodo extends TodoEvent {
  final Todo todo;

  const UpdateTodo(this.todo);

  @override
  List<Object?> get props => [todo];
}

/// 할 일 삭제 이벤트
class DeleteTodo extends TodoEvent {
  final String id;

  const DeleteTodo(this.id);

  @override
  List<Object?> get props => [id];
}

/// (내부용) 스트림에서 새로운 데이터가 왔음을 알리는 이벤트
class TodosUpdated extends TodoEvent {
  final List<Todo> todos;

  const TodosUpdated(this.todos);

  @override
  List<Object?> get props => [todos];
}

/// 할 일 '다시 알림' 하기 이벤트 (즉시 로컬 알림 발송)
class ReshowNotification extends TodoEvent {
  final Todo todo;

  const ReshowNotification(this.todo);

  @override
  List<Object?> get props => [todo];
}

/// 할 일 '미루기' 이벤트 (Snooze)
class SnoozeTodo extends TodoEvent {
  final Todo todo;
  final Duration duration;

  const SnoozeTodo(this.todo, this.duration);

  @override
  List<Object?> get props => [todo, duration];
}

enum SortOption { createdDesc, dueDateAsc, titleAsc }

class UpdateFilter extends TodoEvent {
  final String? searchQuery;
  final SortOption? sortOption;
  final List<String>? filterTagIds;

  const UpdateFilter({this.searchQuery, this.sortOption, this.filterTagIds});

  @override
  List<Object?> get props => [searchQuery, sortOption, filterTagIds];
}
