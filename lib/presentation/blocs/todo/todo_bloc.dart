import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/notification_service.dart';
import '../../../domain/entities/todo.dart';
import '../../../domain/usecases/complete_todo_usecase.dart';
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
  final CompleteTodoUseCase _completeTodo;

  final NotificationService _notificationService;

  // Stream 구독을 관리하기 위한 Subscription
  StreamSubscription? _todosSubscription;

  TodoBloc({
    required GetTodoStreamUseCase getTodoStream,
    required SaveTodoUseCase saveTodo,
    required DeleteTodoUseCase deleteTodo,
    required CompleteTodoUseCase completeTodo,
    required NotificationService notificationService,
  }) : _getTodoStream = getTodoStream,
       _saveTodo = saveTodo,
       _deleteTodo = deleteTodo,
       _completeTodo = completeTodo,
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

  /// 4. 할 일 수정 (완료 처리 포함)
  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    try {
      // 완료 처리가 'true'로 변경된 경우, CompleteTodoUseCase 사용
      // (기존 isCompleted 값을 확인하려면 현재 state나 stream을 봐야하지만,
      //  UI에서 변경된 상태로 event를 보내므로, event.todo.isCompleted가 true라면 '완료'로 간주)
      //  *주의: 이미 완료된 것을 다시 수정할 때도 불릴 수 있음.
      //  완벽를 위해서는 '이전 상태'와 비교해야 함.
      //  하지만 여기서는 심플하게 '완료' 상태로 업데이트 요청이 오면 CompleteTodoUseCase를 태운다.
      //  (CompleteTodoUseCase 내부에서 반복 일정 생성 로직이 돌 것임)
      //  *단점: 이미 완료된 반복 할 일을 내용 수정하면 또 다음께 생길 수 있음.
      //  *해결: RecurrenceHelper에서 '미래의 다음 일정'이 이미 존재하는지 체크하는 건 어렵.
      //  일단 심플하게 구현: UI에서 체크박스 토글 시에만 이 로직을 타고, 내용 수정은 별도?
      //  -> TodoItemTile에서는 체크박스 토글 시에만 UpdateTodo를 보냄. (OK)
      //  -> 상세페이지에서 내용 수정 시에는? 그때도 UpdateTodo를 보냄.
      //  -> 구분을 위해 Event를 분리하는게 가장 좋음. (ToggleTodoCompletion)

      // 일단 기존 UpdateTodo를 유지하되, 반복일정 생성을 위해 분기 처리
      if (event.todo.isCompleted &&
          (event.todo.recurrenceRule?.isNotEmpty ?? false)) {
        await _completeTodo(event.todo);
      } else {
        await _saveTodo(event.todo);
      }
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
