import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notes_app/main.dart';

void main() {
  testWidgets('add, edit and delete note', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Список заметок пуст'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Первая заметка');
    await tester.tap(find.text('Сохранить'));
    await tester.pump();

    expect(find.text('Первая заметка'), findsOneWidget);
    expect(find.text('Список заметок пуст'), findsNothing);

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Изменённая заметка');
    await tester.tap(find.text('Обновить'));
    await tester.pump();

    expect(find.text('Изменённая заметка'), findsOneWidget);
    expect(find.text('Первая заметка'), findsNothing);

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pump();

    expect(find.text('Изменённая заметка'), findsNothing);
    expect(find.text('Список заметок пуст'), findsOneWidget);
  });
}
