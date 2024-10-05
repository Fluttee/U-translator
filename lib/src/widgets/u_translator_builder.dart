import 'package:flutter/material.dart';

import '../../u_translator.dart';

typedef OnTranslatedBuilder = Widget Function(
  BuildContext context,
  String translatedText,
);

/// Widget builder that translate the given [text] from [from] language to [to] language if [to] is not null.
class UTranslatorBuilder extends StatelessWidget {
  const UTranslatorBuilder({
    super.key,
    required this.text,
    this.from = 'auto',
    this.to,
    required this.onTranslatedBuilder,
  });

  final String text;
  final String from;
  final String? to;
  final OnTranslatedBuilder onTranslatedBuilder;

  UTranslator get _uTranslator => UTranslator.instance;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _uTranslator.translate(text, from: from, to: to),
      builder: (_, snapshot) {
        final translatedText = snapshot.data ?? text;

        return onTranslatedBuilder(context, translatedText);
      },
    );
  }
}
