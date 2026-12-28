import 'package:material_ui/material_ui.dart';
import 'package:u_translator/u_translator.dart';

import '../../configs/app_configs.dart';
import '../widgets/language_selector_widget.dart';

/// One text, translated in each way the package offers.
class SamplesScreen extends StatefulWidget {
  const SamplesScreen({
    super.key,
    required this.title,
    required this.text,
    this.initLanguage = kOutputLanguage,
  });

  final String title;
  final String text;
  final String initLanguage;

  @override
  State<SamplesScreen> createState() => _SamplesScreenState();
}

class _SamplesScreenState extends State<SamplesScreen> {
  late String outputLanguage = widget.initLanguage;

  /// From `translateOrThrow`: the translation, or why it failed
  String result = '';

  @override
  void initState() {
    super.initState();
    translate();
  }

  Future<void> translate() async {
    final language = outputLanguage;
    String text;
    try {
      final translation = await UTranslator.instance.translateOrThrow(
        widget.text,
        to: language,
      );
      text = '(${translation.from}) ${translation.text}';
    } on TranslationException catch (e) {
      text = '$e';
    }

    if (mounted && language == outputLanguage) {
      setState(() => result = text);
    }
  }

  void changeLanguage(String? language) {
    if (language == null) {
      return;
    }
    setState(() {
      outputLanguage = language;
      result = '';
    });
    translate();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );

    final samples = {
      'Original': Text(widget.text, style: style),
      'UTranslatorText': UTranslatorText(
        widget.text,
        to: outputLanguage,
        style: style,
      ),
      'Text(...).translate()': Text(
        widget.text,
        style: style,
      ).translate(to: outputLanguage),
      'UTranslatorBuilder': UTranslatorBuilder(
        text: widget.text,
        to: outputLanguage,
        onTranslatedBuilder: (context, translatedText) {
          return Text(translatedText, style: style);
        },
      ),
      'translateOrThrow, with the source language': Text(result, style: style),
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final sample in samples.entries) ...[
                  Text(sample.key),
                  sample.value,
                  const Divider(),
                ],
              ],
            ),
          ),
          LanguageSelectorWidget(
            title: 'Output Language',
            initLanguage: outputLanguage,
            onSelected: changeLanguage,
            onReset: () => changeLanguage(kOutputLanguage),
          ),
        ],
      ),
    );
  }
}
