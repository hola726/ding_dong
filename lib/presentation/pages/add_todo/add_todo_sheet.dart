import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/todo.dart';
import '../../blocs/todo/todo_bloc.dart';
import '../../blocs/todo/todo_event.dart';

/// 할 일 추가/수정 시트 (Modal Bottom Sheet)
///
/// [HomePage]의 FAB를 눌렀을 때 나타나는 입력 폼입니다.
/// 제목, 메모, 태그, 날짜 등을 입력받아 [TodoBloc]에 이벤트를 전송합니다.
class AddTodoSheet extends StatefulWidget {
  const AddTodoSheet({super.key});

  @override
  State<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<AddTodoSheet> {
  final _titleController = TextEditingController();
  final _memoController = TextEditingController();
  DateTime? _selectedDate;
  // TODO: 태그 선택 로직 구현 필요 (일단 하드코딩된 태그 ID 사용)
  final List<String> _selectedTagIds = [];

  @override
  void dispose() {
    _titleController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final newTodo = Todo(
      id: const Uuid().v4(),
      title: title,
      memo: _memoController.text.trim().isEmpty
          ? null
          : _memoController.text.trim(),
      isCompleted: false,
      createdAt: DateTime.now(),
      dueDate: _selectedDate,
      tagIds: _selectedTagIds,
      subtasks: const [], // TODO: 서브태스크 입력 UI 추가
    );

    // BLoC에 추가 이벤트 전송
    context.read<TodoBloc>().add(AddTodo(newTodo));

    // 시트 닫기
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: AppTheme.lightTheme.copyWith(
            colorScheme: AppTheme.lightTheme.colorScheme.copyWith(
              primary: AppTheme.primaryGreen,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // 시간 선택도 추가로 가능하지만 일단 날짜만
      setState(() {
        // 시간은 현재 시간으로 설정하거나 마감일 설정을 위해 23:59 등으로 설정 가능
        // 여기서는 날짜의 12:00 PM으로 설정
        _selectedDate = DateTime(picked.year, picked.month, picked.day, 12, 0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 키보드가 올라왔을 때 패딩 처리
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding + 24),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // 내용물 크기만큼만 차지
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 상단 핸들 바 (Drag Handle)
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 제목 입력
          TextField(
            controller: _titleController,
            autofocus: true,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: '무슨 일을 해야 하나요?',
              hintStyle: TextStyle(color: AppTheme.textInk.withOpacity(0.4)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onSubmitted: (_) => _submit(), // 엔터 누르면 저장
          ),
          const SizedBox(height: 12),

          // 메모 입력 (작은 폰트)
          TextField(
            controller: _memoController,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              hintText: '메모 추가...',
              hintStyle: TextStyle(
                fontSize: 14,
                color: AppTheme.textInk.withOpacity(0.4),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              icon: Icon(
                Icons.notes_rounded,
                size: 20,
                color: AppTheme.textInk.withOpacity(0.4),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 속성 설정 버튼들 (가로 스크롤 가능한 Row 또는 Wrap)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // 날짜 선택 버튼
                _OptionChip(
                  icon: Icons.calendar_today_rounded,
                  label: _selectedDate == null
                      ? '오늘'
                      : DateFormat('M월 d일').format(_selectedDate!),
                  isActive: _selectedDate != null,
                  onTap: _pickDate,
                ),
                const SizedBox(width: 8),

                // 태그 선택 버튼 (임시 구현)
                _OptionChip(
                  icon: Icons.tag_rounded,
                  label: '태그',
                  isActive: false, // 구현 예정
                  onTap: () {
                    // TODO: 태그 선택 모달
                  },
                ),
                const SizedBox(width: 8),

                // 위치 선택 버튼
                _OptionChip(
                  icon: Icons.location_on_outlined,
                  label: '위치',
                  isActive: false,
                  onTap: () {
                    // TODO: 위치 선택
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 저장 버튼
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              '저장',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// 옵션 칩 위젯 (날짜, 태그 등 설정 버튼)
class _OptionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _OptionChip({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primaryGreen.withOpacity(0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppTheme.primaryGreen : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive
                  ? AppTheme.primaryGreen
                  : AppTheme.textInk.withOpacity(0.6),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? AppTheme.primaryGreen
                    : AppTheme.textInk.withOpacity(0.8),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
