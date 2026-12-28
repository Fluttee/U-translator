import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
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

  /// Answers request [index] with [text] or `<language>:<text>`, or refuses it.
  void answer(int index, {int status = 200, String? text}) {
    final request = requests[index];
    final body = jsonEncode([
      [
        [text ?? '${request.to}:${request.text}', request.text],
      ],
      null,
      'en',
    ]);
    request.done.complete(http.Response.bytes(utf8.encode(body), status));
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

  group('spans', () {
    const bold = TextStyle(fontWeight: FontWeight.bold);
    const big = TextStyle(fontSize: 30);

    /// The pieces with a text on the screen
    List<TextSpan> pieces(WidgetTester tester) {
      final result = <TextSpan>[];
      tester.widget<RichText>(find.byType(RichText).first).text.visitChildren(
        (span) {
          if (span is TextSpan && span.text != null) {
            result.add(span);
          }
          return true;
        },
      );
      return result;
    }

    TextSpan terms(GestureRecognizer link) => TextSpan(
          style: big,
          children: [
            const TextSpan(text: 'Read '),
            TextSpan(text: 'A & B', style: bold, recognizer: link),
            const TextSpan(text: ' now'),
          ],
        );

    testWidgets('the pieces move and keep their look', (tester) async {
      final link = TapGestureRecognizer();
      addTearDown(link.dispose);
      await pump(tester, Text.rich(terms(link)).translate(to: 'fr'));
      expect(_shown('Read A & B now'), findsOneWidget);
      expect(
        google.requests.single.text,
        '<a i=0>Read </a><a i=1>A &amp; B</a><a i=2> now</a>',
      );

      google.answer(0, text: '<a i=1>A & B</a> <a i=2>x</a><a i=0>y</a>');
      await tester.pumpAndSettle();
      expect(_shown('A & B xy'), findsOneWidget);
      final first = pieces(tester).first;
      expect(first.recognizer, link);
      expect(first.style, big.merge(bold));
    });

    testWidgets('a new recognizer does not ask again', (tester) async {
      final one = TapGestureRecognizer();
      final two = TapGestureRecognizer();
      addTearDown(one.dispose);
      addTearDown(two.dispose);
      await pump(tester, UTranslatorText.rich(terms(one)));
      google.answer(0, text: '<a i=0>x</a><a i=1>link</a>');
      await tester.pumpAndSettle();
      await pump(tester, UTranslatorText.rich(terms(two)));
      expect(_shown('xlink'), findsOneWidget);
      expect(pieces(tester).last.recognizer, two);
      expect(google.requests, hasLength(1));
    });

    testWidgets('a broken answer keeps the original', (tester) async {
      final link = TapGestureRecognizer();
      addTearDown(link.dispose);
      for (final (index, answer) in [
        '<a i=0>x</a><a i=1></a><a i=2>y</a>',
        '<a i=0>x</a><a i=2>y</a>',
        '<a i=0>x</a><a của i=1>y</a><a i=2>z</a>',
        '<a i=0>x</a><a i=1>y</a><a i=9>z</a>',
        '<a i=0>x</a><a i=1>y</a><a i=2>z</a',
        '<a i=0>x</a><a i=1>y<a i=2>z</a>',
        'x y z',
      ].indexed) {
        await UTranslator.instance.clearCache();
        await pump(
          tester,
          UTranslatorText.rich(terms(link), key: ValueKey(index)),
        );
        google.answer(index, text: answer);
        await tester.pumpAndSettle();
        expect(_shown('Read A & B now'), findsOneWidget, reason: answer);
      }
    });

    testWidgets('a closing tag can be missing at the end or twice',
        (tester) async {
      final link = TapGestureRecognizer();
      addTearDown(link.dispose);
      await pump(tester, UTranslatorText.rich(terms(link)));
      google.answer(0, text: '<a i=1>x</a></a><a i=0>y</a><a i=2>z');
      await tester.pumpAndSettle();
      expect(_shown('xyz'), findsOneWidget);
    });

    testWidgets('a widget stays in the text, once', (tester) async {
      const icon = SizedBox(width: 8, height: 8, key: Key('icon'));
      const span = TextSpan(
        text: 'Tap ',
        children: [WidgetSpan(child: icon), TextSpan(text: ' to add')],
      );
      await pump(tester, const UTranslatorText.rich(span));
      google.answer(0, text: '<a i=2>Add: </a><a i=1></a><a i=0> tap</a>');
      await tester.pumpAndSettle();
      expect(_shown('Add: \uFFFC tap'), findsOneWidget);
      expect(find.byKey(const Key('icon')), findsOneWidget);

      await UTranslator.instance.clearCache();
      await pump(tester, const UTranslatorText.rich(span, to: 'fr'));
      google.answer(1, text: '<a i=1></a><a i=0>x</a><a i=1></a>');
      await tester.pumpAndSettle();
      expect(_shown('Tap \uFFFC to add'), findsOneWidget);
    });

    testWidgets('pieces keep what their parents give', (tester) async {
      const icon = WidgetSpan(child: SizedBox());
      await pump(
        tester,
        const UTranslatorText.rich(
          TextSpan(
            children: [
              TextSpan(
                style: big,
                locale: Locale('en'),
                spellOut: true,
                children: [TextSpan(text: 'Hello'), icon],
              ),
            ],
          ),
        ),
      );
      google.answer(0, text: '<a i=0>Chào</a><a i=1></a>');
      await tester.pumpAndSettle();
      final piece = pieces(tester).single;
      expect(piece.text, 'Chào');
      expect(piece.locale, const Locale('en'));
      expect(piece.spellOut, isTrue);

      // visitChildren leaves out a span without a text.
      TextStyle? around;
      bool look(InlineSpan span) {
        if (span is TextSpan && (span.children?.contains(icon) ?? false)) {
          around = span.style;
        }
        return span.visitDirectChildren(look);
      }

      look(tester.widget<RichText>(find.byType(RichText)).text);
      expect(around, big);
    });

    testWidgets('one piece is sent without tags', (tester) async {
      await pump(
        tester,
        const Text.rich(
          TextSpan(style: big, children: [TextSpan(text: 'a < b')]),
        ).translate(),
      );
      expect(google.requests.single.text, 'a < b');
      google.answer(0);
      await tester.pumpAndSettle();
      expect(_shown('vi:a < b'), findsOneWidget);
      expect(pieces(tester).single.style, big);
    });

    testWidgets('no text, no request', (tester) async {
      await pump(
        tester,
        const UTranslatorText.rich(
          TextSpan(text: ' ', children: [WidgetSpan(child: SizedBox())]),
        ),
      );
      await tester.pumpAndSettle();
      expect(google.requests, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RichText.translate keeps the look', (tester) async {
      await pump(
        tester,
        RichText(
          text: const TextSpan(text: 'Hello', style: big),
          maxLines: 2,
          textAlign: TextAlign.end,
        ).translate(to: 'fr'),
      );
      google.answer(0);
      await tester.pumpAndSettle();
      expect(_shown('fr:Hello'), findsOneWidget);
      final text = tester.widget<RichText>(find.byType(RichText));
      expect(text.maxLines, 2);
      expect(text.textAlign, TextAlign.end);
    });
  });
}
