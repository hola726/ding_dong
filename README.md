# 🔔 DingDong (딩동)

> **"소중한 일상을 위한 기록의 시작"**
> 균형 있는 일상 관리를 지원하는 오가닉 스타일의 할 일 관리 애플리케이션

## 🌿 프로젝트 개요 (Overview)
**DingDong**은 현대인의 복잡한 일상을 체계적이고 평온하게 관리하기 위해 설계된 할 일 관리 도구입니다. 
'Organic Healing' 디자인 철학을 기반으로 사용자에게 시각적 편안함과 직관적인 사용 경험을 제공하며, 효율적인 일정 관리 기능을 지원합니다.

## ✨ 주요 기능 (Key Features)

### 1. 효율적인 할 일 관리
- **직관적인 작업 생성**: 제목, 메모, 태그, 일정을 포함한 종합적인 작업 구성.
- **하위 작업 (Subtasks)**: 복합적인 프로젝트 단위 업무의 세부 체크리스트화 및 진척도 관리.
- **고도화된 검색 및 정렬**: 키워드 기반 검색 및 다각도(최신순, 마감일순) 정렬 기능.

### 2. 고도화된 알림 시스템
- **수동 재알림 (Reshow)**: 실수로 지운 알림을 스와이프 한 번으로 즉시 복구하는 핵심 리마인더 기능.
- **유연한 알림 미루기 (Snooze)**: 상황에 맞춰 '10분 뒤', '1시간 뒤' 등 정교한 알림 지연 제어.
- **영속성 알림 서비스**: 시스템 재부팅 후에도 예약된 알림 상태를 유지하는 안정성 확보.
- **상태 표시 뱃지**: 미완료 및 지연된 작업 수량을 앱 아이콘 뱃지로 실시간 반영.

### 3. 사용자 경험 디자인
- **테마 시스템**: Sage Green 및 Soft Beige 컬러를 활용하여 눈의 피로를 최소화하는 Organic 디자인 컨셉.
- **타이포그래피**: '고운바탕' 및 '고운돋움' 폰트를 적용하여 디지털 기기에서도 종이 책과 같은 가독성 제공.
- **인터랙티브 UI**: 부드러운 스와이프 액션과 햅틱 피드백을 통한 감성적인 조작감 구현.

### 4. 스마트 자동화 기능
- **강력한 반복 시스템**: "매월 2번째 화요일", "3일 간격 반복" 등 실생활의 복잡한 패턴을 완벽히 수용. 
- **이력 기반 반복 생성**: 완료 시 다음 주기의 새로운 할 일을 생성하여 과거 수행 기록을 영구 보존.
- **정밀한 위치 트리거**: 특정 장소 **진입 시(On Enter)** 또는 **이탈 시(On Exit)** 알림을 통한 컨텍스트 기반 리마인드.

---

## 🛠 기술 스택 (Tech Stack)

| Category | Technology |
|----------|------------|
| **Framework** | ![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white) 3.35.7 |
| **Language** | ![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart&logoColor=white) |
| **Architecture** | **Clean Architecture + MVVM** |
| **State Management** | **BLoC** (Event-State based) |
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
