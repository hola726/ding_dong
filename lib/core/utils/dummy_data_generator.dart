import 'package:uuid/uuid.dart';
import '../../domain/entities/todo.dart';
import '../../domain/entities/tag.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/entities/location_trigger.dart';

class DummyDataGenerator {
  static const _uuid = Uuid();

  // ---------------------------------------------------------------------------
  // Tags
  // ---------------------------------------------------------------------------
  static final List<Tag> tags = [
    Tag(id: 'tag_1', name: '회사', colorHex: '#4A90E2'), // Blue
    Tag(id: 'tag_2', name: '가족', colorHex: '#50E3C2'), // Teal
    Tag(id: 'tag_3', name: '운동', colorHex: '#F5A623'), // Orange
    Tag(id: 'tag_4', name: '긴급', colorHex: '#D0021B'), // Red
  ];

  // ---------------------------------------------------------------------------
  // Todos
  // ---------------------------------------------------------------------------
  static List<Todo> generateTodos() {
    final now = DateTime.now();

    return [
      Todo(
        id: _uuid.v4(),
        title: '딩동(DingDong) 기획서 마무리',
        memo: '상세 스펙이랑 디자인 시안 확인하기',
        isCompleted: true, // 완료된 항목 테스트
        tagIds: ['tag_1'],
        createdAt: now.subtract(const Duration(days: 1)),
        dueDate: now.subtract(const Duration(hours: 2)),
      ),
      Todo(
        id: _uuid.v4(),
        title: '장보기 (저녁 거리)',
        isCompleted: false,
        tagIds: ['tag_2'],
        subtasks: [
          const Subtask(id: 'sub_1', title: '우유', isCompleted: true),
          const Subtask(id: 'sub_2', title: '계란', isCompleted: false),
          const Subtask(id: 'sub_3', title: '양파', isCompleted: false),
        ],
        createdAt: now,
        dueDate: now.add(const Duration(hours: 3)), // 오늘 할 일
      ),
      Todo(
        id: _uuid.v4(),
        title: '헬스장 등록하기',
        memo: '집 근처 3개월 할인 이벤트 확인',
        isCompleted: false,
        tagIds: ['tag_3'],
        location: const LocationTrigger(
          latitude: 37.5,
          longitude: 127.0,
          address: '강남구 역삼동',
        ),
        createdAt: now,
        dueDate: now.add(const Duration(days: 1)), // 내일 할 일
      ),
      Todo(
        id: _uuid.v4(),
        title: '급한 버그 수정',
        isCompleted: false,
        tagIds: ['tag_4', 'tag_1'], // 태그 2개
        createdAt: now,
        dueDate: now.add(const Duration(minutes: 30)), // 곧 마감
      ),
    ];
  }
}
