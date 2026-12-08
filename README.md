# Nasagh Store | نسق

A bilingual Flutter plant-store prototype featuring a product catalog, plant care guidance, favorites, and a Firestore-backed shopping cart.

## Features
- Five tabs: Shop, Care, Cart, Guide and Account.
- Arabic and English interface with local plant catalog images.
- Cloud Firestore cart with create, read, update and delete operations and live updates.
- Local text-file notes and order receipts.
- Optional Windows/Android ADB synchronization scripts.

## Technology
Flutter, Dart, Firebase Core, Cloud Firestore, path_provider and PowerShell.

## Structure
- `lib/screens/`: application screens
- `lib/services/`: cart, receipt and local file services
- `lib/models/`, `lib/data/`: product model and catalog
- `lib/widgets/`, `lib/utils/`: reusable widgets and utilities
- `android/`: Android platform configuration and Gradle wrapper
- `test/`: catalog, numeric conversion and local notes tests
- `assets/images/`: expected location for the four original catalog images (pending upload)

## Getting started
Install Flutter with a Dart SDK compatible with `pubspec.yaml`. Run `flutter pub get`. Configure your own dedicated Firebase test project with the FlutterFire CLI (`flutterfire configure`) to regenerate `lib/firebase_options.dart` and Android Firebase configuration. Before building, place the four original images (`plant1.png` through `plant4.png`) under `assets/images/`. Run `flutter analyze`, `flutter test`, and `flutter run` on an Android device or emulator. This repository focuses on Android.

Firebase client configuration is included. Local receipts, notes, machine-specific SDK paths and generated build/cache files are excluded. This prototype uses a shared cart collection and does not implement Firebase Authentication; use only a dedicated test project with appropriate access restrictions. Do not expose a production database. The optional sync script requires a local ADB installation and adjustment of its ADB path.

## Project status
Educational prototype. The source code is preserved; this publication copy has not been built or runtime-tested. See `docs/original-readme.md` for the original development notes, which may refer to files or local settings not included in this copy.

**Publication status:** Android and Dart source files, tests, and the Gradle wrapper are published. The four catalog images are pending upload; a full build and live Firebase behavior have not been verified.
