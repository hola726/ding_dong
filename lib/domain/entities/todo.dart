import 'package:equatable/equatable.dart';
import 'location_trigger.dart';
import 'subtask.dart';

class Todo extends Equatable {
  final String id;
  final String title;
  final String? memo;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime? remindAt; // 실제 알림 발송 시간 (Snooze 반영)
  final List<Subtask> subtasks;
  final List<String> tagIds;
  final LocationTrigger? location;
  final String? recurrenceRule; // RRULE format
  final DateTime createdAt;

  const Todo({
    required this.id,
    required this.title,
    this.memo,
    this.isCompleted = false,
    this.dueDate,
    this.remindAt,
    this.subtasks = const [],
    this.tagIds = const [],
    this.location,
    this.recurrenceRule,
    required this.createdAt,
  });

  Todo copyWith({
    String? id,
    String? title,
    String? memo,
    bool? isCompleted,
    DateTime? dueDate,
    DateTime? remindAt,
    List<Subtask>? subtasks,
    List<String>? tagIds,
    LocationTrigger? location,
    String? recurrenceRule,
    DateTime? createdAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      memo: memo ?? this.memo,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      remindAt: remindAt ?? this.remindAt,
      subtasks: subtasks ?? this.subtasks,
      tagIds: tagIds ?? this.tagIds,
      location: location ?? this.location,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    memo,
    isCompleted,
    dueDate,
    remindAt,
    subtasks,
    tagIds,
    location,
    recurrenceRule,
    createdAt,
  ];
}
