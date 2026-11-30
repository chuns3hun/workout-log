# 6주차 과제 — 비동기 공지 앱

버튼을 누르면 공지를 불러오고, 기다리는 동안 로딩을 보여 주고, 성공하면 공지 본문을, 실패하면 오류 문구와 재시도 버튼을 보여 주는 앱입니다. 실제 서버 대신 `fetchNoticeMock()`이 2초 기다린 뒤 무작위로 성공하거나 실패합니다.

## 1. 실행 방법

```bash
git clone https://github.com/chuns3hun/week06_notice_lab.git
cd week06_notice_lab
flutter pub get
flutter analyze
flutter run -d chrome
```

## 2. AC 확인

수업 AC 기준으로 Chrome에서 직접 눌러 보고 확인했습니다(2026-11-30).

| AC | 수업 기준 | 내가 한 조작 | 관측 | 판정 | 화면 |
|---|---|---|---|---|---|
| AC1 | 요청 즉시 loading·진행 표시·버튼 잠금 | 처음 화면에서 **공지사항 불러오기** 누름 | 요청 횟수 1회, 로딩 표시가 돌고 버튼이 회색으로 잠김 | 통과 | [AC1_loading.png](screenshots/AC1_loading.png) |
| AC2 | 1초 뒤 success·공지 본문 | 로딩이 끝날 때까지 기다림 | 약 2초 뒤 "Notice: [중요] 시스템 점검 안내 (10월 20일 00:00~06:00)"가 표시됨 | 통과 (지연은 1초가 아니라 2초) | [AC4_retry_success.png](screenshots/AC4_retry_success.png) |
| AC3 | 실패 ON → 안내·다시 시도 | 실패가 나올 때까지 요청 | 빨간 아이콘, "네트워크 연결 실패 (서버 응답 없음)", **재시도** 버튼이 표시됨 | 통과 | [AC3_failure.png](screenshots/AC3_failure.png) |
| AC4 | 실패 OFF → 재시도 성공·오류 제거 | 실패 화면에서 **재시도** 누름 | 요청 횟수 1회 → 2회, 공지 본문이 나오고 오류 문구가 사라짐 | 통과 | [AC4_retry_success.png](screenshots/AC4_retry_success.png) |
| AC5 | 로딩 중 연속 클릭 → 요청 횟수 한 번 증가 | 처음 화면에서 한 번 누르고 로딩 중에 5번 더 클릭 | 요청 횟수가 1회에서 더 늘지 않음 | 통과 | [AC5_count.png](screenshots/AC5_count.png) |

수업 기준과 다른 점이 있습니다. 수업 AC는 실패 ON/OFF를 정해 놓고 확인하는데, 이 코드는 `Random().nextBool()`로 성공과 실패가 무작위로 정해지고 기다리는 시간도 2초입니다. 그래서 AC3·AC4는 원하는 결과가 나올 때까지 여러 번 눌러서 확인했고, AC2는 2초 뒤에 성공하는 것으로 봤습니다. AC2 화면은 따로 찍지 않고 AC4에서 성공한 화면을 같이 씁니다.

중복 클릭은 두 군데서 막습니다. 로딩 중에는 버튼의 `onPressed`가 `null`이라 눌리지 않고, `_loadNotice()` 첫 줄에서도 `_state`가 loading이면 바로 돌아갑니다.

## 3. AI 요청 A/B

수업 시간에 요청 A/B를 비교했는지, 어떤 모델에 무엇을 보냈는지 기억나지 않고 남겨 둔 기록도 없습니다. 그래서 비교 결과와 선택 이유는 적지 않고 **기록 없음(미검증)**으로 둡니다. 예전 README에 있던 모델 비교 문단은 근거가 없어 지웠습니다.

## 4. 도구 계약 — flutter analyze

| 항목 | 내용 |
|---|---|
| 목적 | 실행 전에 코드의 타입 오류, 문법 문제, 린트 경고를 찾는다 |
| 입력 | 프로젝트 폴더 전체(`lib/`, `test/`), Flutter SDK |
| 출력 | 문제 목록과 종료 코드(문제 없으면 0) |
| 오류 | SDK를 못 찾으면 실행 안 됨, 코드 문제가 있으면 목록과 0이 아닌 종료 코드 |
| 권한·부작용 | 로컬 파일을 읽기만 하고 코드는 바꾸지 않는다 |
| 범위 | 외부 계정, 새 패키지, 배포는 쓰지 않는다 |

