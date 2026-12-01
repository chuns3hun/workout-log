import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week03_goal_lab/main.dart';

void main() {
  testWidgets('AC1 목표를 입력하고 추가하면 미완료로 목록에 들어가고 입력칸이 비워진다', (tester) async {
    await tester.pumpWidget(const StudyGoalApp());

    await tester.enterText(find.byType(TextField), 'Dart 객체지향');
    await tester.tap(find.text('추가'));
    await tester.pump();

    expect(find.text('Dart 객체지향'), findsOneWidget);
    final tile = tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));
    expect(tile.value, isFalse);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('AC2 공백만 입력하고 추가하면 추가되지 않고 오류 문구가 보인다', (tester) async {
    await tester.pumpWidget(const StudyGoalApp());

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('추가'));
    await tester.pump();

    expect(find.text('목표를 입력하세요'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text('등록된 목표가 없습니다.'), findsOneWidget);
  });

  testWidgets('AC3 체크박스를 누르면 완료로 바뀌고 취소선이 생긴다', (tester) async {
    await tester.pumpWidget(const StudyGoalApp());
    await tester.enterText(find.byType(TextField), 'Dart 객체지향');
    await tester.tap(find.text('추가'));
    await tester.pump();

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    final tile = tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));
    expect(tile.value, isTrue);
    final title = tester.widget<Text>(find.text('Dart 객체지향'));
    expect(title.style!.decoration, TextDecoration.lineThrough);
  });
}
