import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../blocs/todo/todo_bloc.dart';
import '../../../blocs/todo/todo_event.dart';
import '../../../blocs/todo/todo_state.dart';
import '../../widgets/todo_item_tile.dart';
import '../add_todo/add_todo_sheet.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // DI(sl)를 통해 TodoBloc 인스턴스를 생성하여 주입
    return BlocProvider(
      create: (_) => sl<TodoBloc>()..add(LoadTodos()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('딩동 (DingDong)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: 검색 기능 구현
            },
          ),
        ],
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodoLoaded) {
            if (state.todos.isEmpty) {
              return const Center(child: Text('할 일이 없습니다. 푹 쉬세요! 🌿'));
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: state.todos.length,
              separatorBuilder: (context, index) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final todo = state.todos[index];
                return Dismissible(
                  key: Key(todo.id), // 고유 Key 필수
                  // 오른쪽으로 밀기: 다시 알림 (StartToEnd)
                  // 왼쪽으로 밀기: 삭제 (EndToStart)
                  background: Container(
                    padding: const EdgeInsets.only(left: 20),
                    alignment: Alignment.centerLeft,
                    color: Colors.blueAccent,
                    child: const Icon(
                      Icons.notifications_active,
                      color: Colors.white,
                    ),
                  ),
                  secondaryBackground: Container(
                    padding: const EdgeInsets.only(right: 20),
                    alignment: Alignment.centerRight,
                    color: Colors.redAccent,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      // 오른쪽으로 밀기: 다시 알림 (Notification Reshow)
                      context.read<TodoBloc>().add(ReshowNotification(todo));

                      // 스낵바 피드백
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("'${todo.title}' 알림을 다시 보냈습니다 🔔"),
                          duration: const Duration(seconds: 1),
                        ),
                      );

                      // 리스트에서 제거하지 않음 (false 반환)
                      return false;
                    } else if (direction == DismissDirection.endToStart) {
                      // 왼쪽으로 밀기: 삭제
                      return true; // onDismissed 호출됨
                    }
                    return false;
                  },
                  onDismissed: (direction) {
                    if (direction == DismissDirection.endToStart) {
                      // 실제 삭제 이벤트 발송
                      context.read<TodoBloc>().add(DeleteTodo(todo.id));

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("할 일이 삭제되었습니다 🗑️")),
                      );
                    }
                  },
                  child: TodoItemTile(
                    todo: todo,
                    onCompletedChanged: (value) {
                      if (value == null) return;
                      // BLoC에 완료 상태 변경 이벤트 전달
                      final updatedTodo = todo.copyWith(isCompleted: value);
                      context.read<TodoBloc>().add(UpdateTodo(updatedTodo));
                    },
                    onTap: () {
                      // TODO: 상세 화면 또는 수정 화면 이동
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('클릭: ${todo.title}')),
                      );
                    },
                  ),
                );
              },
            );
          } else if (state is TodoError) {
            return Center(child: Text('에러 발생: ${state.message}'));
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, // 전체 화면 높이 사용 가능하게
            backgroundColor: Colors.transparent, // 배경 투명 (AddTodoSheet에서 처리)
            builder: (context) => const AddTodoSheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
