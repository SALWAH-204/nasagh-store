# Nasagh Store – Refactored Flutter Project

This is a separate source-code copy of Nasagh Store. It preserves the original five tabs (Shop, Care, Cart, Guide and Account), Arabic/English UI, catalog images, favorites and Firestore cart. The source has been organized into separate Dart files, and local notes and receipt files now support a two-way Windows/Android synchronization bridge.

**Important:** The Android application ID (`com.example.nasagh_store`) and Firebase configuration are unchanged. On the same emulator this build may replace the installed original app and use its existing local data; both copies also use the same Firebase collection. Use a separate emulator and a separate Firebase test project if you need independent test data. Do not run two sync scripts against the same device.

## 1. Open and run

1. Extract `nasagh_store_refactored.zip` into `D:\Projects` (or another directory), leaving the original project unchanged.
2. Open a PowerShell terminal and run:

   ```powershell
   cd "D:\Projects\nasagh_store_refactored"
   code -n .
   flutter pub get
   flutter analyze
   ```
3. Start one Android emulator in Android Studio Device Manager, then run:

   ```powershell
   flutter devices
   flutter run
   ```

   If more than one device is listed, select an Android emulator using `flutter run -d <device-id>`. Use Debug mode. Internet access and valid Firestore rules are required for the cart.

## 2. Source structure

| File | Responsibility |
|---|---|
| `lib/main.dart` | Flutter and Firebase initialization |
| `lib/app.dart` | MaterialApp, theme, language and direction |
| `lib/firebase_options.dart` | Generated Firebase client configuration |
| `lib/models/plant_product.dart` | Plant model |
| `lib/data/plant_catalog.dart` | Four original catalog products |
| `lib/screens/main_navigation_screen.dart` | Five tabs, navigation, favorites and cart requests |
| `lib/screens/home_store_tab.dart` | Shop, product cards and filters |
| `lib/screens/care_guide_tab.dart` | Plant care reminders |
| `lib/screens/firestore_cart_tab.dart` | Cart UI, CRUD dialogs, checkout |
| `lib/screens/nursery_tips_tab.dart` | Guide, notes CRUD and automatic refresh |
| `lib/screens/profile_store_tab.dart` | Account and favorites |
| `lib/services/firestore_cart_service.dart` | Firestore CRUD, live stream and batch clearing |
| `lib/services/text_file_service.dart` | Local TXT path, read, append and overwrite |
| `lib/services/receipt_service.dart` | Receipt formatting and writing |
| `lib/widgets/language_action_button.dart` | Reusable language-switch button |
| `lib/widgets/receipt_editor_dialog.dart` | Receipt editing and refresh on file change |
| `lib/utils/app_text.dart` | Arabic/English text helper |
| `lib/utils/number_parsers.dart` | Number conversion helpers |
| `sync_files.py` | Two-way ADB bridge (Python standard library only) |
| `sync_notes.bat` | Windows launcher for the bridge |

Each tab is still its own widget. Dart imports connect the files; no need to paste all the code into `main.dart`.

## 3. Firebase setup

The existing `lib/firebase_options.dart`, `android/app/google-services.json`, and Firebase Gradle setup are included. If the original project's Firebase access is valid, no new setup is necessary. The Cart tab alone uses the `nasagh_cart` Cloud Firestore collection. Shop catalog data remains local, as in the original project.

To connect to a different Firebase project:

1. Open https://console.firebase.google.com/ and create/select a dedicated test project.
2. Create a Cloud Firestore database in that project. Use appropriate security rules and test data only. This app does not implement Firebase Authentication; restrictive production rules will require adding authentication and per-user access rules. Do not open a production database to everyone.
3. Install the Firebase CLI (Node.js/npm required for the npm installation) and FlutterFire CLI if missing:

   ```powershell
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```
4. From this Flutter project folder run:

   ```powershell
   flutterfire configure
   ```

   Choose the intended Firebase project and Android. Register/match Android package `com.example.nasagh_store`. If `flutterfire` is not recognized, add the Dart pub global bin directory to PATH or run `dart pub global run flutterfire_cli:flutterfire configure`. Check that the generated `firebase_options.dart` and Android `google-services.json` correspond to the selected project. If necessary download the latter from Firebase Project Settings > Your apps > Android and place it in `android/app/`.
5. Run `flutter pub get` and rebuild with `flutter run`.
6. In Cart, add an item, check it appears in Firestore `nasagh_cart`, change quantity or edit it, then delete the test item. Collection documents are created by the app; no manual collection is required if writes are authorized.

