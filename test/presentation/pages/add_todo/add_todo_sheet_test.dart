import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/presentation/pages/add_todo/add_todo_sheet.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_bloc.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_event.dart';
import 'package:ding_dong/presentation/blocs/todo/todo_state.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_bloc.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_state.dart';

import 'package:google_fonts/google_fonts.dart';

class MockTodoBloc extends Mock implements TodoBloc {}

class MockTagBloc extends Mock implements TagBloc {}

void main() {
  late MockTodoBloc mockTodoBloc;
  late MockTagBloc mockTagBloc;

  setUpAll(() {
    // 테스트 환경에서 Google Fonts 다운로드 차단 (400 Error 방지)
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    mockTodoBloc = MockTodoBloc();
    mockTagBloc = MockTagBloc();

    // BLoC 초기 상태 설정 활성화
    when(() => mockTodoBloc.state).thenReturn(TodoInitial());
    when(() => mockTodoBloc.stream).thenAnswer((_) => const Stream.empty());

    // Default tag state
    when(() => mockTagBloc.state).thenReturn(const TagLoaded([]));
    when(
      () => mockTagBloc.stream,
    ).thenAnswer((_) => Stream.value(const TagLoaded([])));
  });

  testWidgets('AddTodoSheet shows SnackBar if title is empty on submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<TodoBloc>.value(value: mockTodoBloc),
              BlocProvider<TagBloc>.value(value: mockTagBloc),
            ],
            child: const AddTodoSheet(),
          ),
        ),
      ),
    );

    // 저장 버튼 클릭 (추가하기)
    await tester.tap(find.text('추가하기'));
    await tester.pump(); // SnackBar 애니메이션 대기

    expect(find.text('제목을 입력해주세요 ✍️'), findsOneWidget);
  });

  testWidgets('AddTodoSheet enters text and submits', (
    WidgetTester tester,
  ) async {
    registerFallbackValue(FakeTodoEvent());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<TodoBloc>.value(value: mockTodoBloc),
              BlocProvider<TagBloc>.value(value: mockTagBloc),
            ],
            child: const AddTodoSheet(),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'New Task');
    await tester.tap(find.text('추가하기'));

    verify(() => mockTodoBloc.add(any(that: isA<AddTodo>()))).called(1);
  });
}

class FakeTodoEvent extends Fake implements TodoEvent {}
