import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/todo.dart';
// Import Tag
import '../../../domain/entities/subtask.dart'; // Import Subtask
import '../../../domain/entities/location_trigger.dart'; // Import LocationTrigger
import '../../blocs/todo/todo_bloc.dart';
import '../../blocs/todo/todo_event.dart';
import '../../blocs/tag/tag_bloc.dart';
import '../../blocs/tag/tag_state.dart';
import '../tags/tag_management_sheet.dart'; // Import Tag Sheet
import '../location/location_picker_sheet.dart'; // Import LocationPickerSheet

/// 할 일 추가/수정 시트 (Modal Bottom Sheet)
///
/// [HomePage]의 FAB를 눌렀을 때 나타나는 입력 폼입니다.
/// 제목, 메모, 태그, 날짜 등을 입력받아 [TodoBloc]에 이벤트를 전송합니다.
class AddTodoSheet extends StatefulWidget {
  final Todo? todo; // 수정 시 전달받을 할 일 객체

  const AddTodoSheet({super.key, this.todo});

  @override
  State<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<AddTodoSheet> {
  final _titleController = TextEditingController();
  final _memoController = TextEditingController();
  final _subtaskController = TextEditingController(); // 서브태스크 입력용
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  List<String> _selectedTagIds = [];
  String? _recurrenceRule; // 반복 규칙 (RRULE)
  LocationTrigger? _locationTrigger; // 위치 트리거 상태
  List<Subtask> _subtasks = []; // 서브태스크 목록

  @override
  void initState() {
    super.initState();
    // 수정 모드인 경우 초기값 설정
    if (widget.todo != null) {
      _titleController.text = widget.todo!.title;
      _memoController.text = widget.todo!.memo ?? '';
      _selectedDate = widget.todo!.dueDate;
      if (widget.todo!.dueDate != null) {
        _selectedTime = TimeOfDay.fromDateTime(widget.todo!.dueDate!);
      }
      _selectedTagIds = List.from(widget.todo!.tagIds);
      _recurrenceRule = widget.todo!.recurrenceRule;
      _locationTrigger = widget.todo!.location;
      _subtasks = List.from(widget.todo!.subtasks); // 서브태스크 복원
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _memoController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '제목을 입력해주세요 ✍️',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.warningRose,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    // 날짜와 시간 조합
    DateTime? finalDueDate;
    if (_selectedDate != null) {
      final time = _selectedTime ?? const TimeOfDay(hour: 12, minute: 0);
      finalDueDate = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        time.hour,
        time.minute,
      );
    }

    if (widget.todo != null) {
      // 수정 (Update)
      final updatedTodo = widget.todo!.copyWith(
        title: title,
        memo: _memoController.text.trim().isEmpty
            ? null
            : _memoController.text.trim(),
        dueDate: finalDueDate,
        remindAt: finalDueDate, // 기본적으로 dueDate와 동일하게 설정 (미루기 전까지)
        tagIds: _selectedTagIds,
        recurrenceRule: _recurrenceRule,
        location: _locationTrigger,
        subtasks: _subtasks, // 서브태스크 저장
      );
      context.read<TodoBloc>().add(UpdateTodo(updatedTodo));
    } else {
      // 추가 (Add)
      final newTodo = Todo(
        id: const Uuid().v4(),
        title: title,
        memo: _memoController.text.trim().isEmpty
            ? null
            : _memoController.text.trim(),
        isCompleted: false,
        createdAt: DateTime.now(),
        dueDate: finalDueDate,
        remindAt: finalDueDate,
        tagIds: _selectedTagIds,
        subtasks: _subtasks, // 서브태스크 저장
        recurrenceRule: _recurrenceRule,
        location: _locationTrigger,
      );
      context.read<TodoBloc>().add(AddTodo(newTodo));
    }

    // 시트 닫기
    Navigator.pop(context);
  }

  void _addSubtask() {
    final text = _subtaskController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _subtasks.add(
        Subtask(id: const Uuid().v4(), title: text, isCompleted: false),
      );
      _subtaskController.clear();
    });
  }

  void _removeSubtask(int index) {
    setState(() {
      _subtasks.removeAt(index);
    });
  }

  void _toggleSubtask(int index) {
    setState(() {
      final item = _subtasks[index];
      _subtasks[index] = item.copyWith(isCompleted: !item.isCompleted);
    });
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
      setState(() {
        _selectedDate = picked;
      });
      // 날짜 선택 후 바로 시간 선택 유도 (처음 선택하는 경우)
      if (_selectedTime == null) {
        await _pickTime();
      }
    }
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? now,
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
      setState(() {
        _selectedTime = picked;
        // 시간이 선택되었는데 날짜가 없다면 오늘로 설정
        if (_selectedDate == null) {
          _selectedDate = DateTime.now();
        }
      });
    }
  }

  void _showRecurrencePicker() {
    final date = _selectedDate ?? DateTime.now();

    // 스마트 추천: 매월 N번째 요일
    final nth = (date.day - 1) ~/ 7 + 1;
    final weekdayStr = _getWeekdayString(date.weekday);
    final smartMonthlyRule = 'FREQ=MONTHLY;BYDAY=$nth$weekdayStr';
    final smartMonthlyLabel = '매월 $nth번째 ${_getWeekdayLabel(date.weekday)}';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  '반복 설정',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              ListTile(
                title: const Text('반복 안함'),
                onTap: () {
                  setState(() => _recurrenceRule = null);
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == null
                    ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                    : null,
              ),
              ListTile(
                title: const Text('매일'),
                onTap: () {
                  setState(() => _recurrenceRule = 'FREQ=DAILY;INTERVAL=1');
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == 'FREQ=DAILY;INTERVAL=1'
                    ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                    : null,
              ),
              ListTile(
                title: const Text('매주'),
                onTap: () {
                  setState(() => _recurrenceRule = 'FREQ=WEEKLY;INTERVAL=1');
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == 'FREQ=WEEKLY;INTERVAL=1'
                    ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                    : null,
              ),
              ListTile(
                title: const Text('매월 (날짜 기준)'),
                subtitle: Text('매월 ${date.day}일에 반복'),
                onTap: () {
                  setState(() => _recurrenceRule = 'FREQ=MONTHLY;INTERVAL=1');
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == 'FREQ=MONTHLY;INTERVAL=1'
                    ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                    : null,
              ),
              ListTile(
                title: Text(smartMonthlyLabel), // 예: 매월 2번째 화요일
                subtitle: const Text('요일 기준으로 반복'),
                onTap: () {
                  setState(() => _recurrenceRule = smartMonthlyRule);
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == smartMonthlyRule
                    ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                    : null,
              ),
              ListTile(
                title: const Text('매년'),
                onTap: () {
                  setState(() => _recurrenceRule = 'FREQ=YEARLY;INTERVAL=1');
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == 'FREQ=YEARLY;INTERVAL=1'
                    ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  String _getWeekdayString(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'MO';
      case DateTime.tuesday:
        return 'TU';
      case DateTime.wednesday:
        return 'WE';
      case DateTime.thursday:
        return 'TH';
      case DateTime.friday:
        return 'FR';
      case DateTime.saturday:
        return 'SA';
      case DateTime.sunday:
        return 'SU';
      default:
        return 'MO';
    }
  }

  String _getWeekdayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return '월요일';
      case DateTime.tuesday:
        return '화요일';
      case DateTime.wednesday:
        return '수요일';
      case DateTime.thursday:
        return '목요일';
      case DateTime.friday:
        return '금요일';
      case DateTime.saturday:
        return '토요일';
      case DateTime.sunday:
        return '일요일';
      default:
        return '월요일';
    }
  }

  void _showTagManagementSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TagManagementSheet(
        onTagSelected: (tag) {
          setState(() {
            if (!_selectedTagIds.contains(tag.id)) {
              _selectedTagIds.add(tag.id);
            }
          });
        },
      ),
    );
  }

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationPickerSheet(
        initialTrigger: _locationTrigger,
        onLocationSelected: (trigger) {
          setState(() {
            _locationTrigger = trigger;
          });
        },
      ),
    );
  }

  String _getRecurrenceLabel() {
    if (_recurrenceRule == null) return '반복';
    if (_recurrenceRule!.contains('DAILY')) return '매일';
    if (_recurrenceRule!.contains('WEEKLY')) return '매주';
    if (_recurrenceRule!.contains('MONTHLY')) return '매월';
    if (_recurrenceRule!.contains('YEARLY')) return '매년';
    return '반복';
  }

  Color _hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final isEditMode = widget.todo != null;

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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 상단 핸들 바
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
            autofocus: !isEditMode,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
            cursorColor: AppTheme.primaryGreen,
            decoration: InputDecoration(
              hintText: '무슨 일을 해야 하나요?',
              hintStyle: TextStyle(
                color: AppTheme.textInk.withValues(alpha: 0.3),
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),

          // 메모 입력
          TextField(
            controller: _memoController,
            style: Theme.of(context).textTheme.bodyMedium,
            cursorColor: AppTheme.primaryGreen,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              hintText: '메모 추가...',
              hintStyle: TextStyle(
                fontSize: 16,
                color: AppTheme.textInk.withValues(alpha: 0.3),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              icon: Icon(
                Icons.notes_rounded,
                size: 24,
                color: AppTheme.textInk.withValues(alpha: 0.4),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 서브태스크 목록 및 추가
          Column(
            children: [
              ..._subtasks.asMap().entries.map((entry) {
                final index = entry.key;
                final subtask = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => _toggleSubtask(index),
                        borderRadius: BorderRadius.circular(12),
                        child: Icon(
                          subtask.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: subtask.isCompleted
                              ? AppTheme.checkSuccess
                              : AppTheme.textInk.withValues(alpha: 0.3),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          subtask.title,
                          style: TextStyle(
                            color: subtask.isCompleted
                                ? AppTheme.textInk.withValues(alpha: 0.5)
                                : AppTheme.textInk,
                            decoration: subtask.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _removeSubtask(index),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: AppTheme.textInk.withValues(alpha: 0.4),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                );
              }),
              TextField(
                controller: _subtaskController,
                cursorColor: AppTheme.primaryGreen,
                decoration: InputDecoration(
                  hintText: '+ 하위 항목 추가',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textInk.withValues(alpha: 0.4),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    size: 20,
                    color: AppTheme.primaryGreen.withValues(alpha: 0.6),
                  ),
                ),
                style: const TextStyle(fontSize: 14),
                onSubmitted: (_) => _addSubtask(),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 태그 칩 목록 (선택된 태그 표시)
          BlocBuilder<TagBloc, TagState>(
            builder: (context, state) {
              if (state is! TagLoaded) return const SizedBox.shrink();

              // Orphan ID 필터링 및 Tag 객체 매핑
              final validTags = state.tags
                  .where((tag) => _selectedTagIds.contains(tag.id))
                  .toList();

              if (validTags.isEmpty) return const SizedBox.shrink();

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: validTags.map((tag) {
                    return Chip(
                      label: Text(
                        tag.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: _hexToColor(tag.colorHex),
                      deleteIcon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      onDeleted: () {
                        setState(() {
                          _selectedTagIds.remove(tag.id);
                        });
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide.none,
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),

          // 속성 설정 버튼들
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _OptionChip(
                  icon: Icons.calendar_today_rounded,
                  label: _selectedDate == null
                      ? '오늘'
                      : DateFormat('M월 d일').format(_selectedDate!),
                  isActive: _selectedDate != null,
                  onTap: _pickDate,
                ),
                const SizedBox(width: 8),

                _OptionChip(
                  icon: Icons.access_time_rounded,
                  label: _selectedTime == null
                      ? '시간'
                      : _selectedTime!.format(context),
                  isActive: _selectedTime != null,
                  onTap: _pickTime,
                ),
                const SizedBox(width: 8),

                _OptionChip(
                  icon: Icons.repeat_rounded,
                  label: _getRecurrenceLabel(),
                  isActive: _recurrenceRule != null,
                  onTap: _showRecurrencePicker,
                ),
                const SizedBox(width: 8),

                _OptionChip(
                  icon: Icons.tag_rounded,
                  label: '태그',
                  isActive: _selectedTagIds.isNotEmpty,
                  onTap: _showTagManagementSheet,
                ),
                const SizedBox(width: 8),

                _OptionChip(
                  icon: Icons.location_on_outlined,
                  label: _locationTrigger == null
                      ? '위치'
                      : '${_locationTrigger!.address} ${_locationTrigger!.triggersOnEnter ? '도착' : '출발'}',
                  isActive: _locationTrigger != null,
                  onTap: _showLocationPicker,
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
            child: Text(
              widget.todo != null ? '수정 완료' : '추가하기',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
    final activeColor = AppTheme.primaryGreen;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? activeColor : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive
                  ? activeColor
                  : AppTheme.textInk.withValues(alpha: 0.6),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? activeColor
                    : AppTheme.textInk.withValues(alpha: 0.8),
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
