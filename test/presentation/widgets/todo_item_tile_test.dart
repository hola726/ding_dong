import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ding_dong/domain/entities/todo.dart';
import 'package:ding_dong/presentation/widgets/todo_item_tile.dart';

void main() {
  final tTodo = Todo(
    id: '1',
    title: 'Test Tile',
    isCompleted: false,
    createdAt: DateTime.now(),
  );

  testWidgets('TodoItemTile displays title and checkbox', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoItemTile(
            todo: tTodo,
            onCompletedChanged: (_) {},
            onTap: () {},
            onLongPress: () {},
          ),
        ),
      ),
    );

    expect(find.text('Test Tile'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
  });

  testWidgets('Completed todo should have strikethrough text style', (
    WidgetTester tester,
  ) async {
    final completedTodo = tTodo.copyWith(isCompleted: true);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoItemTile(
            todo: completedTodo,
            onCompletedChanged: (_) {},
            onTap: () {},
          ),
        ),
      ),
    );

    // AnimatedDefaultTextStyle 애니메이션 완료 대기
    await tester.pumpAndSettle();

    // Text 위젯이 아닌, 실제 렌더링된 텍스트의 스타일을 확인
    final textFinder = find.text('Test Tile');
    expect(textFinder, findsOneWidget);

    final RenderParagraph paragraph = tester.renderObject(textFinder);
    expect(paragraph.text.style?.decoration, TextDecoration.lineThrough);
  });
}
