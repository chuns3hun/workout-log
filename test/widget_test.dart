import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:workout_log/main.dart';

// 하단 내비게이션 바에서 지정한 탭으로 이동한다.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

// 기록 탭으로 이동해 종목을 고르고 무게·횟수를 입력한 뒤 기록 버튼을 누른다.
Future<void> recordSet(
  WidgetTester tester, {
  required String exercise,
  required String weight,
  required String reps,
}) async {
  await tapTab(tester, '기록');

  final chip = find.widgetWithText(ChoiceChip, exercise);
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await tester.pump();

  await tester.enterText(find.widgetWithText(TextField, '무게 (kg)'), weight);
  await tester.enterText(find.widgetWithText(TextField, '횟수'), reps);

  // 입력칸에 남은 커서 손잡이가 기록 버튼을 가리지 않게 포커스를 뺀다.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();

  final button = find.widgetWithText(ElevatedButton, '기록');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      WorkoutStorage.recordsKey: jsonEncode(
        sampleRecords().map((r) => r.toJson()).toList(),
      ),
    });
    await WorkoutStorage.init();
  });
  testWidgets('AC1 가슴 12세트 중 8세트를 했으면 4세트 남음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('8 / 12세트'), findsOneWidget);
    expect(find.text('4세트 남음'), findsOneWidget);
  });

  testWidgets('AC2 순서와 상관없이 가슴 종목을 기록하면 남은 세트가 1 줄어듦', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    await recordSet(tester, exercise: '덤벨 프레스 (가슴)', weight: '24', reps: '10');
    await tapTab(tester, '홈');

    expect(find.text('9 / 12세트'), findsOneWidget);
    expect(find.text('3세트 남음'), findsOneWidget);
  });

  testWidgets('AC4 잘못된 횟수는 저장되지 않음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    for (final reps in ['', '0', 'abc', '101']) {
      await recordSet(
        tester,
        exercise: '덤벨 프레스 (가슴)',
        weight: '24',
        reps: reps,
      );

      expect(find.text('횟수를 올바르게 입력하세요'), findsOneWidget);
      await tapTab(tester, '홈');
      expect(find.text('4세트 남음'), findsOneWidget);
    }
  });

  testWidgets('F2 기록하면 횟수 칸만 비워지고 무게는 남음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    await recordSet(tester, exercise: '덤벨 프레스 (가슴)', weight: '24', reps: '10');

    final weightField = tester.widget<TextField>(
      find.widgetWithText(TextField, '무게 (kg)'),
    );
    final repsField = tester.widget<TextField>(
      find.widgetWithText(TextField, '횟수'),
    );
    expect(weightField.controller!.text, '24');
    expect(repsField.controller!.text, isEmpty);
  });

  testWidgets('AC7 기록이 있는 종목을 고르면 직전 기록이 보임', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    final chip = find.widgetWithText(ChoiceChip, '벤치프레스 (가슴)');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();

    expect(find.text('직전 기록: 60kg × 10회'), findsOneWidget);
  });

  testWidgets('AC8 기록이 없는 종목은 직전 기록 없음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    final chip = find.widgetWithText(ChoiceChip, '덤벨 프레스 (가슴)');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();

    expect(find.text('직전 기록 없음'), findsOneWidget);
  });

  testWidgets('AC9 기록을 저장하면 직전 기록이 방금 기록으로 바뀜', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    await recordSet(
      tester,
      exercise: '덤벨 프레스 (가슴)',
      weight: '22.5',
      reps: '12',
    );

    expect(find.text('직전 기록: 22.5kg × 12회'), findsOneWidget);
  });

  testWidgets('AC6 목표보다 많이 하면 목표 달성, 음수 없음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('10 / 9세트'), findsOneWidget);
    expect(find.text('목표 달성'), findsOneWidget);
    expect(find.textContaining('-'), findsNothing);
  });

  testWidgets('F5 목표를 변경하면 홈 탭의 남은 세트가 바로 다시 계산됨', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    // 초기 상태: 가슴 8/12세트, 4세트 남음
    expect(find.text('8 / 12세트'), findsOneWidget);
    expect(find.text('4세트 남음'), findsOneWidget);

    // 목표 설정 탭 열기
    await tapTab(tester, '목표 설정');

    expect(find.text('주간 목표 설정'), findsOneWidget);

    // 가슴 목표를 10으로 변경
    final chestInput = find.byKey(const ValueKey('goal_input_가슴'));
    await tester.ensureVisible(chestInput);
    await tester.enterText(chestInput, '10');
    await tester.pump();

    // 저장 버튼 누르기
    final saveButton = find.widgetWithText(ElevatedButton, '저장');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // 홈 탭으로 돌아오고 남은 세트가 즉시 다시 계산됨 (10 - 8 = 2)
    await tapTab(tester, '홈');
    expect(find.text('8 / 10세트'), findsOneWidget);
    expect(find.text('2세트 남음'), findsOneWidget);
  });

  testWidgets('F5 잘못된 목표값(1 미만, 50 초과, 빈칸, 문자)은 저장되지 않고 안내 문구 표시', (
    tester,
  ) async {
    await tester.pumpWidget(const WorkoutLogApp());

    await tapTab(tester, '목표 설정');

    final chestInput = find.byKey(const ValueKey('goal_input_가슴'));
    final saveButton = find.widgetWithText(ElevatedButton, '저장');

    for (final invalid in ['0', '51', '', 'abc']) {
      await tester.ensureVisible(chestInput);
      await tester.enterText(chestInput, invalid);
      await tester.pump();

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      // 안내 문구 확인 및 화면이 유지되는지 확인
      expect(find.text('1 이상 50 이하 숫자를 입력하세요'), findsOneWidget);
      expect(find.text('주간 목표 설정'), findsOneWidget);
    }
  });

  testWidgets('F5 저장하지 않고 홈 탭으로 이동하면 기존 목표 유지', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    // 초기 상태 확인
    expect(find.text('8 / 12세트'), findsOneWidget);
    expect(find.text('4세트 남음'), findsOneWidget);

    // 목표 설정 탭 진입 후 가슴 목표를 15로 수정
    await tapTab(tester, '목표 설정');

    final chestInput = find.byKey(const ValueKey('goal_input_가슴'));
    await tester.ensureVisible(chestInput);
    await tester.enterText(chestInput, '15');
    await tester.pump();

    // 저장하지 않고 홈 탭으로 이동
    await tapTab(tester, '홈');

    // 홈 화면에서 기존 목표(12)와 남은 세트(4)가 그대로 유지됨
    expect(find.text('주간 목표 설정'), findsNothing);
    expect(find.text('8 / 12세트'), findsOneWidget);
    expect(find.text('4세트 남음'), findsOneWidget);
    expect(find.text('8 / 15세트'), findsNothing);
  });

  testWidgets('AC10 이번 주 남은 세트 합계가 기록하면 같이 줄어듦', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    // 가슴 4 + 등 12 + 하체 0(목표 초과) + 어깨 9 + 팔 6
    expect(find.text('31세트'), findsOneWidget);

    await recordSet(tester, exercise: '덤벨 프레스 (가슴)', weight: '24', reps: '10');
    await tapTab(tester, '홈');

    expect(find.text('30세트'), findsOneWidget);
  });

  testWidgets('F3 새 종목을 추가하면 기록 탭 칩에 나타나고 골라서 세트를 기록할 수 있음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    // 종목 추가 화면 열기
    final addExerciseBtn = find.widgetWithText(TextButton, '종목 추가');
    await tester.ensureVisible(addExerciseBtn);
    await tester.tap(addExerciseBtn);
    await tester.pumpAndSettle();

    expect(find.text('종목 추가'), findsOneWidget);

    // 종목 이름 입력 (앞뒤 공백 포함 테스트)
    final nameInput = find.byKey(const ValueKey('exercise_name_input'));
    await tester.ensureVisible(nameInput);
    await tester.enterText(nameInput, '  인클라인 벤치프레스  ');
    await tester.pump();

    // 부위는 기본 '가슴' 상태에서 추가 버튼 탭
    final saveButton = find.widgetWithText(ElevatedButton, '추가');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // 첫 화면으로 돌아오고 공백이 제거된 칩이 나타남
    expect(find.widgetWithText(AppBar, '종목 추가'), findsNothing);
    final newChip = find.widgetWithText(ChoiceChip, '인클라인 벤치프레스 (가슴)');
    expect(newChip, findsOneWidget);

    // 추가한 종목으로 세트 기록
    await recordSet(
      tester,
      exercise: '인클라인 벤치프레스 (가슴)',
      weight: '50',
      reps: '10',
    );

    // 직전 기록 표시 확인
    expect(find.text('직전 기록: 50kg × 10회'), findsOneWidget);

    // 홈 탭에서 가슴 세트가 8 -> 9로 증가, 3세트 남음 확인
    await tapTab(tester, '홈');
    expect(find.text('9 / 12세트'), findsOneWidget);
    expect(find.text('3세트 남음'), findsOneWidget);
  });

  testWidgets('F3 이름이 비어 있거나 이미 있는 이름이면 추가되지 않고 안내 표시', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    final addExerciseBtn = find.widgetWithText(TextButton, '종목 추가');
    await tester.ensureVisible(addExerciseBtn);
    await tester.tap(addExerciseBtn);
    await tester.pumpAndSettle();

    final nameInput = find.byKey(const ValueKey('exercise_name_input'));
    final saveButton = find.widgetWithText(ElevatedButton, '추가');

    // 1) 빈칸(공백) 입력
    for (final emptyText in ['', '   ']) {
      await tester.ensureVisible(nameInput);
      await tester.enterText(nameInput, emptyText);
      await tester.pump();

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      expect(find.text('종목 이름을 입력하세요'), findsOneWidget);
      expect(find.text('종목 추가'), findsOneWidget);
    }

    // 2) 이미 등록된 이름 (공백 포함)
    for (final duplicateText in ['벤치프레스', '  벤치프레스  ']) {
      await tester.ensureVisible(nameInput);
      await tester.enterText(nameInput, duplicateText);
      await tester.pump();

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      expect(find.text('이미 등록된 종목입니다'), findsOneWidget);
      expect(find.text('종목 추가'), findsOneWidget);
    }
  });

  testWidgets('F3 종목 추가 화면에서 저장하지 않고 뒤로 가기로 나오면 추가되지 않음', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    final addExerciseBtn = find.widgetWithText(TextButton, '종목 추가');
    await tester.ensureVisible(addExerciseBtn);
    await tester.tap(addExerciseBtn);
    await tester.pumpAndSettle();

    final nameInput = find.byKey(const ValueKey('exercise_name_input'));
    await tester.ensureVisible(nameInput);
    await tester.enterText(nameInput, '디클라인 벤치프레스');
    await tester.pump();

    // 저장하지 않고 BackButton 탭
    final backButton = find.byType(BackButton);
    await tester.ensureVisible(backButton);
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // 첫 화면에서 해당 칩이 없음을 확인
    expect(find.widgetWithText(AppBar, '종목 추가'), findsNothing);
    expect(find.textContaining('디클라인 벤치프레스'), findsNothing);
  });

  // 화면은 DateTime.now() 기준이라 날짜를 바꿀 수 없어서, 주 시작 계산과 비교만 따로 확인한다.
  test('AC3 지난주 일요일 기록은 이번 주에 들어가지 않음', () {
    final monday = DateTime(2026, 11, 16, 9);
    final start = startOfWeek(monday);
    expect(start, DateTime(2026, 11, 16));

    // doneSets는 !date.isBefore(start)인 기록만 센다.
    final lastSunday = DateTime(2026, 11, 15, 23, 30);
    expect(lastSunday.isBefore(start), isTrue);
    expect(monday.isBefore(start), isFalse);

    // 같은 주 일요일 밤에도 시작은 월요일이다.
    expect(startOfWeek(DateTime(2026, 11, 22, 23, 59)), DateTime(2026, 11, 16));
  });

  testWidgets('F6 처음 실행 시 기록이 없으면 빈 상태(0세트)로 시작함', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await WorkoutStorage.init();

    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('0 / 12세트'), findsNWidgets(2)); // 가슴, 등 각각 0/12
    expect(find.text('12세트 남음'), findsNWidgets(2)); // 가슴, 등 각각 12세트 남음
    expect(find.text('48세트'), findsOneWidget); // 12+12+9+9+6 = 48
  });

  testWidgets('F6 세트 기록 저장 후 앱 재시작 시 세트 기록 및 남은 세트가 유지됨', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await WorkoutStorage.init();

    await tester.pumpWidget(const WorkoutLogApp());
    expect(find.text('0 / 12세트'), findsNWidgets(2));

    await recordSet(tester, exercise: '벤치프레스 (가슴)', weight: '60', reps: '10');
    await tapTab(tester, '홈');
    expect(find.text('1 / 12세트'), findsOneWidget);
    expect(find.text('11세트 남음'), findsOneWidget);

    await tester.pumpWidget(Container());
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('1 / 12세트'), findsOneWidget);
    expect(find.text('11세트 남음'), findsOneWidget);

    await tapTab(tester, '기록');
    final chip = find.widgetWithText(ChoiceChip, '벤치프레스 (가슴)');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
    expect(find.text('직전 기록: 60kg × 10회'), findsOneWidget);
  });

  testWidgets('F6 목표 변경 후 앱 재시작 시 변경된 목표가 유지됨', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await WorkoutStorage.init();

    await tester.pumpWidget(const WorkoutLogApp());

    await tapTab(tester, '목표 설정');

    final chestInput = find.byKey(const ValueKey('goal_input_가슴'));
    await tester.ensureVisible(chestInput);
    await tester.enterText(chestInput, '15');
    await tester.pump();

    final saveButton = find.widgetWithText(ElevatedButton, '저장');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    await tapTab(tester, '홈');
    expect(find.text('0 / 15세트'), findsOneWidget);

    await tester.pumpWidget(Container());
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('0 / 15세트'), findsOneWidget);
    expect(find.text('15세트 남음'), findsOneWidget);
  });

  testWidgets('F6 종목 추가 후 앱 재시작 시 추가된 종목이 유지됨', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await WorkoutStorage.init();

    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    final addExerciseBtn = find.widgetWithText(TextButton, '종목 추가');
    await tester.ensureVisible(addExerciseBtn);
    await tester.tap(addExerciseBtn);
    await tester.pumpAndSettle();

    final nameInput = find.byKey(const ValueKey('exercise_name_input'));
    await tester.ensureVisible(nameInput);
    await tester.enterText(nameInput, '딥스');
    await tester.pump();

    final saveButton = find.widgetWithText(ElevatedButton, '추가');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, '딥스 (가슴)'), findsOneWidget);

    await tester.pumpWidget(Container());
    await tester.pumpWidget(const WorkoutLogApp());
    await tapTab(tester, '기록');

    expect(find.widgetWithText(ChoiceChip, '딥스 (가슴)'), findsOneWidget);
  });

  testWidgets('F6 저장된 JSON 데이터가 손상되어도 에러 없이 기본값으로 시작함', (tester) async {
    SharedPreferences.setMockInitialValues({
      WorkoutStorage.recordsKey: 'invalid-json{',
      WorkoutStorage.goalsKey: 'invalid-goals{',
      WorkoutStorage.exercisesKey: 'invalid-exercises{',
    });
    await WorkoutStorage.init();

    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('0 / 12세트'), findsNWidgets(2));
    await tapTab(tester, '기록');
    expect(find.text('벤치프레스 (가슴)'), findsOneWidget);
  });

  testWidgets('AC11 세트를 기록하면 기록 버튼 위에 부위와 남은 세트 또는 목표 달성이 표시되고 연속 기록이 가능함', (
    tester,
  ) async {
    // 준비: sampleRecords() 기준 가슴 8/12(4남음), 하체 10/9(목표 달성)
    await tester.pumpWidget(const WorkoutLogApp());

    // 실행 1: 가슴 종목 기록 -> 3세트 남음 안내
    await recordSet(tester, exercise: '덤벨 프레스 (가슴)', weight: '24', reps: '10');

    // 검증 1
    expect(find.text('가슴 1세트 기록 · 3세트 남음'), findsOneWidget);

    // 실행 2: 대기 없이 바로 하체 종목 연속 기록 -> 버튼이 가려지지 않고 목표 달성 안내로 갱신
    await recordSet(tester, exercise: '스쿼트 (하체)', weight: '80', reps: '8');

    // 검증 2
    expect(find.text('하체 1세트 기록 · 목표 달성'), findsOneWidget);
  });

  testWidgets('기록 탭에서 덤벨 프레스 (가슴) 세트를 기록하고 홈 탭으로 전환하면 가슴 카드가 갱신됨', (
    tester,
  ) async {
    await tester.pumpWidget(const WorkoutLogApp());

    // 준비: 초기 홈 탭에서 가슴 8/12세트, 4세트 남음
    expect(find.text('8 / 12세트'), findsOneWidget);
    expect(find.text('4세트 남음'), findsOneWidget);

    // 실행: 기록 탭에서 덤벨 프레스 (가슴) 1세트 기록 후 홈 탭으로 전환
    await recordSet(tester, exercise: '덤벨 프레스 (가슴)', weight: '24', reps: '10');
    await tapTab(tester, '홈');

    // 검증: 가슴 카드 완료 1 증가, 남은 세트 1 감소
    expect(find.text('9 / 12세트'), findsOneWidget);
    expect(find.text('3세트 남음'), findsOneWidget);
  });

  testWidgets('진행률 링은 0%에서 시작하고 부위 목표 초과분은 제외하며 100%를 넘지 않음', (tester) async {
    // 1) 기록이 없으면 0%
    SharedPreferences.setMockInitialValues({});
    await WorkoutStorage.init();
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('이번 주 진행률'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    // 2) 팔(목표 6)만 20세트 기록해도 팔 목표(6)만큼만 반영: (48 - 42) / 48 = 12.5% -> 13%
    final now = DateTime.now();
    final armOverflow = [
      for (var i = 0; i < 20; i++)
        SetRecord(exercise: exercises[7], weight: 15, reps: 12, date: now),
    ];
    SharedPreferences.setMockInitialValues({
      WorkoutStorage.recordsKey: jsonEncode(
        armOverflow.map((r) => r.toJson()).toList(),
      ),
    });
    await WorkoutStorage.init();
    await tester.pumpWidget(Container());
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('13%'), findsOneWidget);
    expect(find.text('42%'), findsNothing);

    // 3) 모든 부위가 목표 이상을 채워도 100%를 넘지 않음
    final allOver = [
      for (var i = 0; i < 15; i++)
        SetRecord(exercise: exercises[0], weight: 60, reps: 10, date: now),
      for (var i = 0; i < 15; i++)
        SetRecord(exercise: exercises[2], weight: 50, reps: 10, date: now),
      for (var i = 0; i < 12; i++)
        SetRecord(exercise: exercises[4], weight: 80, reps: 8, date: now),
      for (var i = 0; i < 12; i++)
        SetRecord(exercise: exercises[6], weight: 30, reps: 10, date: now),
      for (var i = 0; i < 10; i++)
        SetRecord(exercise: exercises[7], weight: 15, reps: 12, date: now),
    ];
    SharedPreferences.setMockInitialValues({
      WorkoutStorage.recordsKey: jsonEncode(
        allOver.map((r) => r.toJson()).toList(),
      ),
    });
    await WorkoutStorage.init();
    await tester.pumpWidget(Container());
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('100%'), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, 1.0);
  });
}
