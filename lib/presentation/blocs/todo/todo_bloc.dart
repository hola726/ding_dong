import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../../core/utils/notification_id_helper.dart';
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

  // 내부 캐시 및 필터 상태
  List<Todo> _allTodos = [];
  String _currentQuery = '';
  SortOption _currentSort = SortOption.createdDesc;
  List<String> _currentTagIds = [];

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
    on<AddTodo>(_onAddTodo, transformer: sequential());
    on<UpdateTodo>(_onUpdateTodo, transformer: sequential());
    on<DeleteTodo>(_onDeleteTodo, transformer: sequential());
    on<ReshowNotification>(_onReshowNotification);
    on<SnoozeTodo>(_onSnoozeTodo, transformer: sequential());
    on<TodosUpdated>(_onTodosUpdated);
    on<UpdateFilter>(
      _onUpdateFilter,
      transformer: (events, mapper) {
        return events
            .debounceTime(const Duration(milliseconds: 300))
            .switchMap(mapper);
      },
    );
  }

  // ... (기존 핸들러들과 동일, 생략된 부분은 유지)

  /// 1. 초기 로드 및 스트림 구동
  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    await _todosSubscription?.cancel();
    _todosSubscription = _getTodoStream().listen(
      (todos) => add(TodosUpdated(todos)),
      onError: (error) {
        final currentState = state;
        if (currentState is TodoLoaded) {
          emit(TodoError(error.toString(), todos: currentState.todos));
        } else {
          emit(TodoError(error.toString()));
        }
      },
    );
  }

  /// 2. 스트림 업데이트 처리
  void _onTodosUpdated(TodosUpdated event, Emitter<TodoState> emit) {
    _allTodos = event.todos; // 캐시 업데이트

    // 앱 뱃지 업데이트 (마감기한 지난 미완료 할 일 개수)
    final overdueCount = _allTodos.where((t) {
      if (t.isCompleted) return false;
      if (t.dueDate == null) return false;
      return t.dueDate!.isBefore(DateTime.now());
    }).length;
    _notificationService.updateBadgeCount(overdueCount);

    _applyFilterAndSort(emit);
  }

  /// 8. 필터/정렬 변경 처리
  void _onUpdateFilter(UpdateFilter event, Emitter<TodoState> emit) {
    if (event.searchQuery != null) _currentQuery = event.searchQuery!;
    if (event.sortOption != null) _currentSort = event.sortOption!;
    if (event.filterTagIds != null) _currentTagIds = event.filterTagIds!;
    _applyFilterAndSort(emit);
  }

  /// 내부 로직: 필터 및 정렬 적용 후 Emit
  void _applyFilterAndSort(Emitter<TodoState> emit) {
    List<Todo> filtered = _allTodos;

    // 1. 검색 (제목 or 메모)
    if (_currentQuery.isNotEmpty) {
      final query = _currentQuery.toLowerCase();
      filtered = filtered.where((todo) {
        return todo.title.toLowerCase().contains(query) ||
            (todo.memo?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // 2. 태그 필터링
    if (_currentTagIds.isNotEmpty) {
      filtered = filtered.where((todo) {
        return todo.tagIds.any((id) => _currentTagIds.contains(id));
      }).toList();
    }

    // 3. 정렬
    filtered.sort((a, b) {
      switch (_currentSort) {
        case SortOption.createdDesc:
          return b.createdAt.compareTo(a.createdAt);
        case SortOption.dueDateAsc:
          // 마감일 없는 것은 뒤로? or 앞으로? -> 보통 뒤로.
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        case SortOption.titleAsc:
          return a.title.compareTo(b.title);
      }
    });

    emit(
      TodoLoaded(
        todos: filtered,
        activeQuery: _currentQuery,
        activeSort: _currentSort,
        activeTagIds: _currentTagIds,
      ),
    );
  }

  // ... (나머지 핸들러: _onAddTodo, _onUpdateTodo 등 -> 기존 코드 유지)
  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    try {
      await _saveTodo(event.todo);
    } catch (e) {
      final currentState = state;
      if (currentState is TodoLoaded) {
        emit(
          TodoError(
            "Failed to add todo: ${e.toString()}",
            todos: currentState.todos,
          ),
        );
      } else {
        emit(TodoError("Failed to add todo: ${e.toString()}"));
      }
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    // 즉각적인 UI 반응을 위해 상태 선반영
    final currentState = state;
    if (currentState is TodoLoaded) {
      final updatedTodos = currentState.todos
          .map((t) => t.id == event.todo.id ? event.todo : t)
          .toList();
      emit(
        TodoLoaded(
          todos: updatedTodos,
          activeQuery: currentState.activeQuery,
          activeSort: currentState.activeSort,
          activeTagIds: currentState.activeTagIds,
        ),
      );
    }

    try {
      if (event.todo.isCompleted &&
          (event.todo.recurrenceRule?.isNotEmpty ?? false)) {
        await _completeTodo(event.todo);
      } else {
        await _saveTodo(event.todo);
      }
    } catch (e) {
      final currentState = state;
      if (currentState is TodoLoaded) {
        emit(
          TodoError(
            "Failed to update todo: ${e.toString()}",
            todos: currentState.todos,
          ),
        );
      } else {
        emit(TodoError("Failed to update todo: ${e.toString()}"));
      }
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    try {
      await _deleteTodo(event.id);
      // 2. 알림 취소 (모든 종류의 알림 취소)
      await _notificationService.cancelNotification(
        NotificationIdHelper.getBaseId(event.id),
      );
      await _notificationService.cancelNotification(
        NotificationIdHelper.getReshowId(event.id),
      );
      await _notificationService.cancelNotification(
        NotificationIdHelper.getSnoozeId(event.id),
      );
    } catch (e) {
      emit(TodoError("Failed to delete todo: ${e.toString()}"));
    }
  }

  Future<void> _onReshowNotification(
    ReshowNotification event,
    Emitter<TodoState> emit,
  ) async {
    try {
      // NotificationIdHelper를 사용하여 다시 알림 ID를 생성
      final reshowId = NotificationIdHelper.getReshowId(event.todo.id);
      await _notificationService.showNotification(
        id: reshowId,
        title: '🔔 다시 알림',
        body: event.todo.title,
        payload: event.todo.id,
      );
    } catch (e) {
      emit(TodoError("Failed to reshow notification: ${e.toString()}"));
    }
  }

  Future<void> _onSnoozeTodo(SnoozeTodo event, Emitter<TodoState> emit) async {
    try {
      final newRemindAt = DateTime.now().add(event.duration);
      final updatedTodo = event.todo.copyWith(remindAt: newRemindAt);
      await _saveTodo(updatedTodo);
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

class TodosUpdated extends TodoEvent {
  final List<Todo> todos;
  const TodosUpdated(this.todos);
  @override
  List<Object?> get props => [todos];
}
