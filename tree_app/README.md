# tree_app

## Запуск в браузере из IntelliJ IDEA

1. Через **File → Open** откройте папку `tree_app`, в которой находится `pubspec.yaml`.
2. Убедитесь, что включены плагины **Flutter** и **Dart**. В **Settings → Languages & Frameworks → Flutter** укажите папку Flutter SDK. На этом компьютере это `C:\flutter_windows_3.41.7-stable\flutter`.
3. В верхней панели выберите конфигурацию **Tree App Web**, устройство **Chrome (web)** и нажмите **Run** (`Shift+F10`). Flutter откроет Chrome по адресу [http://localhost:7357](http://localhost:7357/). При первом запуске дождитесь окончания компиляции и подключения к браузеру.

Конфигурация закрепляет локальный адрес и загружает CanvasKit с сервера Flutter. Команда запуска генерирует `flutter_bootstrap.js` для страницы `web/index.html`.

### Запуск из терминала IDEA

В папке с `pubspec.yaml` выполните:

```powershell
flutter pub get
flutter run -d chrome --web-port=7357 --no-web-resources-cdn
```

Если Chrome не открывается автоматически, запустите Flutter в режиме веб-сервера и откройте [http://localhost:7357](http://localhost:7357/) в браузере после появления адреса в терминале.

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357 --no-web-resources-cdn
```

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
