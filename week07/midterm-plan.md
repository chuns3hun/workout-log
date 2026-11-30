# MIDTERM_PLAN — 1~7주차 학습 점검과 보완 계획

## 1. 시험 정보 (과제 안내문 기준)
- 범위: 1~7주차
- 형식: 객관식 25문항 + 주관식 5문항, 총 30문항·30점
- 방향: 정의 암기 + 화면·코드·기획 상황에 적용
- 시험일: 8주차 수업 (정확한 날짜·시각은 공지로 재확인)

## 2. 주차별 학습 점검
근거는 본인 GitHub 실습 저장소, 6주차 실습 안내문, 7주차 과제·실습 안내문이다. 6주차 실습 저장소(week6_notice)는 공개 저장소 목록에서 확인하지 못했다. (11/30 추가: 6주차 저장소는 `week06_notice_lab`이라는 이름으로 올라가 있었다. https://github.com/chuns3hun/week06_notice_lab)

| 주차 | 실습 근거 | 핵심 개념 | 스스로 설명 가능? | 약점 |
|---|---|---|---|---|
| 1 | flutter-week1 | Flutter SDK·Git 설치, 환경 변수 Path, `flutter doctor` 항목 의미 | △ | 명령어별 역할 구분 |
| 2 | week2_first_app | `flutter run -d`, `flutter devices`, 첫 commit, NDK 오류 해결 과정 | △ | 오류 원인→행동 설명 |
| 3 | week03_goal_lab | 사용자 스토리, 포함·제외 범위, Given-When-Then AC, `TextEditingController`, `trim()`, `errorText` | ○ | — |
| 4 | week04_widget_lab | Scaffold·AppBar·Row·Column·Expanded·ListView.builder·Card·ListTile 역할, 공식 문서 근거 | △ | Expanded가 필요한 이유 |
| 5 | week05_state_lab | StatefulWidget·setState, 원본 상태 vs 계산값(getter), 상태 소유자, 컨텍스트 패킷, 프롬프트 A/B 비교 | ○ | — |
| 6 | 6주차 실습 안내 (week6_notice), 교재 9.3~9.6 | 이벤트 루프, Future·async·await, loading→success/failure 상태 전환, `mounted` 검사, 중복 요청 방지, 실패 후 재시도, 프롬프트 A/B 비교, 도구 계약, `flutter analyze` 종료 코드, Stream(단일·broadcast), isolate | △ | async와 isolate 구분, Stream |
| 7 | week07 과제·실습, 《플러터 엔지니어링》 6.1~6.2, 13.1~13.3 | 문제·사용자·가치·MVP(필수/보류/제외), 앱 AC(정상·잘못된 입력·빈 상태·실패/재시도), 자료표, AI 제안 검토·인계, 컨텍스트 엔지니어링, 앱 AC와 LAB-AC 구분 | ○ | 실제 실행과 계획 구분 |

○ 설명 가능 / △ 대충 앎 / ✕ 모름 — 현재 표시는 실습 기록을 보고 매긴 **초기 추정값**이다. 아래 복습 질문을 풀어 본 뒤 실제 결과로 고친다.

## 3. 복습 질문 (실제 시험 문제 아님)
1. `flutter doctor`와 `flutter devices`는 각각 무엇을 확인하는가?
2. AC를 Given-When-Then으로 쓰면 무엇이 좋아지는가?
3. 입력값을 `trim()` 하지 않으면 어떤 입력이 통과되는가?
4. Column 안에 ListView를 넣을 때 Expanded가 없으면 어떤 문제가 생기는가?
5. `setState` 없이 리스트에 값을 추가하면 화면은 어떻게 되는가?
6. 완료 개수를 별도 변수로 저장하면 어떤 버그가 생길 수 있는가?
7. MVP의 "보류"와 "제외"는 어떻게 다른가?
8. 외부 요청이 핵심인 앱의 AC에 추가해야 하는 조건 두 가지는?
9. `flutter analyze`의 No issues found가 확인해 주지 않는 것은?
10. AI 응답 코드를 실행하지 않았을 때 문서에 어떻게 기록해야 하는가?
11. 함수에 `async`를 붙이면 계산이 다른 isolate로 옮겨 가는가?
12. 1초 응답을 기다리는 것과 큰 JSON을 계산하는 것은 어떻게 다른가?
13. 요청 중 버튼을 잠그지 않으면 어떤 문제가 생기는가? 어떻게 확인하는가?
14. `await` 뒤에 `mounted`를 검사하는 이유는?
15. broadcast Stream에서 구독 전에 보낸 값은 왜 받지 못하는가?
16. 실패 후 재시도할 때 이전 오류 문구를 지워야 하는 이유는?

## 4. 보완 계획

| 순서 | 할 일 | 산출물 | 완료 기준 |
|---|---|---|---|
| 1 | 6주차 `lib/main.dart`의 `loadNotice()`를 다시 읽고 loading·success·failure 전환을 말로 설명 | 설명 메모 | 복습 질문 11~16 정답 |
| 2 | 복습 질문 16개를 보지 않고 답하기 | 답안 메모 | 채점 후 틀린 번호 기록 |
| 3 | 틀린 질문의 개념을 해당 주차 README·코드로 다시 확인 | 오답 원인 (개념 부족/용어 혼동/해석 실수) | 같은 질문을 다시 풀어 정답 |
| 4 | △ 표시 주차(1·2·4·6)의 용어를 한 줄 정의로 정리 | 용어 정리 | 정의를 보지 않고 말할 수 있음 |
| 5 | 4·5주차 코드를 보고 "이 위젯/상태는 왜 여기 있는가" 설명 | 설명 메모 | 코드 줄마다 역할을 말할 수 있음 |
| 6 | 시험 전날 오답만 다시 풀기 | 최종 오답 목록 | 오답 0개 |

## 5. 위험과 대응
- 6주차 비동기 개념(async·isolate·Stream)이 가장 헷갈리기 쉬움 → 계획 1번을 가장 먼저 한다.
- 다른 과목 시험·발표와 일정이 겹침 → 전날에는 새 내용 대신 오답 재풀이만 한다.
- 공부 시간만 채우고 실력을 확인하지 않음 → 2절의 ○△✕는 복습 질문을 실제로 풀어 본 결과로만 고친다.
