import 'dart:async';

import 'package:async/async.dart';
import 'package:flutter/material.dart';
import 'package:u_translator/u_translator.dart';

import '../../configs/app_configs.dart';
import '../widgets/language_selector_widget.dart';

const debounceTime = Duration(milliseconds: 500);

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final ValueNotifier<String?> inputLanguageNotifier = ValueNotifier('auto');

  final ValueNotifier<String?> outputLanguageNotifier =
      ValueNotifier(kOutputLanguage);

  final TextEditingController inputController = TextEditingController();
  final TextEditingController outputController = TextEditingController();

  Timer? debounce;
  CancelableCompleter<String>? cancelableCompleter;

  void onChangeInput() {
    debounce?.cancel();
    cancelableCompleter?.operation.cancel();

    final text = inputController.text;
    if (text.isEmpty) {
      outputController.clear();
      return;
    }

    debounce = Timer(debounceTime, () async {
      final completer = cancelableCompleter = CancelableCompleter<String>();
      completer.complete(
        UTranslator.instance.translate(
          text,
          from: inputLanguageNotifier.value,
          to: outputLanguageNotifier.value,
        ),
      );

      final translatedText = await completer.operation.valueOrCancellation();
      if (mounted && translatedText != null) {
        outputController.text = translatedText;
      }
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    cancelableCompleter?.operation.cancel();
    inputLanguageNotifier.dispose();
    outputLanguageNotifier.dispose();
    inputController.dispose();
    outputController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('U Translate Example'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder(
              valueListenable: inputLanguageNotifier,
              builder: (_, inputLanguage, child) {
                return LanguageSelectorWidget(
                  title: 'Input Language',
                  initLanguage: inputLanguage,
                  onSelected: (value) {
                    if (value == null) {
                      return;
                    }

                    inputLanguageNotifier.value = value;
                    onChangeInput();
                  },
                  onReset: () {
                    inputLanguageNotifier.value = 'auto';
                    onChangeInput();
                  },
                );
              },
            ),
            ValueListenableBuilder(
              valueListenable: outputLanguageNotifier,
              builder: (_, outputLanguage, child) {
                return LanguageSelectorWidget(
                  title: 'Output Language',
                  initLanguage: outputLanguage,
                  onSelected: (value) {
                    if (value == null) {
                      return;
                    }

                    outputLanguageNotifier.value = value;
                    onChangeInput();
                  },
                  onReset: () {
                    outputLanguageNotifier.value = kOutputLanguage;
                    onChangeInput();
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: inputController,
                minLines: 8,
                maxLines: 16,
                decoration: const InputDecoration(
                  labelText: 'Input Text',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => onChangeInput(),
                onTapOutside: (event) {
                  FocusManager.instance.primaryFocus?.unfocus();
                },
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: outputController,
                minLines: 8,
                maxLines: 16,
                decoration: const InputDecoration(
                  labelText: 'Output Text',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '* Debounce Time: ${debounceTime.inMilliseconds}ms',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
