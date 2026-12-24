# UDownload

An Android app for saving videos and audio from links. Paste a link, pick a quality, and UDownload saves the file to your gallery or music library. It is built with Flutter and uses [yt-dlp](https://github.com/yt-dlp/yt-dlp) and FFmpeg on the device through [youtubedl-android](https://github.com/yausername/youtubedl-android).

**Website and download:** https://mohamedemad223.github.io/U-Download/

> **Use responsibly.** Only save videos and audio that you own or have permission to download. Follow the terms of the sites you use and the laws where you live.

## Features

- **Video or audio:** save video as MP4, or sound as MP3. If MP3 conversion fails, the original audio is saved instead.
- **Quality choice:** a list of available qualities, with a "Balanced" option picked by default.
- **Background downloads:** a foreground service with a notification keeps downloads running when the app is closed.
- **Pause, resume and delete:** downloads survive app restarts and continue where they stopped.
- **Progress and time left:** one progress bar per download, including the merge and conversion step.
- **Saved to shared storage:** files go to `Movies/UDownload` and `Music/UDownload`, so gallery and music apps find them.
- **Share and open:** open a finished file or share it from the Downloads screen.
- **Automatic engine updates:** the downloader updates itself at most once a day, because sites change often.

## Architecture

Flutter handles the interface. A Kotlin engine on Android does the downloading, and the two talk over a method channel.

```
lib/
  core/        theme, routing, DI (get_it), engine channel, shared widgets, errors, results
  features/
    home/            paste a link, recent items
    choose_format/   look up a link, pick video or audio and a quality
    downloads/       active, failed and finished downloads
    link_error/      what went wrong with a link
    main_shell/      bottom navigation
    about/           app and developer info
android/app/src/main/kotlin/com/example/u_download/
  Engine.kt          download queue, yt-dlp calls, saving to MediaStore
  DownloadService.kt foreground service and notification
  ProgressReader.kt  turns yt-dlp output into one 0-100 value
  MainActivity.kt    method channel bridge
```

Each feature follows `data / domain / presentation`, with Cubits from `flutter_bloc` for state.

## Requirements

- Flutter SDK (Dart `^3.14.0`)
- Android SDK, with a device or emulator on **Android 10 (API 29) or newer**
- JDK 17

## Getting started

```bash
git clone <repo-url>
cd u_download
flutter pub get
flutter run
```

The first lookup is slower, because the downloader unpacks its runtime and may update itself.

## Building a release APK

The downloader includes Python and FFmpeg for each CPU type, so a plain build is large. Build one APK per CPU type instead:

```bash
flutter build apk --release --split-per-abi
```

Install `app-arm64-v8a-release.apk` on most modern phones. Release builds are currently signed with the debug key, so add your own signing config before publishing.

## Tests

```bash
flutter test
```

## Tech stack

| Area | Library |
| --- | --- |
| UI | Flutter, `material_ui` |
| State | `flutter_bloc` |
| Dependency injection | `get_it` |
| Downloading | `youtubedl-android` (yt-dlp) and its FFmpeg package |

## Known limitations

- Android only. The `ios` folder is the default Flutter template, with no engine behind it.
- Live streams and playlists are not supported. Only the first item of a link is used.
- Some sites need a newer yt-dlp. Use the update action if a link that used to work stops working.

## License

No license has been chosen yet. Add a `LICENSE` file before sharing the code.
