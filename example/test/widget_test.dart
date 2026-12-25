import 'dart:convert';

import 'package:example/main.dart';
import 'package:example/src/configs/app_configs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:u_translator/u_translator.dart';

Finder _shown(String text) => find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText() == text,
    );

void main() {
  setUp(
    () => UTranslator.instance.init(
      outputLanguage: kOutputLanguage,
      client: MockClient((request) async {
        final to = request.url.queryParameters['tl'];
        final text = request.bodyFields['q']!;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              [
                ['$to:$text', text],
              ],
              null,
              'en',
            ]),
          ),
          200,
        );
      }),
    ),
  );

  testWidgets('translates what is typed', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField).at(2), 'Hello');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('vi:Hello'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), '');
    await tester.pumpAndSettle();
    expect(find.text('vi:Hello'), findsNothing);
  });

  testWidgets('shows a sentence in each way', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Sentence').last);
    await tester.pumpAndSettle();
    final bar = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(bar.currentIndex, 1);
    expect(_shown(kSentence), findsOneWidget);
    expect(_shown('vi:$kSentence'), findsNWidgets(3));
    expect(_shown('(en) vi:$kSentence'), findsOneWidget);
  });
}
