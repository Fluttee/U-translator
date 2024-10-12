import 'package:flutter/material.dart';
import 'package:u_translator/u_translator.dart';

class LanguageSelectorWidget extends StatelessWidget {
  const LanguageSelectorWidget({
    super.key,
    required this.title,
    this.initLanguage,
    this.onSelected,
    this.onReset,
  });

  final String title;
  final String? initLanguage;
  final void Function(String? language)? onSelected;
  final void Function()? onReset;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DropdownMenu<String>(
              label: Text(title),
              initialSelection: initLanguage,
              dropdownMenuEntries: ULanguageList.languages.entries
                  .map(
                    (language) => DropdownMenuEntry(
                      value: language.key,
                      label: language.value,
                    ),
                  )
                  .toList(),
              onSelected: onSelected,
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onReset,
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }
}
