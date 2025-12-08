import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../blocs/todo/todo_bloc.dart';
import '../../../blocs/todo/todo_event.dart';
import '../../../blocs/todo/todo_state.dart';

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
            return ListView.builder(
              itemCount: state.todos.length,
              itemBuilder: (context, index) {
                final todo = state.todos[index];
                return ListTile(
                  title: Text(todo.title),
                  subtitle: todo.memo != null ? Text(todo.memo!) : null,
                  trailing: Checkbox(
                    value: todo.isCompleted,
                    onChanged: (value) {
                      // TODO: 완료 처리 로직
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
          // TODO: 할 일 추가 모달 표시
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
