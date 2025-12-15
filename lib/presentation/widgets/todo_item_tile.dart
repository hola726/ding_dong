import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/todo.dart'; // Todo Entity
import '../../../domain/entities/tag.dart'; // Tag Entity
import '../../../core/theme/app_theme.dart'; // AppTheme

/// 할 일 목록 아이템 위젯 (Custom Tile)
///
/// 기획서의 디자인 스펙을 반영하여 커스텀 구현한 타일입니다.
/// - 체크박스: 커스텀 원형 체크박스
/// - 제목: 완료 시 취소선 및 흐린 색상 처리
/// - 메타 정보: 태그 점(Dot), 시간, 서브태스크 진행도 표시
class TodoItemTile extends StatelessWidget {
  final Todo todo;
  final List<Tag> tags; // 해당 할 일과 연관된 태그 목록
  final ValueChanged<bool?> onCompletedChanged; // 체크박스 토글 콜백
  final VoidCallback onTap; // 타일 탭 콜백
  final VoidCallback? onLongPress; // 타일 길게 누르기 콜백 (Snooze)

  const TodoItemTile({
    super.key,
    required this.todo,
    this.tags = const [], // 기본값 빈 리스트 (선택 항목으로 둠)
    required this.onCompletedChanged,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    // 텍스트 스타일: 완료 여부에 따라 달라짐
    final textStyle = todo.isCompleted
        ? Theme.of(context).textTheme.bodyLarge?.copyWith(
            decoration: TextDecoration.lineThrough,
            color: AppTheme.textInk.withValues(alpha: 0.5),
          )
        : Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 0,
        vertical: 0,
      ), // Dismissible 안에서 사용할 때 margin 조정 권장
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(20), // 조금 더 둥글게
        boxShadow: [
          BoxShadow(
            color: AppTheme.textInk.withValues(alpha: 0.04), // 그림자 농도 연하게
            offset: const Offset(0, 8), // 아래로 더 내려서 부드럽게
            blurRadius: 24, // 블러 확 키움
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(20),
          highlightColor: AppTheme.primaryGreen.withValues(alpha: 0.05),
          splashColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 커스텀 체크박스 (왼쪽)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Transform.scale(
                    scale: 1.2, // 체크박스 크기 약간 키움
                    child: Checkbox(
                      value: todo.isCompleted,
                      onChanged: onCompletedChanged,
                      activeColor: AppTheme.checkSuccess,
                      checkColor: Colors.white,
                      shape: const CircleBorder(),
                      side: BorderSide(
                        color: AppTheme.textInk.withValues(alpha: 0.2),
                        width: 1.2, // 테두리 얇게
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // 2. 중앙 내용 (제목 + 메타 정보)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 제목
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: textStyle!, // build 메서드의 textStyle 사용
                        child: Text(
                          todo.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // 메모가 있으면 표시
                      if (todo.memo != null &&
                          todo.memo!.isNotEmpty &&
                          !todo.isCompleted) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.memo!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppTheme.textInk.withValues(alpha: 0.5),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      const SizedBox(height: 8),

                      // 메타 정보 Row (시간, 태그, 서브태스크 등)
                      Row(
                        children: [
                          // 시간 표시 (DueDate가 있을 때만)
                          if (todo.dueDate != null) ...[
                            Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: AppTheme.textInk.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('HH:mm').format(todo.dueDate!),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textInk.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                            ),
                            const SizedBox(width: 8),
                          ],

                          // 반복 일정 표시
                          if (todo.recurrenceRule != null &&
                              todo.recurrenceRule!.isNotEmpty) ...[
                            Icon(
                              Icons.repeat_rounded,
                              size: 14,
                              color: AppTheme.textInk.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 4),
                            // 반복 주기를 텍스트로 보여주면 좋겠지만, 일단 아이콘만 표시하거나 간단 텍스트
                            // Text(
                            //   '반복', // 공간이 좁으므로 아이콘만 있는게 깔끔할 수 있음
                            //   style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            //         color: AppTheme.textInk.withValues(alpha: 0.6),
                            //       ),
                            // ),
                            const SizedBox(width: 8),
                          ],

                          // 서브태스크 진행도 (있을 때만)
                          if (todo.subtasks.isNotEmpty) ...[
                            Icon(
                              Icons.checklist_rounded,
                              size: 14,
                              color: AppTheme.textInk.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${todo.subtasks.where((s) => s.isCompleted).length}/${todo.subtasks.length}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textInk.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                            ),
                            const SizedBox(width: 8),
                          ],

                          // 위치 정보 표시
                          if (todo.location != null) ...[
                            Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: AppTheme.primaryGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              todo.location!.address ?? '위치',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(width: 8),
                          ],

                          // 태그 점 (Tag Dots)
                          if (tags.isNotEmpty) ...[
                            Row(
                              children: tags.map((tag) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 4),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Color(
                                      int.parse(
                                            tag.colorHex.replaceFirst('#', ''),
                                            radix: 16,
                                          ) +
                                          0xFF000000,
                                    ), // Simple hex parsing
                                    shape: BoxShape.circle,
                                  ),
                                );
                              }).toList(),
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
      ),
    );
  }
}
