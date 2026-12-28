# u_translator example

- **Translate**: type a text, choose the languages.
- **Sentence** and **Paragraph**: the same text with each widget and extension.

```sh
cd example
flutter run
```

The example needs Flutter 3.47 or newer. The platform folders are made for Flutter 3.50.

## Record resources/demo.gif

With a booted iOS simulator, from `example/`:

```sh
flutter build ios --simulator --debug -t tool/record_demo.dart
xcrun simctl install booted build/ios/iphonesimulator/Runner.app
xcrun simctl launch booted com.smartwidget.utranslator.example
xcrun simctl io booted recordVideo --codec h264 demo.mov # Ctrl+C after 12 seconds
ffmpeg -ss 3.3 -i demo.mov -t 8.5 -vf "fps=8,crop=iw:ih*0.925:0:ih*0.075,scale=360:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=64[p];[b][p]paletteuse=dither=none" ../resources/demo.gif
```
