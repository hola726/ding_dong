# 🔔 DingDong (딩동)

> **"잊지 마세요, 소중한 당신의 하루를."**
> 자연스러운 흐름 속에 스며드는, 오가닉 힐링 할 일 관리 앱

![App Icon](assets/images/app_icon.png)

## 🌿 프로젝트 소개 (Overview)
**DingDong**은 단순히 할 일을 나열하는 도구가 아닙니다. 
바쁜 일상 속에서 놓치기 쉬운 소중한 일과들을 **부드럽고 자연스럽게** 상기시켜주는 여러분의 비서입니다.
'Organic Healing'이라는 디자인 철학 아래, 눈이 편안한 색감과 부드러운 인터랙션을 제공합니다.

## ✨ 주요 기능 (Key Features)

### 1. 📝 빈틈없는 할 일 관리
- **직관적인 추가/수정**: 제목, 메모, 태그, 날짜를 한 번에 입력.
- **서브태스크 (Subtasks)**: 복잡한 일은 체크리스트로 쪼개서 관리.
- **똑똑한 검색 & 정렬**: 제목/메모 검색 및 최신순/마감일순 정렬.

### 2. 🔔 강력한 알림 시스템
- **수동 재알림 (Reshow)**: 스와이프 한 번으로 알림을 즉시 다시 받기.
- **알림 미루기 (Snooze)**: "10분 뒤", "1시간 뒤"... 유연한 시간 관리.
- **재부팅 복구**: 폰을 껐다 켜도 예약된 알림은 사라지지 않습니다.
- **앱 뱃지**: 남은 할 일 개수를 아이콘에서 바로 확인.

### 3. 🎨 오가닉 힐링 디자인
- **감성적인 테마**: Sage Green & Soft Beige 컬러 팔레트.
- **Google Fonts**: 가독성과 감성을 모두 잡은 '고운바탕(Gowun Batang)' & '고운돋움(Gowun Dodum)'.
- **반응형 인터랙션**: 부드러운 스와이프와 터치 피드백.

### 4. 📅 스마트 반복 & 위치
- **복잡한 반복 설정**: "매월 2번째 화요일" 같은 조건도 OK.
- **위치 태깅**: "집 도착 시", "회사 출발 시" (메모 기능).

---

## 🛠 기술 스택 (Tech Stack)

| Category | Technology |
|----------|------------|
| **Framework** | ![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white) v3.x |
| **Language** | ![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart&logoColor=white) |
| **State Management** | **BLoC** (Clean Architecture + MVVM) |
| **Database** | **Hive** (NoSQL, Local Storage) |
| **Notifications** | `flutter_local_notifications` |
| **Assets** | `google_fonts`, `flutter_launcher_icons`, `flutter_native_splash` |

## 📂 프로젝트 구조 (Architecture)

```
lib/
├── core/           # 테마, 유틸리티, DI(ServiceLocator)
├── data/           # 데이터 소스, 모델, 리포지토리 구현
├── domain/         # 엔티티, 유즈케이스, 리포지토리 인터페이스 (Pure Dart)
└── presentation/   # BLoC, 페이지, 위젯 (UI)
```

## 🚀 시작하기 (Getting Started)

### 1. 설치 (Installation)
```bash
# 레포지토리 클론
git clone https://github.com/your-username/ding-dong.git

# 의존성 설치
flutter pub get
```

### 2. 실행 (Run)
```bash
flutter run
```

---

Made with 💚 by **DingDong Team**
