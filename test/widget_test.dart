import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:number_game/main.dart';

void main() {
  testWidgets('number maze score grows after a valid move', (tester) async {
    await tester.pumpWidget(const NumberMazeApp());

    expect(find.text('Number Maze'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Move right'));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsAtLeastNWidgets(2));
    expect(
      find.text('Every valid step grows your number and score.'),
      findsOneWidget,
    );
  });

  testWidgets('reset returns the game to its starting state', (tester) async {
    await tester.pumpWidget(const NumberMazeApp());

    await tester.tap(find.byTooltip('Move right'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(
      find.text('Move the number through the maze to the green goal.'),
      findsOneWidget,
    );
    expect(find.text('0'), findsNWidgets(2));
  });
}
