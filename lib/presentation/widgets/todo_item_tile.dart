import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/todo.dart';
import '../../../core/theme/app_theme.dart';

/// 할 일 목록 아이템 위젯 (Custom Tile)
///
/// 기획서의 디자인 스펙을 반영하여 커스텀 구현한 타일입니다.
/// - 체크박스: 커스텀 원형 체크박스
/// - 제목: 완료 시 취소선 및 흐린 색상 처리
/// - 메타 정보: 태그 점(Dot), 시간, 서브태스크 진행도 표시
class TodoItemTile extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?> onCompletedChanged; // 체크박스 토글 콜백
  final VoidCallback onTap; // 타일 탭 콜백

  const TodoItemTile({
    super.key,
    required this.todo,
    required this.onCompletedChanged,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 텍스트 스타일: 완료 여부에 따라 달라짐
    final textStyle = todo.isCompleted
        ? Theme.of(context).textTheme.bodyLarge?.copyWith(
            decoration: TextDecoration.lineThrough,
            color: AppTheme.textInk.withOpacity(0.5),
          )
        : Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center, // 세로 중앙 정렬
            children: [
              // 1. 커스텀 체크박스 (왼쪽)
              Transform.scale(
                scale: 1.2,
                child: Checkbox(
                  value: todo.isCompleted,
                  onChanged: onCompletedChanged,
                  activeColor: AppTheme.checkSuccess,
                  shape: const CircleBorder(),
                ),
              ),
              const SizedBox(width: 12),

              // 2. 중앙 내용 (제목 + 메타 정보)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 제목
                    Text(
                      todo.title,
                      style: textStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // 메타 정보 Row (시간, 태그, 서브태스크 등)
                    Row(
                      children: [
                        // 시간 표시 (DueDate가 있을 때만)
                        if (todo.dueDate != null) ...[
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: AppTheme.textInk.withOpacity(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('HH:mm').format(todo.dueDate!),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.textInk.withOpacity(0.6),
                                ),
                          ),
                          const SizedBox(width: 8),
                        ],

                        // 서브태스크 진행도 (있을 때만)
                        if (todo.subtasks.isNotEmpty) ...[
                          Icon(
                            Icons.checklist_rounded,
                            size: 14,
                            color: AppTheme.textInk.withOpacity(0.6),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${todo.subtasks.where((s) => s.isCompleted).length}/${todo.subtasks.length}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.textInk.withOpacity(0.6),
                                ),
                          ),
                          const SizedBox(width: 8),
                        ],

                        // 태그 점 (Tag Dots)
                        if (todo.tagIds.isNotEmpty) ...[
                          // 임시로 색상 하드코딩 (실제로는 Tag Repository에서 조회 필요하지만, UI 데모용)
                          // TODO: Tag Entity 조회 로직 연동 필요
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryGreen, // 태그 색상 예시
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
