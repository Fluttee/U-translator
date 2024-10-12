import 'package:flutter/material.dart';
import 'package:u_translator/u_translator.dart';

import '../../configs/app_configs.dart';
import '../widgets/language_selector_widget.dart';
import '../widgets/title_widget.dart';

class SimpleSentenceScreen extends StatefulWidget {
  const SimpleSentenceScreen({super.key});

  @override
  State<SimpleSentenceScreen> createState() => _SimpleSentenceScreenState();
}

class _SimpleSentenceScreenState extends State<SimpleSentenceScreen> {
  final ValueNotifier<String?> _outputLanguageNotifier =
      ValueNotifier(kOutputLanguage);

  String text = kSentence;

  ValueNotifier<String> textNotifier = ValueNotifier(kSentence);

  void _onInitialized() {
    UTranslator.instance.translate(
      textNotifier.value,
      to: _outputLanguageNotifier.value,
      onTranslated: (translatedText) {
        // Update the notifier when the translation is done
        textNotifier.value = translatedText;
      },
    );

    kSentence.translate(
      to: _outputLanguageNotifier.value,
      onTranslated: (translatedText) {
        // Update the UI when the translation is done
        setState(() {
          text = translatedText;
        });
        debugPrint('Called [translate] - rebuilding UI ...');
      },
    );
  }

  @override
  void initState() {
    super.initState();

    _onInitialized();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building sentence screen UI ...');

    final textContentStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
        );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('U Translate Sentence Example'),
      ),
      body: ValueListenableBuilder(
        valueListenable: _outputLanguageNotifier,
        builder: (_, outputLanguage, child) {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const TitleWidget(title: 'Original Text'),
                        Text(
                          kSentence,
                          style: textContentStyle,
                        ),
                        const Divider(),
                        const TitleWidget(
                          title: 'Translate with UTranslatorText',
                        ),
                        UTranslatorText(
                          kSentence,
                          style: textContentStyle,
                          to: outputLanguage,
                        ),
                        const Divider(),
                        const TitleWidget(
                          title: 'Translate with UTranslatorBuilder',
                        ),
                        UTranslatorBuilder(
                          text: kSentence,
                          to: outputLanguage,
                          onTranslatedBuilder: (context, translatedText) {
                            return Text(
                              translatedText,
                              style: textContentStyle,
                            );
                          },
                        ),
                        const Divider(),
                        const TitleWidget(
                          title:
                              'Translate with ValueNotifier with UTranslator instance',
                        ),
                        ValueListenableBuilder(
                          valueListenable: textNotifier,
                          builder: (context, translatedText, child) {
                            return Text(
                              translatedText,
                              style: textContentStyle,
                            );
                          },
                        ),
                        const Divider(),
                        const TitleWidget(
                          title:
                              'Translate with setState with String extension',
                        ),
                        Text(
                          text,
                          style: textContentStyle,
                        ),
                        const Divider(),
                        const TitleWidget(
                          title: 'Translate with text widget extension',
                        ),
                        Text(
                          kSentence,
                          style: textContentStyle,
                        ).translate(
                          to: outputLanguage,
                        ),
                        const Divider(),
                      ],
                    ),
                  ),
                ),
                LanguageSelectorWidget(
                  title: 'Output Language',
                  initLanguage: outputLanguage,
                  onSelected: (value) {
                    _outputLanguageNotifier.value = value;
                    UTranslator.instance.setOutputLanguage(value);
                    _onInitialized();
                    setState(() {});
                  },
                  onReset: () {
                    setState(() {
                      _outputLanguageNotifier.value = kOutputLanguage;
                    });
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