Official setup: https://firebase.google.com/docs/flutter/setup

Security rules: https://firebase.google.com/docs/firestore/security/get-started

## 4. Local TXT read/write and two-way synchronization

On Android, `path_provider` returns the private application documents directory (normally `app_flutter`). `TextFileService` handles reads, adding notes via `FileMode.append` on a temporary file, and writing changes via `FileMode.write` and atomic replacement. The notes UI polls its file about once per second. The receipt editor also refreshes when a PC change is detected, provided there are no unsaved edits in the dialog.

The Windows bridge transfers files using ADB `run-as`, with no additional Python packages. Install Python 3.8+ from https://www.python.org/downloads/ if neither `py -3 --version` nor `python --version` works. Android SDK platform-tools must be installed. It looks for ADB in PATH, SDK environment variables, the usual Windows SDK location, and the original D:\Android paths.

1. Launch the app in Debug mode with `flutter run` and keep it running.
2. Open a **second terminal** in the same project directory and run:

   ```powershell
   .\sync_notes.bat
   ```

3. Add a note inside Guide and save it. The script should print:

   ```text
   Android -> PC: nasagh_plant_notes.txt
   ```

4. Open a third terminal (keep the other terminals running):

   ```powershell
   notepad .\nasagh_plant_notes.txt
   ```

5. Edit or add a line in Notepad and press Ctrl+S. Save using UTF-8. Each nonempty line represents one note. The terminal should print:

   ```text
   PC -> Android: nasagh_plant_notes.txt
   ```

   The Guide tab should refresh automatically within a few seconds. You may need to reopen Notepad when the application changes a file; the file on disk still changes.
6. Generate a test receipt through Cart checkout, then use:

   ```powershell
   notepad .\nasagh_order_receipt.txt
   ```

   Save edits on PC to see them in the app's receipt editor. These are text edits only; changing a receipt does not change cart prices, order records or payment status. The original checkout is a demonstration, not an actual payment gateway.
7. To remove all notes, save an empty notes file (do not delete the file itself). If a file is missing on one side but exists on the other, the bridge restores it from the existing copy. Stop with Ctrl+C.

### Conflicts and safety

- Do not edit the same file on both sides simultaneously. The bridge uses a last-synchronized SHA-256 baseline, saved under `.sync-state`, and checks both sides before transferring.
- If both sides changed or two different files exist on the initial sync, it saves both versions under `.sync-state/.../conflicts` and does not overwrite either. To choose a version after inspecting backups, stop the bridge and run ` .\sync_notes.bat --prefer pc` (PC wins) or ` .\sync_notes.bat --prefer device` (Android wins). After resolving, stop and restart without `--prefer` so future conflicts remain protected.
- If the receipt editor has unsaved edits when a PC change arrives, it warns instead of overwriting the draft. Copy any draft you want to keep before pressing Reload (discard draft).
- If several devices are connected, select one with ` .\sync_notes.bat --serial emulator-5554` (use your actual ID).
- Do not include `.sync-state`, temporary files or personal notes/receipts in submissions. These data files are intentionally not included in the ZIP.
- This is a polling bridge, not instant network synchronization; avoid concurrent editing, because a race between checking and writing cannot be fully eliminated.

## 5. Troubleshooting

| Problem | Action |
|---|---|
| Python not found | Install Python 3, restart VS Code, run `py -3 --version` |
| ADB not found | Install platform-tools or set `ANDROID_HOME` to the actual SDK location |
| No Android device | Launch emulator and check `flutter devices` |
| run-as / package not debuggable | Run the correct Android app in Debug mode; do not use release APK |
| File missing | Create a note or generate a receipt in the app first |
| PC edit does not appear | Save with Ctrl+S using UTF-8, check the bridge log and check for conflicts |
| Firestore permission denied | Check selected Firebase project and its security rules/auth requirements |
| Flutter SDK version mismatch | Use an SDK compatible with the original pubspec Dart constraint (`^3.13.7`) |

## 6. Testing status

The original source archive was inspected and reorganized. Python bridge logic was tested using simulated Android files, including both directions, UTF-8 Arabic, empty files and conflict handling. No Flutter SDK, Android emulator or Firebase account is available in the refactoring environment, so a full Flutter compile, actual ADB transfer and live Firestore integration must be tested on the user's Windows computer. Run `flutter analyze` and `flutter test` first. The project includes pure Dart tests for the catalog, parsing and notes parsing. Generated build output, IDE caches, machine-specific SDK paths and personal TXT data were excluded so the new source archive is portable.
