import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:u_translator/u_translator.dart';

/// The requests, each waits until the test answers it.
class _Google {
  final requests =
      <({String text, String to, Completer<http.Response> done})>[];

  Future<void> init() => UTranslator.instance.init(
        outputLanguage: 'vi',
        client: MockClient((request) {
          final done = Completer<http.Response>();
          requests.add(
            (
              text: request.bodyFields['q']!,
              to: request.url.queryParameters['tl']!,
              done: done,
            ),
          );
          return done.future;
        }),
      );

  /// Answers request [index] with `<language>:<text>`, or refuses it.
  void answer(int index, {int status = 200}) {
    final request = requests[index];
    final body = jsonEncode([
      [
        ['${request.to}:${request.text}', request.text],
      ],
      null,
      'en',
    ]);
    request.done.complete(http.Response(body, status));
  }
}

/// The text on the screen. `find.text` also finds the [UTranslatorText] itself,
/// which is a [Text] with the original.
Finder _shown(String text) => find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText() == text,
    );

void main() {
  late _Google google;

  setUp(() async {
    google = _Google();
    await google.init();
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
        Directionality(textDirection: TextDirection.ltr, child: child),
      );

  Widget builder(String text, {String? to, String from = 'auto'}) =>
      UTranslatorBuilder(
        text: text,
        from: from,
        to: to,
        onTranslatedBuilder: (_, translatedText) => Text(translatedText),
      );

  testWidgets('shows the original, then the translation', (tester) async {
    await pump(tester, builder('Hello', to: 'fr'));
    expect(_shown('Hello'), findsOneWidget);

    google.answer(0);
    await tester.pumpAndSettle();
    expect(_shown('fr:Hello'), findsOneWidget);
  });

  testWidgets('a rebuild does not ask again', (tester) async {
    await pump(tester, builder('Hello'));
    google.answer(0);
    await tester.pumpAndSettle();

    await pump(tester, builder('Hello'));
    await pump(tester, builder('Hello'));
    expect(_shown('vi:Hello'), findsOneWidget);
    expect(google.requests, hasLength(1));
  });

  testWidgets('a failure keeps the original', (tester) async {
    await pump(tester, builder('Hello'));
    google.answer(0, status: 429);
    await tester.pumpAndSettle();
    expect(_shown('Hello'), findsOneWidget);
  });

  testWidgets('a new text never shows the old translation', (tester) async {
    await pump(tester, builder('One'));
    await pump(tester, builder('Two'));
    expect(_shown('Two'), findsOneWidget);

    google.answer(1);
    await tester.pumpAndSettle();
    expect(_shown('vi:Two'), findsOneWidget);

    // The first answer comes last.
    google.answer(0);
    await tester.pumpAndSettle();
    expect(_shown('vi:Two'), findsOneWidget);

    await pump(tester, builder('Three'));
    expect(_shown('Three'), findsOneWidget);
    google.answer(2);
    await tester.pumpAndSettle();
  });

  testWidgets('new languages ask again', (tester) async {
    await pump(tester, builder('Hello', to: 'fr'));
    google.answer(0);
    await tester.pumpAndSettle();

    await pump(tester, builder('Hello', to: 'de'));
    google.answer(1);
    await tester.pumpAndSettle();
    expect(_shown('de:Hello'), findsOneWidget);

    await pump(tester, builder('Hello', to: 'de', from: 'en'));
    expect(google.requests, hasLength(3));
    google.answer(2);
    await tester.pumpAndSettle();
  });

  testWidgets('a const widget follows the output language', (tester) async {
    await pump(
      tester,
      const Column(
        children: [
          UTranslatorText('Hello'),
          UTranslatorText('Bye', to: 'de'),
        ],
      ),
    );
    google
      ..answer(0)
      ..answer(1);
    await tester.pumpAndSettle();

    UTranslator.instance.setOutputLanguage('fr');
    await tester.pump();
    // The text with its own language is not asked again.
    expect(google.requests, hasLength(3));
    google.answer(2);
    await tester.pumpAndSettle();
    expect(_shown('fr:Hello'), findsOneWidget);
    expect(_shown('de:Bye'), findsOneWidget);

    UTranslator.instance.setOutputLanguage(null);
    await tester.pumpAndSettle();
    expect(_shown('Hello'), findsOneWidget);
  });

  testWidgets('an answer after the widget is gone is ignored', (tester) async {
    await pump(tester, builder('Hello'));
    await pump(tester, const SizedBox());
    google.answer(0);
    await tester.pumpAndSettle();

    UTranslator.instance.setOutputLanguage('fr');
    await tester.pumpAndSettle();
    expect(google.requests, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Text.translate keeps the look and the key', (tester) async {
    final key = GlobalKey();
    const style = TextStyle(fontSize: 20);
    await pump(
      tester,
      Text(
        'Hello',
        key: key,
        style: style,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
        semanticsLabel: 'Greeting',
      ).translate(to: 'fr'),
    );
    google.answer(0);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(key), findsOneWidget);
    final text = tester.widget<Text>(find.text('fr:Hello'));
    expect(text.style, style);
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.textAlign, TextAlign.end);
    expect(text.semanticsLabel, 'Greeting');
  });

  test('Text.rich comes back as it is', () {
    const rich = Text.rich(TextSpan(text: 'Hello'));
    expect(rich.translate(to: 'fr'), same(rich));
  });
}
