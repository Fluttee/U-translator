import 'package:flutter/material.dart';
import 'package:u_translator/u_translator.dart';

import 'src/configs/app_configs.dart';
import 'src/presentation/screens/multi_paragraphs_screen.dart';
import 'src/presentation/screens/simple_sentence_screen.dart';
import 'src/presentation/screens/translation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UTranslator.instance.init(
    outputLanguage: kOutputLanguage,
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
  ValueNotifier indexNotifier = ValueNotifier(0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: indexNotifier,
        builder: (context, index, child) {
          return IndexedStack(
            index: index,
            children: const [
              TranslationScreen(),
              SimpleSentenceScreen(),
              MultiParagraphsScreen(),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.translate),
            label: 'Translate',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.short_text_rounded),
            label: 'Sentence',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article_rounded),
            label: 'Paragraph',
          ),
        ],
        onTap: (value) {
          indexNotifier.value = value;
        },
      ),
    );
  }
}
