import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/todo.dart';
import '../../../domain/entities/tag.dart'; // Import Tag
import '../../../domain/entities/location_trigger.dart'; // Import LocationTrigger
import '../../blocs/todo/todo_bloc.dart';
import '../../blocs/todo/todo_event.dart';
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
  DateTime? _selectedDate;

  List<String> _selectedTagIds = [];
  Tag? _displayTag; // UI에 표시할 태그 (하나만 표시하거나 대표 태그) - 현재 로직상 1개만 선택 가정?
  // TODO: 다중 태그 지원 시 List<Tag>로 변경 필요. 현재 UI는 칩 하나이므로 단일 태그처럼 동작.
  // 하지만 DB는 List<String>. 일단 TagManagementSheet에서 하나만 선택하게 하거나,
  // 여러개 선택 시 "Tag1 외 2개" 등으로 표시.
  // 여기서는 간단히 "마지막으로 선택한 태그"를 보여주는 식으로 구현.

  String? _recurrenceRule; // 반복 규칙 (RRULE)
  LocationTrigger? _locationTrigger; // 위치 트리거 상태

  @override
  void initState() {
    super.initState();
    // 수정 모드인 경우 초기값 설정
    if (widget.todo != null) {
      _titleController.text = widget.todo!.title;
      _memoController.text = widget.todo!.memo ?? '';
      _selectedDate = widget.todo!.dueDate;
      _selectedTagIds = List.from(widget.todo!.tagIds);
      _recurrenceRule = widget.todo!.recurrenceRule;
      _locationTrigger = widget.todo!.location; // 위치 복원
      // Tag 정보는 ID만 있으므로, 이름을 보여주려면 TagRepository에서 조회 필요.
      // 하지만 여기서는 간단히 ID만 가지고 있다가,
      // 만약 수정 모드인데 태그가 있다면 "태그 N개" 등으로 표시하거나,
      // 별도 조회가 없으므로 '태그'라고 그냥 둠 (TodoItemTile에서는 조회해서 보여줌).
      // 개선: Todo 객체에 Tag 정보가 없으면 보여주기 어려움.
      // 일단 수정 시에는 태그 이름 안뜨고 "태그"라고 뜨더라도 기능상 문제는 없음.
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    if (widget.todo != null) {
      // 수정 (Update)
      final updatedTodo = widget.todo!.copyWith(
        title: title,
        memo: _memoController.text.trim().isEmpty
            ? null
            : _memoController.text.trim(),
        dueDate: _selectedDate,
        tagIds: _selectedTagIds,
        recurrenceRule: _recurrenceRule,
        location: _locationTrigger, // 위치 저장
        // isCompleted, createdAt 등은 유지됨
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
        dueDate: _selectedDate,
        tagIds: _selectedTagIds,
        subtasks: const [], // TODO: 서브태스크 입력 UI 추가
        recurrenceRule: _recurrenceRule,
        location: _locationTrigger, // 위치 저장
      );
      context.read<TodoBloc>().add(AddTodo(newTodo));
    }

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

  void _showRecurrencePicker() {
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
                title: const Text('매월'),
                onTap: () {
                  setState(() => _recurrenceRule = 'FREQ=MONTHLY;INTERVAL=1');
                  Navigator.pop(context);
                },
                trailing: _recurrenceRule == 'FREQ=MONTHLY;INTERVAL=1'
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

  void _showTagManagementSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TagManagementSheet(
        onTagSelected: (tag) {
          setState(() {
            _displayTag = tag;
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
    // 키보드가 올라왔을 때 패딩 처리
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
            autofocus: !isEditMode, // 수정 모드일 때는 자동 포커스 끄기
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 22, // 폰트 크기 약간 키움
            ),
            cursorColor: AppTheme.primaryGreen, // 커서 색상 변경
            decoration: InputDecoration(
              hintText: '무슨 일을 해야 하나요?',
              hintStyle: TextStyle(
                color: AppTheme.textInk.withValues(alpha: 0.3), // 힌트 더 연하게
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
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
            cursorColor: AppTheme.primaryGreen,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              hintText: '메모 추가...', // 힌트 텍스트 변경
              hintStyle: TextStyle(
                fontSize: 16,
                color: AppTheme.textInk.withValues(alpha: 0.3),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              icon: Icon(
                Icons.notes_rounded,
                size: 24, // 아이콘 크기 약간 키움
                color: AppTheme.textInk.withValues(alpha: 0.4),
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

                // 반복 선택 버튼
                _OptionChip(
                  icon: Icons.repeat_rounded,
                  label: _getRecurrenceLabel(),
                  isActive: _recurrenceRule != null,
                  onTap: _showRecurrencePicker,
                ),
                const SizedBox(width: 8),

                // 태그 선택 버튼
                _OptionChip(
                  icon: Icons.tag_rounded,
                  label:
                      _displayTag?.name ??
                      (_selectedTagIds.isNotEmpty
                          ? '태그 (${_selectedTagIds.length})'
                          : '태그'),
                  isActive: _selectedTagIds.isNotEmpty,
                  customColor: _displayTag != null
                      ? _hexToColor(_displayTag!.colorHex)
                      : null,
                  onTap: _showTagManagementSheet,
                ),
                const SizedBox(width: 8),

                // 위치 선택 버튼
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
  final Color? customColor; // 커스텀 색상 (태그용)

  const _OptionChip({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.customColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = customColor ?? AppTheme.primaryGreen;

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
