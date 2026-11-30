import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week05_state_lab/main.dart';

void main() {
  testWidgets('AC1 첫 화면은 완료 1 / 남은 2로 시작한다', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('완료 1 / 남은 2'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('AC2 항목을 한 번 누르면 상태와 개수가 같이 바뀐다', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Flutter 위젯 복습'));
    await tester.pump();

    expect(find.text('완료 2 / 남은 1'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets('AC3 같은 항목을 다시 누르면 처음 값으로 돌아온다', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Flutter 위젯 복습'));
    await tester.pump();
    await tester.tap(find.text('Flutter 위젯 복습'));
    await tester.pump();

    expect(find.text('완료 1 / 남은 2'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
