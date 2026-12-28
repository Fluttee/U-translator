import 'dart:async';

import 'package:example/src/configs/app_configs.dart';
import 'package:example/src/presentation/screens/samples_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the samples in one language after the other, to record
/// `resources/demo.gif`. See the README of the example.
void main() => runApp(const _Demo());

class _Demo extends StatefulWidget {
  const _Demo();

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  static const languages = ['vi', 'fr', 'ja', 'es'];

  int index = 0;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
      const Duration(milliseconds: 2500),
      (_) => setState(() => index = (index + 1) % languages.length),
    );
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SamplesScreen(
        key: ValueKey(index),
        title: 'u_translator',
        text: kSentence,
        initLanguage: languages[index],
      ),
    );
  }
}
