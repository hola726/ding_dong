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
                return TodoItemTile(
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
