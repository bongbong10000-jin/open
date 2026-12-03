# 한국장애인기업협회 성동구지회 홈페이지

웹 전용 Flutter 프로젝트입니다. 메뉴와 소개 문구, 배너와 갤러리, 연락처를 공통 콘텐츠 파일에서 관리합니다.

## Flutter Web 실행

Flutter 안정 버전과 Chrome이 설치된 환경에서 이 폴더를 열고 실행합니다.

```powershell
flutter pub get
flutter analyze
flutter run -d chrome
```

정적 배포용 파일은 `flutter build web` 실행 후 `build/web`에 생성됩니다. 브라우저 주소는 기본 해시 방식을 사용합니다. Android/iOS 플랫폼 폴더는 포함하지 않습니다.

## 빠른 화면 미리보기

Flutter SDK가 없는 환경에서 동일한 콘텐츠를 확인할 수 있도록 React/Vite 미리보기를 함께 제공합니다.

```powershell
npm.cmd ci
npm.cmd run dev
```

터미널에 표시된 로컬 주소를 엽니다. 미리보기 정적 빌드는 `npm.cmd run build`로 생성하며 출력 폴더는 `dist`입니다.

## 콘텐츠 교체

- `public/site-content.json`에서 메뉴 문구, 배너 문구와 대체 텍스트, 연락처를 수정합니다.
- 로고 파일을 `public/`에 넣고 `logo` 값을 파일명으로 지정합니다. 값이 없으면 공통 인물 아이콘을 표시합니다.
- 배너는 `public/hero.jpg`를 교체하거나 `hero`에 새 파일명을 지정합니다. 초기 이미지는 연출 사진이며, 공식 사진으로 바꿀 때 `heroLabel`을 `null`로 지정하면 표시를 제거할 수 있습니다.
- 활동 사진은 `gallery` 배열에 `file`, `alt`, `caption`을 입력하고 파일을 `public/`에 넣습니다. 활동 영상은 별도 메뉴에 운영 자료가 준비될 때 게시할 수 있습니다.
- 개인정보처리방침, 이용약관, 주소, 연락처, 연혁 및 조직도는 공식 자료가 준비되면 입력합니다.

## 소스 구조 및 확장

- `lib/main.dart`는 앱 설정과 주소 기반 라우팅을 담당합니다.
- `lib/site_view.dart`는 공통 헤더와 푸터, 홈, 상세, 입력 화면을 구성합니다.
- `lib/site_content.dart`의 `SiteRepository`는 콘텐츠 로딩 경계입니다. 향후 Supabase를 사용할 경우 이 계약의 구현을 추가해 화면과 데이터 소스를 별도로 유지할 수 있습니다.
- FlutterFlow에서 확장할 경우 메뉴와 페이지 ID를 유지하고 공통 UI를 FlutterFlow 컴포넌트나 Custom Widget으로 옮깁니다. 이 소스에는 FlutterFlow 프로젝트 파일이 포함되어 있지 않습니다.
- 로그인, 회원가입, 관리자, 온라인 문의 화면은 입력 형식을 확인합니다. 현재 인증, 데이터베이스, 문의 전송 기능은 연결되어 있지 않습니다.

## 검증 범위

현재 작업 환경에서는 Flutter SDK가 없고 SDK 다운로드 연결이 실패했습니다. Flutter 분석, 컴파일 및 브라우저 실행 검증은 SDK가 있는 환경에서 진행해야 합니다. React/Vite 미리보기의 정적 빌드와 로컬 HTTP 응답을 확인했습니다.
