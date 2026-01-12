import 'package:equatable/equatable.dart';
import '../../../domain/entities/todo.dart';
import 'todo_event.dart'; // SortOption 사용을 위해

/// Todo 상태 (BLoC -> UI)
abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

/// 초기 상태 (아직 아무것도 로드되지 않음)
class TodoInitial extends TodoState {}

/// 로딩 중 상태 (Spinner 표시 등)
class TodoLoading extends TodoState {}

/// 데이터 로드 완료 상태 (메인 상태)
class TodoLoaded extends TodoState {
  final List<Todo> todos;
  final String activeQuery;
  final SortOption activeSort;
  final List<String> activeTagIds;

  const TodoLoaded({
    required this.todos,
    this.activeQuery = '',
    this.activeSort = SortOption.createdDesc,
    this.activeTagIds = const [],
  });

  @override
  List<Object?> get props => [todos, activeQuery, activeSort, activeTagIds];
}

/// 에러 발생 상태 (SnackBar 표시 등)
class TodoError extends TodoState {
  final String message;
  final List<Todo>? todos; // 에러 발생 시에도 기존 데이터를 유지하기 위함

  const TodoError(this.message, {this.todos});

  @override
  List<Object?> get props => [message, todos];
}
