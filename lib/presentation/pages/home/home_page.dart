import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/services/notification_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../blocs/todo/todo_bloc.dart';
import '../../blocs/todo/todo_event.dart';
import '../../blocs/todo/todo_state.dart';
import '../../blocs/tag/tag_bloc.dart'; // Import TagBloc
import '../../blocs/tag/tag_event.dart';
import '../../blocs/tag/tag_state.dart';
import '../../../domain/entities/todo.dart';
import '../../../domain/entities/tag.dart'; // Import Tag Entity
import '../../../../core/theme/app_theme.dart';
import '../../widgets/todo_item_tile.dart';
import '../add_todo/add_todo_sheet.dart';
import '../tags/tag_management_sheet.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // DI(sl)를 통해 TodoBloc 및 TagBloc 인스턴스를 생성하여 주입
    // MultiBlocProvider를 사용하여 여러 BLoC을 동시에 제공
    return MultiBlocProvider(
      providers: [
        BlocProvider<TodoBloc>(create: (_) => sl<TodoBloc>()..add(LoadTodos())),
        BlocProvider<TagBloc>(create: (_) => sl<TagBloc>()..add(LoadTags())),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> with WidgetsBindingObserver {
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 1. 알림 권한 요청
    _requestPermissions();
    // 2. 알림 탭 리스너 등록
    _setupNotificationListener();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // 앱 복귀 시 타임존 및 권한 재확인
      sl<NotificationService>().refreshTimezone();
    }
  }

  Future<void> _requestPermissions() async {
    // 빌드 후 실행 보장
    await Future.delayed(Duration.zero);
    await sl<NotificationService>().requestPermissions();
    _checkColdStart();
  }

  Future<void> _checkColdStart() async {
    final payload = await sl<NotificationService>().getAppLaunchPayload();
    if (payload != null && mounted) {
      debugPrint('Cold start with payload: $payload');
      // 약간의 딜레이를 주어 BLoC이 로드된 후 실행
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateToTodo(payload);
    }
  }

  void _navigateToTodo(String todoId) async {
    // 데이터 로드될 때까지 최대 3초 대기 (Retry logic)
    int retryCount = 0;
    while (retryCount < 6) {
      if (!mounted) return;
      final state = context.read<TodoBloc>().state;
      if (state is TodoLoaded) {
        try {
          final todo = state.todos.firstWhere((t) => t.id == todoId);
          if (!mounted) return;
          final todoBloc = context.read<TodoBloc>();
          final tagBloc = context.read<TagBloc>();

          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: todoBloc),
                BlocProvider.value(value: tagBloc),
              ],
              child: AddTodoSheet(todo: todo),
            ),
          );
          return;
        } catch (e) {
          debugPrint('Todo not found yet, retrying... ($todoId)');
        }
      }
      await Future.delayed(const Duration(milliseconds: 500));
      retryCount++;
    }
    debugPrint('Failed to navigate to Todo after retries: $todoId');
  }

  void _setupNotificationListener() {
    _subscription = sl<NotificationService>().onNotificationClick.listen((
      payload,
    ) {
      if (payload != null && mounted) {
        if (payload.startsWith('reshow:')) {
          final todoId = payload.replaceFirst('reshow:', '');
          _handleReshowNotification(todoId);
        } else if (payload.startsWith('snooze_5min:')) {
          final todoId = payload.replaceFirst('snooze_5min:', '');
          _handleSnoozeNotification(todoId);
        } else {
          _navigateToTodo(payload);
        }
      }
    });
  }

  void _handleReshowNotification(String todoId) async {
    final state = context.read<TodoBloc>().state;
    if (state is TodoLoaded) {
      try {
        final todo = state.todos.firstWhere((t) => t.id == todoId);
        context.read<TodoBloc>().add(ReshowNotification(todo));
      } catch (e) {
        debugPrint('Failed to reshow notification: Todo not found ($todoId)');
      }
    }
  }

  void _handleSnoozeNotification(String todoId) async {
    final state = context.read<TodoBloc>().state;
    if (state is TodoLoaded) {
      try {
        final todo = state.todos.firstWhere((t) => t.id == todoId);
        context.read<TodoBloc>().add(
          SnoozeTodo(todo, const Duration(minutes: 5)),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("'${todo.title}' 알림을 5분 뒤로 미뤘습니다 💤"),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        debugPrint('Failed to snooze notification: Todo not found ($todoId)');
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold Background Color from Theme
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. Custom Header (Greeting & Date)
            const _HomeHeader(),

            // 1.5 Filter Bar (Search & Sort)
            const _FilterBar(),

            // 1.6 Tag Filter Bar (Horizontally scrollable tags)
            const _TagFilterBar(),

            // 2. Todo List Area
            Expanded(
              child: BlocBuilder<TodoBloc, TodoState>(
                builder: (context, state) {
                  if (state is TodoLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is TodoLoaded) {
                    return BlocBuilder<TagBloc, TagState>(
                      builder: (context, tagState) {
                        final allTags = (tagState is TagLoaded)
                            ? tagState.tags
                            : <Tag>[];

                        if (state.todos.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.spa_rounded,
                                    size: 48,
                                    color: AppTheme.primaryGreen.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  '할 일이 없습니다.\n따뜻한 차 한 잔 어때요? 🍵',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppTheme.textInk.withValues(
                                      alpha: 0.6,
                                    ),
                                    height: 1.6,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount: state.todos.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final todo = state.todos[index];
                            final todoTags = allTags
                                .where((tag) => todo.tagIds.contains(tag.id))
                                .toList();

                            return Dismissible(
                              key: Key(todo.id),
                              direction: DismissDirection.horizontal,
                              background: Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryGreen,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.only(left: 24),
                                alignment: Alignment.centerLeft,
                                child: const Icon(
                                  Icons.notifications_active,
                                  color: Colors.white,
                                ),
                              ),
                              secondaryBackground: Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.warningRose,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.only(right: 24),
                                alignment: Alignment.centerRight,
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              confirmDismiss: (direction) async {
                                if (direction == DismissDirection.startToEnd) {
                                  context.read<TodoBloc>().add(
                                    ReshowNotification(todo),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "'${todo.title}' 알림을 다시 보냈습니다 🔔",
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 1),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                  return false;
                                } else if (direction ==
                                    DismissDirection.endToStart) {
                                  return true;
                                }
                                return false;
                              },
                              onDismissed: (direction) {
                                if (direction == DismissDirection.endToStart) {
                                  context.read<TodoBloc>().add(
                                    DeleteTodo(todo.id),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text("할 일이 삭제되었습니다 🍂"),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: TodoItemTile(
                                todo: todo,
                                tags: todoTags,
                                onCompletedChanged: (value) async {
                                  if (value == null) return;
                                  // 시각적 피드백(취소선 등)을 위해 약간의 지연을 줌
                                  // 시각적 피드백(취소선 등)을 위해 약간의 지연을 줌
                                  if (value == true) {
                                    await Future.delayed(
                                      const Duration(milliseconds: 150),
                                    );
                                  }
                                  if (!mounted) return;
                                  final updatedTodo = todo.copyWith(
                                    isCompleted: value,
                                  );
                                  context.read<TodoBloc>().add(
                                    UpdateTodo(updatedTodo),
                                  );
                                },
                                onTap: () {
                                  final todoBloc = context.read<TodoBloc>();
                                  final tagBloc = context.read<TagBloc>();
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => MultiBlocProvider(
                                      providers: [
                                        BlocProvider.value(value: todoBloc),
                                        BlocProvider.value(value: tagBloc),
                                      ],
                                      child: AddTodoSheet(todo: todo),
                                    ),
                                  );
                                },
                                onLongPress: () {
                                  _showSnoozeSheet(context, todo);
                                },
                              ),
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
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final todoBloc = context.read<TodoBloc>();
          final tagBloc = context.read<TagBloc>();
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: todoBloc),
                BlocProvider.value(value: tagBloc),
              ],
              child: const AddTodoSheet(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showSnoozeSheet(BuildContext context, Todo todo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  '알림 미루기 💤',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textInk,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.timer_10,
                  color: AppTheme.primaryGreen,
                ),
                title: const Text('10분 뒤'),
                onTap: () {
                  context.read<TodoBloc>().add(
                    SnoozeTodo(todo, const Duration(minutes: 10)),
                  );
                  Navigator.pop(ctx);
                  _showSnoozeSnackBar(context, '10분');
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer, color: AppTheme.primaryGreen),
                title: const Text('30분 뒤'),
                onTap: () {
                  context.read<TodoBloc>().add(
                    SnoozeTodo(todo, const Duration(minutes: 30)),
                  );
                  Navigator.pop(ctx);
                  _showSnoozeSnackBar(context, '30분');
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.hourglass_bottom,
                  color: AppTheme.primaryGreen,
                ),
                title: const Text('1시간 뒤'),
                onTap: () {
                  context.read<TodoBloc>().add(
                    SnoozeTodo(todo, const Duration(hours: 1)),
                  );
                  Navigator.pop(ctx);
                  _showSnoozeSnackBar(context, '1시간');
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showSnoozeSnackBar(BuildContext context, String time) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("알림을 $time 뒤로 미뤘습니다 🛌"),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    // 간단한 시간대별 인사말
    final hour = DateTime.now().hour;
    String greeting = '안녕하세요';
    if (hour < 12) {
      greeting = '좋은 아침입니다 ☀️';
    } else if (hour < 18) {
      greeting = '활기찬 오후예요 🌿';
    } else {
      greeting = '편안한 저녁 되세요 🌙';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  // bodyLarge 기반으로 커스텀
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                  letterSpacing: -0.5, // 자간 좁혀서 단단하게
                ),
              ),
              const SizedBox(height: 8), // 간격 늘림
              Text(
                '오늘, 어떤 하루를 보내고 계신가요?', // 멘트 변경
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textInk.withValues(alpha: 0.5),
                  fontSize: 15,
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (kIsWeb)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () {
                      sl<NotificationService>().showNotification(
                        id: 999,
                        title: '테스트 알림 🔔',
                        body: '웹 알림이 정상적으로 작동하는지 확인합니다.',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('테스트 알림을 요청했습니다.')),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notification_add_outlined,
                        size: 20,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ),
                ),
              // 추후 프로필 이미지나 설정 버튼 등이 들어갈 수 있음
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => TagManagementSheet(
                      onTagSelected: (_) {}, // 관리 모드이므로 선택 동작 없음
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    size: 20,
                    color: AppTheme.textInk,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Row(
        children: [
          // Search Field
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (value) {
                  context.read<TodoBloc>().add(
                    UpdateFilter(searchQuery: value),
                  );
                },
                decoration: InputDecoration(
                  hintText: '할 일 검색...',
                  hintStyle: TextStyle(
                    color: AppTheme.textInk.withValues(alpha: 0.4),
                    fontSize: 15,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppTheme.textInk.withValues(alpha: 0.4),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Sort Button
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: BlocBuilder<TodoBloc, TodoState>(
              builder: (context, state) {
                SortOption currentSort = SortOption.createdDesc;
                if (state is TodoLoaded) {
                  currentSort = state.activeSort;
                }
                return PopupMenuButton<SortOption>(
                  icon: Icon(
                    Icons.sort_rounded,
                    color: AppTheme.primaryGreen.withValues(alpha: 0.8),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  initialValue: currentSort,
                  onSelected: (option) {
                    context.read<TodoBloc>().add(
                      UpdateFilter(sortOption: option),
                    );
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: SortOption.createdDesc,
                      child: Text('최신순'),
                    ),
                    const PopupMenuItem(
                      value: SortOption.dueDateAsc,
                      child: Text('마감일순'),
                    ),
                    const PopupMenuItem(
                      value: SortOption.titleAsc,
                      child: Text('이름순'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TagFilterBar extends StatelessWidget {
  const _TagFilterBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TagBloc, TagState>(
      builder: (context, tagState) {
        if (tagState is! TagLoaded || tagState.tags.isEmpty) {
          return const SizedBox.shrink();
        }

        return BlocBuilder<TodoBloc, TodoState>(
          builder: (context, todoState) {
            final activeTagIds = (todoState is TodoLoaded)
                ? todoState.activeTagIds
                : <String>[];

            return Container(
              height: 44,
              margin: const EdgeInsets.only(bottom: 16),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: tagState.tags.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tag = tagState.tags[index];
                  final isSelected = activeTagIds.contains(tag.id);

                  return FilterChip(
                    label: Text(
                      tag.name,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textInk,
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      final newIds = List<String>.from(activeTagIds);
                      if (selected) {
                        newIds.add(tag.id);
                      } else {
                        newIds.remove(tag.id);
                      }
                      context.read<TodoBloc>().add(
                        UpdateFilter(filterTagIds: newIds),
                      );
                    },
                    backgroundColor: Colors.white,
                    selectedColor: _hexToColor(tag.colorHex),
                    checkmarkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : Colors.grey[200]!,
                      ),
                    ),
                    elevation: 0,
                    pressElevation: 0,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Color _hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}