실행 결과(2026-11-30):

```
PS C:\Users\a2738\week06_notice_lab> flutter analyze; echo "exit code: $LASTEXITCODE"
Analyzing week06_notice_lab...
No issues found! (ran in 15.2s)
exit code: 0
```

analyze가 통과해도 버튼을 눌렀을 때 화면이 맞게 바뀌는지는 알 수 없습니다. 그건 2번 AC 확인에서 직접 눌러 보고 따로 확인했습니다.

## 5. 내 설명

**await 전후 상태**  
`await` 전에 `setState`로 상태를 loading으로 바꾸고 요청 횟수를 1 올립니다. 이때 화면이 한 번 다시 그려져 로딩 표시가 보입니다. `await fetchNoticeMock()`에서 2초를 기다리는 동안 화면은 멈추지 않습니다. 기다림이 끝나면 결과에 따라 success 또는 failure로 바꿉니다.

**오류 처리**  
`try`/`catch`로 감싸서 `fetchNoticeMock()`이 던진 예외를 잡고 failure 상태와 오류 문구를 저장합니다. 결과를 반영하기 전에 `if (!mounted) return;`으로 화면이 아직 남아 있는지 확인합니다. 기다리는 사이에 화면이 닫혔으면 `setState`를 부르지 않게 하려는 것입니다. 재시도하면 loading으로 바꿀 때 이전 오류 문구를 지웁니다.

**검증의 한계**  
가짜 서비스라 실제 네트워크의 시간 초과나 HTTP 상태 코드는 확인하지 못했습니다. 성공과 실패가 무작위라 같은 결과를 원하는 때에 다시 만들 수 없습니다. 자동 테스트는 앱이 뜨는지만 보는 smoke 테스트 하나뿐이고, AC 확인은 직접 실행으로만 했습니다.

## 6. 교재 이해 확인

**동시성과 병렬성**  
동시성은 한 실행 흐름이 여러 작업을 번갈아 처리해서 동시에 진행되는 것처럼 보이게 하는 것이고, 병렬성은 여러 코어가 실제로 같은 순간에 각자 작업을 처리하는 것입니다. Dart의 이벤트 루프는 동시성이지 병렬성이 아닙니다.

**공지 요청에 Future가 맞는 이유**  
공지 요청은 한 번 보내고 한 번 결과(공지 또는 오류)를 받으면 끝납니다. 값이 하나만 오는 비동기 작업이라 Future가 맞습니다. Stream은 실시간 알림처럼 값이 계속 여러 번 오는 경우에 씁니다.

**async와 isolate**  
함수에 `async`를 붙여도 그 안의 계산이 다른 isolate로 옮겨 가지 않습니다. 같은 isolate의 이벤트 루프에서 실행되므로, 큰 반복문 같은 CPU 계산은 `async` 안에 있어도 화면을 멈추게 할 수 있습니다. 그런 계산은 `Isolate.run()`이나 `compute()`로 따로 떼어야 합니다. 이번 공지 요청은 계산이 아니라 기다림이라 `async`/`await`로 충분합니다.

StreamController와 isolate 예제는 선택 활동이라 실행하지 않았습니다.

## 7. 저장소와 commit

- 저장소: https://github.com/chuns3hun/week06_notice_lab
- 처음 제출 commit: [498e3d2](https://github.com/chuns3hun/week06_notice_lab/commit/498e3d2)

## 8. 제출 후 보완 (2026-11-30)

- 웹에서 README를 고치면서 빠졌던 항목(AC1~AC5 관측, 도구 계약과 analyze 종료 코드, 교재 이해 확인, 내 설명)을 다시 정리했습니다.
- AC는 수업 기준표에 맞춰 다시 확인했고, 화면 5장을 `screenshots/`에 넣었습니다.
- A/B 비교는 기록이 없어 "기록 없음"으로 바꿨습니다.
- `lib/main.dart`에 PC에서만 고쳐 두고 올리지 않았던 `if (!mounted) return;` 두 줄을 같이 올렸습니다. 주석의 AC 번호(AC4 → AC5)도 맞췄습니다.
