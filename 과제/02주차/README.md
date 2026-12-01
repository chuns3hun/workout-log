# 2주차 Flutter 앱 구동 및 환경 구축 보고서

## 1. 개발환경 체크리스트
- [x] git --version
- [x] flutter --version
- [x] flutter doctor -v
- [x] flutter devices

`flutter doctor -v`에서 문제로 나온 항목은 Visual Studio 하나입니다. Windows 데스크톱 앱을 빌드할 때만 필요한 항목이라 이번에 쓰는 Android 에뮬레이터 실행과는 관계가 없습니다. Android toolchain, Chrome, Network resources는 모두 [√]입니다. 다음 행동: 지금은 조치하지 않고, Windows 앱을 만들 일이 생기면 그때 "Desktop development with C++"를 설치합니다.

캡처한 `flutter devices` 결과에는 Android 기기가 보이지 않습니다. 실제 실행은 에뮬레이터를 켠 뒤 `emulator-5554`를 지정해서 했고, 2번 캡처 오른쪽에서 에뮬레이터 화면을 확인할 수 있습니다.

### 실행 화면
![1번 과제](./screenshots/2주차%201번%20과제.png)

---

## 2. 첫 앱 실행
* **프로젝트 이름:** week2_first_app
* **실행 명령:** flutter run -d emulator-5554
* **Device ID:** emulator-5554
* **실행 시각:** 2026년 9월 21일

### 실행 화면
![2번 과제](./screenshots/2주차%202번%20과제.png)
---

## 3. GitHub 저장소와 첫 commit
* **본인 소유 저장소 링크:** https://github.com/chuns3hun/week2_first_app
* **Commit ID:** `e134646`
* **Commit 메시지:** `chore: verify first Flutter run`

---

## 4. 학습기록

| 항목 | 작성 내용 |
| :--- | :--- |
| **목표** | Windows OS 환경에서 Android 에뮬레이터(`emulator-5554`)를 대상으로 `week2_first_app` 프로젝트를 정상 구동하고 커스텀 UI 문구를 확인하는 것을 목표로 했습니다. |
| **관찰** | `flutter run` 실행 중 `Package ndk not found (28.2.13676358)` 오류 메시지와 함께 Gradle 빌드가 중단되는 현상을 관찰했습니다. |
| **원인** | Gradle 빌드 구성 파일에서 요구하는 NDK 특정 버전이 SDK 경로 내에 설치되어 있지 않아 빌드가 취소되는 연결 문제였습니다. |
| **행동** | Android Studio SDK Manager의 SDK Tools에서 `Show Package Details`를 활성화한 후 `NDK (Side by side) 28.2.13676358` 버전을 수동 설치하고 `flutter run -d emulator-5554` 명령어로 재검증했습니다. |
| **결과** | NDK 설치 전에는 빌드가 실패했으나, 수정 후 에뮬레이터 화면에 수정한 `Hello World!` 문구가 오류 없이 정상 출력되었습니다. |
| **다음** | 3주차 위젯 및 상태 관리 학습을 준비하기 위해 Flutter의 Hot Reload 원리와 State 변경 시 UI 렌더링 과정을 추가로 살펴볼 예정입니다. |

---

## 제출 후 보완 (2026-11-30)
- README 맨 위에 남아 있던 기본 문구를 지웠습니다.
- doctor 경고에 대한 판단과 `flutter devices` 결과 설명을 1번 항목에 추가했습니다.
- 프로젝트 폴더 안에 같은 이름의 폴더(`week2_first_app/`)가 하나 더 있어서 GitHub에 빈 하위 저장소로 올라가 있었습니다. 저장소에서는 빼고 `.gitignore`에 넣었습니다.
- 제출 commit은 위에 적은 `e134646` 그대로입니다.
