# Voicer - AI 기반 음성 일기 자동 생성 서비스

Flutter 기반의 음성 일기 자동 생성 모바일 애플리케이션입니다.

## 주요 기능

- 🎤 **음성 녹음**: Flutter Sound를 사용한 음성 녹음 기능
- 📝 **자동 일기 생성**: AI 기반 음성 → 텍스트 변환 및 일기 자동 작성
- 😊 **감정 분석**: 일기 내용 기반 감정 분석 및 시각화
- 📅 **캘린더 연동**: Google Calendar / Outlook Calendar 연동
- 📚 **일기 관리**: 일기 목록 조회, 상세 보기, PDF 다운로드
- 🔐 **사용자 인증**: JWT 기반 인증 및 보안 토큰 관리

## 기술 스택

- **프레임워크**: Flutter
- **상태 관리**: Riverpod
- **라우팅**: GoRouter
- **네트워크**: Retrofit + Dio
- **음성 녹음**: Flutter Sound
- **보안 저장소**: Flutter Secure Storage

## 프로젝트 구조

```
lib/
├── core/
│   ├── router/          # GoRouter 설정
│   ├── theme/           # 앱 테마
│   └── util/            # 공통 유틸리티
├── model/               # 데이터 모델
├── repository/          # API 통신 레이어
├── provider/            # Riverpod 상태 관리
├── screen/              # 화면 UI
│   ├── auth/           # 로그인/회원가입
│   ├── home/           # 홈 화면
│   ├── record/         # 음성 녹음
│   ├── diary/          # 일기 목록/상세
│   └── setting/        # 설정
└── widget/             # 재사용 가능한 위젯
```

## 설치 및 실행

### 1. 의존성 설치

```bash
flutter pub get
```

### 2. 코드 생성 (JSON Serialization, Retrofit)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. API 서버 URL 설정

`lib/repository/api_client.dart` 파일에서 `baseUrl`을 실제 서버 URL로 변경하세요:

```dart
baseUrl: 'https://your-api-server.com',
```

### 4. 앱 실행

```bash
flutter run
```

## 주요 화면

### 로그인 화면 (`/login`)
- 이메일/비밀번호 기반 로그인
- JWT 토큰 자동 저장 및 관리

### 홈 화면 (`/`)
- 음성 녹음 시작
- 일기 목록 바로가기
- 캘린더 연동

### 음성 녹음 화면 (`/record`)
- 실시간 음성 녹음
- 녹음 재생 기능
- 서버 업로드 및 일기 생성

### 일기 목록 화면 (`/diary`)
- 사용자 일기 목록 조회
- 감정 태그 및 키워드 표시
- Pull-to-refresh 지원

### 일기 상세 화면 (`/diary/:id`)
- 일기 전체 내용 보기
- PDF 다운로드
- 오디오북 재생
- 일기 삭제

## API 엔드포인트

### 인증
- `POST /api/auth/login` - 로그인
- `POST /api/auth/register` - 회원가입
- `POST /api/auth/refresh` - 토큰 갱신

### 일기
- `POST /api/diaries` - 일기 생성 (음성 파일 업로드)
- `GET /api/diaries` - 일기 목록 조회
- `GET /api/diaries/:id` - 일기 상세 조회
- `DELETE /api/diaries/:id` - 일기 삭제
- `GET /api/diaries/:id/pdf` - PDF 다운로드

### 캘린더
- `GET /api/calendar/events` - 캘린더 이벤트 조회
- `POST /api/calendar/connect` - 캘린더 연동

## 환경 설정

### Android
`android/app/src/main/AndroidManifest.xml`에 마이크 권한 추가:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

### iOS
`ios/Runner/Info.plist`에 마이크 권한 설명 추가:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>음성 일기를 위해 마이크 권한이 필요합니다.</string>
```

## 개발 가이드

### 새로운 화면 추가
1. `lib/screen/` 하위에 새 화면 파일 생성
2. `lib/core/router/app_router.dart`에 라우트 추가
3. 필요시 Provider 생성

### API 엔드포인트 추가
1. `lib/repository/api_client.dart`에 엔드포인트 정의
2. `lib/repository/` 하위에 Repository 메서드 추가
3. `lib/provider/`에 Provider 생성

## 라이선스

이 프로젝트는 MIT 라이선스를 따릅니다.
