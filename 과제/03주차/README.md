# 📌 week03_goal_lab - StudyGoal 과제

Flutter를 활용하여 주차별 학습 목표를 등록하고 완료 상태를 관리하는 애플리케이션입니다.

---

## 📄 요구사항 명세 (Feature Context)

상세한 사용자 스토리, 기능 범위, 수용조건(AC)은 아래 문서에서 확인하실 수 있습니다.
👉 **[FEATURE_CONTEXT.md 보러가기](./FEATURE_CONTEXT.md)**

---

## 📸 수용조건(AC) 실행 증거

| AC1: 정상 추가 | AC2: 빈 값 오류 | AC3: 완료 토글 |
| :---: | :---: | :---: |
| ![AC1](evidence/ac1-valid.png) | ![AC2](evidence/ac2-empty.png) | ![AC3](evidence/ac3-complete.png) |

---

## 🛠️ 주요 기능
1. **학습 목표 추가 (`_addGoal`)**: 텍스트를 입력하고 추가 버튼 클릭 시 목록에 미완료 상태로 등록
2. **빈 값 입력 예외 처리**: 공백 입력 시 `"목표를 입력하세요"` 에러 메시지 표시
3. **완료 상태 토글 (`_toggleGoal`)**: 체크박스 클릭 시 텍스트에 취소선 적용 및 상태 전환

---

## 🔗 제출 정보
- **GitHub Repository**: https://github.com/chuns3hun/week03_goal_lab
- **Commit ID**: `d569671` (기능 구현과 AC 증거 화면)
- **요구사항 문서 commit**: `eb5673a` (FEATURE_CONTEXT.md 작성)
- **Commit Message**: `feat: complete study goal acceptance criteria`

---

## 제출 후 보완 (2026-11-30)
- 제출 정보의 commit을 하나로 정리했습니다. 기능과 증거 화면은 `d569671`, 요구사항 문서는 `eb5673a`입니다.
- `test/widget_test.dart`가 프로젝트를 만들 때 들어 있던 카운터 테스트 그대로라 `flutter test`가 실패했습니다. AC1~AC3을 확인하는 테스트로 바꿨습니다.
