import 'package:flutter/widgets.dart';

import '../u_translator.dart';

/// Builds a widget from a translated text.
typedef OnTranslatedBuilder = Widget Function(
  BuildContext context,
  String translatedText,
);

/// Widget builder that translate the given [text] from [from] language to [to] language if [to] is not null.
///
/// It builds with the original [text] first, and again when the translation
/// is there. If translation fails, the original stays.
///
/// A rebuild does not translate the text again. Only a change of [text],
/// [from] or the output language does.
class UTranslatorBuilder extends StatefulWidget {
  /// Creates a widget that translates [text].
  const UTranslatorBuilder({
    super.key,
    required this.text,
    this.from = 'auto',
    this.to,
    required this.onTranslatedBuilder,
  });

  /// The original text
  final String text;

  /// The language of [text], `auto` to let the service find it
  final String from;

  /// The language to translate to. If null, [UTranslator.outputLanguage].
  final String? to;

  /// Builds the widget from the original, then from the translated text
  final OnTranslatedBuilder onTranslatedBuilder;

  @override
  State<UTranslatorBuilder> createState() => _UTranslatorBuilderState();
}

class _UTranslatorBuilderState extends State<UTranslatorBuilder> {
  final UTranslator _uTranslator = UTranslator.instance;

  /// Null until the first translation of the text is there
  String? _translatedText;

  /// Counts the requests, so a late answer to an old one is dropped
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _uTranslator.outputLanguageListenable.addListener(_onOutputLanguage);
    _translate();
  }

  @override
  void didUpdateWidget(UTranslatorBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) {
      _translatedText = null;
    }
    if (widget.text != oldWidget.text ||
        widget.from != oldWidget.from ||
        widget.to != oldWidget.to) {
      _translate();
    }
  }

  @override
  void dispose() {
    _uTranslator.outputLanguageListenable.removeListener(_onOutputLanguage);
    super.dispose();
  }

  void _onOutputLanguage() {
    if (widget.to == null) {
      _translate();
    }
  }

  Future<void> _translate() async {
    final request = ++_request;
    final translatedText = await _uTranslator.translate(
      widget.text,
      from: widget.from,
      to: widget.to,
    );

    if (mounted && request == _request) {
      setState(() => _translatedText = translatedText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.onTranslatedBuilder(context, _translatedText ?? widget.text);
  }
}
