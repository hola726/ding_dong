# 🎨 UI/UX 명세서 (Screen Specifications)

## 1. 메인 홈 화면 (Main Home)
*   **상단 (Header)**
    *   큰 날짜 표시 (예: "12월 7일 토요일").
    *   가로 스크롤 가능한 태그 필터 칩.
*   **목록 (List)**
    *   **섹션**: [지연됨] -> [오늘] -> [다음] 순서.
    *   **스와이프 액션**:
        *   왼쪽 밀기: 삭제 / 수정.
        *   오른쪽 밀기: **🔔 다시 알림 (핵심)** / 미루기.
*   **하단 (FAB)**
    *   중앙 `+` 버튼으로 빠른 추가.

## 2. 할 일 추가/수정 (Editor)
*   **입력 필드**: 제목(대형), 메모(멀티라인).
*   **속성 탭 (아이콘 바)**:
    1.  🕒 **시간**: 날짜/시간 피커 시트.
    2.  📍 **위치**: 지도 바텀 시트.
    3.  🏷️ **태그**: 색상 팔레트.
    4.  🔄 **반복**: 반복 설정 팝업.
*   **서브태스크**: 하단에 리스트 형태로 추가.

## 3. 데이터 모델 (Schema)
```dart
class Todo {
  String id;
  String title;
  String? memo;
  bool isCompleted;
  DateTime? dueDate;
  DateTime? remindAt; // 실제 알림 발송 시간 (Snooze 반영)
  
  // 기능별 속성
  List<Subtask> subtasks;
  List<String> tagIds;
  LocationTrigger? location;
  String? recurrenceRule; // RRULE format
}
```
