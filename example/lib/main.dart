import 'package:flutter/material.dart';
import 'package:u_translator/u_translator.dart';

const String _kOriginalText =
    'Traveling introduces new cultures, broadens horizons, and creates connections.';
const String _kOutputLanguage = 'vi';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UTranslator.instance.init(
    outputLanguage: _kOutputLanguage,
    enableLogging: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'U Translator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ValueNotifier<String?> _outputLanguageNotifier =
      ValueNotifier(_kOutputLanguage);

  String text = _kOriginalText;

  ValueNotifier<String> textNotifier = ValueNotifier(_kOriginalText);

  void _onInitialized() {
    UTranslator.instance.translate(
      textNotifier.value,
      to: _outputLanguageNotifier.value,
      onTranslated: (translatedText) {
        // Update the notifier when the translation is done
        textNotifier.value = translatedText;
      },
    );

    _kOriginalText.translate(
      to: _outputLanguageNotifier.value,
      onTranslated: (translatedText) {
        // Update the UI when the translation is done
        setState(() {
          text = translatedText;
        });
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
    debugPrint('Building UI ...');

    final textContentStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
        );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('U Translate Text Example'),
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
                        _renderTitle('Original Text'),
                        Text(
                          _kOriginalText,
                          style: textContentStyle,
                        ),
                        const Divider(),
                        _renderTitle('Translate with UTranslatorText'),
                        UTranslatorText(
                          _kOriginalText,
                          style: textContentStyle,
                          to: outputLanguage,
                        ),
                        const Divider(),
                        _renderTitle('Translate with UTranslatorBuilder'),
                        UTranslatorBuilder(
                          text: _kOriginalText,
                          to: outputLanguage,
                          onTranslatedBuilder: (context, translatedText) {
                            return Text(
                              translatedText,
                              style: textContentStyle,
                            );
                          },
                        ),
                        const Divider(),
                        _renderTitle(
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
                        _renderTitle(
                          'Translate with setState with String extension',
                        ),
                        Text(
                          text,
                          style: textContentStyle,
                        ),
                        const Divider(),
                        _renderTitle('Translate with text widget extension'),
                        Text(
                          _kOriginalText,
                          style: textContentStyle,
                        ).translate(
                          to: outputLanguage,
                        ),
                        const Divider(),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DropdownMenu(
                        label: const Text('Output Language'),
                        initialSelection: outputLanguage,
                        dropdownMenuEntries: ULanguageList.languages.entries
                            .map(
                              (language) => DropdownMenuEntry(
                                value: language.key,
                                label: language.value,
                              ),
                            )
                            .toList(),
                        onSelected: (value) {
                          _outputLanguageNotifier.value = value;
                          UTranslator.instance.setOutputLanguage(value);
                          _onInitialized();
                          setState(() {});
                        },
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _outputLanguageNotifier.value = _kOutputLanguage;
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _renderTitle(String title) {
    return Text(
      title,
      // style: const TextStyle(
      //   fontStyle: FontStyle.italic,
      // ),
    );
  }
}
