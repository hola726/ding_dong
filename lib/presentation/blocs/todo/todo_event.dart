import 'package:equatable/equatable.dart';
import '../../../domain/entities/todo.dart';

/// Todo 관련 이벤트 (UI -> BLoC)
abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

/// 초기 데이터 로드 및 스트림 구독 시작 이벤트
class LoadTodos extends TodoEvent {}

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
