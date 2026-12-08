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
- `assets/images/`: original application images

## Getting started
Install Flutter with a Dart SDK compatible with `pubspec.yaml`. Run `flutter pub get`. Configure your own dedicated Firebase test project with the FlutterFire CLI (`flutterfire configure`) to regenerate `lib/firebase_options.dart` and Android Firebase configuration. Then run `flutter analyze` and `flutter run` on a supported configured device.

The original Firebase project configuration, local receipts and notes, and generated build/cache files are intentionally excluded from this portfolio copy. This prototype uses a shared cart collection and does not implement Firebase Authentication; use only a dedicated test project with appropriate access restrictions. Do not expose a production database. The optional sync script requires a local ADB installation and adjustment of its ADB path.

## Project status
Educational prototype. The source code is preserved; this publication copy has not been built or runtime-tested. See `docs/original-readme.md` for the original development notes, which may refer to files or local settings not included in this copy.

**Publication status:** Source files are being prepared for upload; the README currently describes the prepared local project.
