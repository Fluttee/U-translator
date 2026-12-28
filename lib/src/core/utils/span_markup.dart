import 'package:flutter/widgets.dart';

/// Writes a span as one text for the service, and reads the answer back.
///
/// Each piece gets a numbered tag, `<a i=0>Read the </a><a i=1>terms</a>`, so
/// the service sees whole sentences and can move the pieces around.
class SpanMarkup {
  /// Reads the pieces of [span].
  SpanMarkup(this.span) {
    _collect(span, null, null, null);
    text = _write();
  }

  /// Google sometimes leaves out the last closing tag, or writes one twice.
  static final _piece = RegExp(r'<a i=(\d+)>(.*?)(?:</a>|$)', dotAll: true);
  static final _anyTag = RegExp(r'<\s*/?\s*a\b', caseSensitive: false);

  /// The original
  final InlineSpan span;

  /// What to send to the service. Without tags if there is only one piece.
  late final String text;

  /// The pieces with the style of their parents: a [TextSpan] with a text and
  /// no children, or another span, such as a [WidgetSpan].
  final List<InlineSpan> _pieces = [];

  /// The style around each piece that is not a [TextSpan]: it sets the
  /// place and the scale of a widget.
  final Map<int, TextStyle?> _stylesAround = {};

  void _collect(
    InlineSpan span,
    TextStyle? parentStyle,
    Locale? parentLocale,
    bool? parentSpellOut,
  ) {
    if (span is! TextSpan) {
      _stylesAround[_pieces.length] = parentStyle;
      _pieces.add(span);
      return;
    }

    final style = parentStyle?.merge(span.style) ?? span.style;
    final locale = span.locale ?? parentLocale;
    final spellOut = span.spellOut ?? parentSpellOut;
    final text = span.text;
    if (text != null && text.isNotEmpty) {
      _pieces.add(_copy(span, text, style, locale, spellOut));
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      _collect(child, style, locale, spellOut);
    }
  }

  static TextSpan _copy(
    TextSpan span,
    String text,
    TextStyle? style,
    Locale? locale,
    bool? spellOut,
  ) =>
      TextSpan(
        text: text,
        style: style,
        recognizer: span.recognizer,
        mouseCursor: span.mouseCursor,
        onEnter: span.onEnter,
        onExit: span.onExit,
        semanticsLabel: span.semanticsLabel,
        locale: locale,
        spellOut: spellOut,
      );

  static TextSpan _translated(TextSpan piece, String text) =>
      _copy(piece, text, piece.style, piece.locale, piece.spellOut);

  String _write() {
    final texts = _pieces.whereType<TextSpan>().map((piece) => piece.text!);
    if (texts.every((text) => text.trim().isEmpty)) {
      return '';
    }
    if (_pieces.length == 1) {
      return texts.single;
    }

    final markup = StringBuffer();
    for (final (index, piece) in _pieces.indexed) {
      final text = piece is TextSpan ? _escape(piece.text!) : '';
      markup.write('<a i=$index>$text</a>');
    }
    return markup.toString();
  }

  /// The service sends these back as plain characters.
  static String _escape(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  /// The span with the [answer] of the service, in the order of the answer.
  ///
  /// Null if the service broke a tag, or lost a link or a widget.
  InlineSpan? read(String answer) {
    if (_pieces.length == 1) {
      final piece = _pieces.single as TextSpan;
      return _translated(piece, answer);
    }

    final children = <InlineSpan>[];
    final found = <int>{};

    void addText(String text) {
      if (text.isNotEmpty) {
        children.add(TextSpan(text: text));
      }
    }

    var end = 0;
    for (final match in _piece.allMatches(answer)) {
      final between = answer.substring(end, match.start).replaceAll('</a>', '');
      final index = int.parse(match[1]!);
      final text = match[2]!;
      end = match.end;

      if (index >= _pieces.length ||
          between.contains(_anyTag) ||
          text.contains(_anyTag)) {
        return null;
      }

      addText(between);
      final piece = _pieces[index];
      if (piece is TextSpan) {
        if (text.isNotEmpty) {
          children.add(_translated(piece, text));
          if (text.trim().isNotEmpty) {
            found.add(index);
          }
        }
      } else {
        // The same widget cannot be there twice.
        if (!found.add(index)) {
          return null;
        }
        children.add(
          TextSpan(style: _stylesAround[index], children: [piece]),
        );
        addText(text);
      }
    }

    final rest = answer.substring(end).replaceAll('</a>', '');
    if (rest.contains(_anyTag)) {
      return null;
    }
    addText(rest);

    for (final (index, piece) in _pieces.indexed) {
      final needed = piece is! TextSpan ||
          (piece.recognizer != null && piece.text!.trim().isNotEmpty);
      if (needed && !found.contains(index)) {
        return null;
      }
    }

    return TextSpan(style: span.style, children: children);
  }
}
