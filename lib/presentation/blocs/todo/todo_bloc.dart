import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/notification_service.dart';
import '../../../domain/usecases/todo_usecases.dart';
import 'todo_event.dart';
import 'todo_state.dart';

/// Todo 관리 BLoC
///
/// 화면의 이벤트([TodoEvent])를 받아 UseCase를 호출하고,
/// 결과에 따라 상태([TodoState])를 방출합니다.
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  // 필요한 UseCase들을 주입받습니다.
  final GetTodoStreamUseCase _getTodoStream;
  final SaveTodoUseCase _saveTodo;
  final DeleteTodoUseCase _deleteTodo;

  final NotificationService _notificationService;

  // Stream 구독을 관리하기 위한 Subscription
  StreamSubscription? _todosSubscription;

  TodoBloc({
    required GetTodoStreamUseCase getTodoStream,
    required SaveTodoUseCase saveTodo,
    required DeleteTodoUseCase deleteTodo,
    required NotificationService notificationService,
  }) : _getTodoStream = getTodoStream,
       _saveTodo = saveTodo,
       _deleteTodo = deleteTodo,
       _notificationService = notificationService,
       super(TodoInitial()) {
    // 이벤트 핸들러 등록
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<DeleteTodo>(_onDeleteTodo);
    on<ReshowNotification>(_onReshowNotification);
    on<SnoozeTodo>(_onSnoozeTodo);
    on<TodosUpdated>(_onTodosUpdated); // 내부 전용 이벤트 (Stream 리스너)
  }

  /// 1. 초기 로드 및 스트림 구동
  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoading());

    // 기존 구독이 있다면 취소 (중복 방지)
    await _todosSubscription?.cancel();

    // UseCase에서 Stream을 받아 구독 시작
    _todosSubscription = _getTodoStream().listen(
      (todos) => add(TodosUpdated(todos)), // 데이터가 올 때마다 내부 이벤트 발생
      onError: (error) => emit(TodoError(error.toString())),
    );
  }

  /// 2. 스트림 업데이트 처리 (내부 로직)
  void _onTodosUpdated(TodosUpdated event, Emitter<TodoState> emit) {
    emit(TodoLoaded(todos: event.todos));
  }

  /// 3. 추가
  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    try {
      await _saveTodo(event.todo);
      // 성공 시 별도 상태 변경 불필요 (Stream이 자동으로 업데이트됨)
    } catch (e) {
      emit(TodoError("Failed to add todo: ${e.toString()}"));
    }
  }

  /// 4. 수정
  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    try {
      await _saveTodo(event.todo);
    } catch (e) {
      emit(TodoError("Failed to update todo: ${e.toString()}"));
    }
  }

  /// 5. 삭제
  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    try {
      await _deleteTodo(event.id);
    } catch (e) {
      emit(TodoError("Failed to delete todo: ${e.toString()}"));
    }
  }

  /// 6. 다시 알림 (즉시 발송)
  Future<void> _onReshowNotification(
    ReshowNotification event,
    Emitter<TodoState> emit,
  ) async {
    try {
      // 즉시 알림 발송
      await _notificationService.showNotification(
        id: event.todo.id.hashCode,
        title: '🔔 다시 알림',
        body: event.todo.title,
        payload: event.todo.id,
      );
    } catch (e) {
      emit(TodoError("Failed to reshow notification: ${e.toString()}"));
    }
  }

  /// 7. 미루기 (Snooze)
  Future<void> _onSnoozeTodo(SnoozeTodo event, Emitter<TodoState> emit) async {
    try {
      final newRemindAt = DateTime.now().add(event.duration);
      final updatedTodo = event.todo.copyWith(remindAt: newRemindAt);

      // 저장 (SaveTodoUseCase 내부에서 자동으로 scheduleNotification 호출됨)
      await _saveTodo(updatedTodo);

      // 스낵바 등을 위해 에러가 아니면 별도 state emit 안 함 (Stream 업데이트)
    } catch (e) {
      emit(TodoError("Failed to snooze todo: ${e.toString()}"));
    }
  }

  @override
  Future<void> close() {
    _todosSubscription?.cancel();
    return super.close();
  }
}

/// (내부용) 스트림에서 새로운 데이터가 왔음을 알리는 이벤트
class TodosUpdated extends TodoEvent {
  final List<Todo> todos;

  const TodosUpdated(this.todos);

  @override
  List<Object?> get props => [todos];
}
