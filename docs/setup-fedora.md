# Fedora workstation
On x86_64 Fedora install the native build tools and Flutter.

```sh
sudo dnf install git curl unzip xz zip mesa-libGLU java-17-openjdk-devel
mkdir -p ~/development
git clone --branch stable https://github.com/flutter/flutter.git ~/development/flutter
echo 'export PATH="$HOME/development/flutter/bin:$HOME/Android/Sdk/platform-tools:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Download the Linux archive from [Android Studio](https://developer.android.com/studio), extract android-studio into your home directory and launch ~/android-studio/bin/studio. Complete setup with SDK location ~/Android/Sdk. In SDK Manager install the latest stable Android SDK platform (including APIs 36 and 37), Build Tools, Platform Tools, Command-line Tools (latest), CMake and NDK (side by side).

```sh
flutter config --android-sdk ~/Android/Sdk --jdk-dir ~/android-studio/jbr
flutter doctor --android-licenses
flutter doctor -v
git clone https://github.com/thegreatkashif/helpmate.git
cd helpmate/app
flutter pub get
flutter analyze
flutter test --coverage
flutter build apk --debug
```

Resolve Android doctor errors first. Initial builds need internet. For Android enable USB debugging, connect and authorize the phone, run `flutter devices` then `flutter run -d DEVICE_ID` replacing DEVICE_ID with its listed ID. Debug output is build/app/outputs/flutter-apk/app-debug.apk.

## Windows desktop
Use Windows with Flutter stable on PATH and Visual Studio with Desktop development with C++ and a Windows SDK installed. Enable Developer Mode. From app run `flutter doctor -v`, `flutter pub get`, `flutter run -d windows` or `flutter build windows`. Distribute the entire Release folder. Fedora is an Android development host only.

## Release signing
For local bundles set STORE_FILE to the absolute upload keystore path and set STORE_PASSWORD, KEY_ALIAS and KEY_PASSWORD, or use app/android/key.properties with storeFile, storePassword, keyAlias and keyPassword. Keep these private. Run `flutter build appbundle --release` from app.

For v* tags configure Actions repository secrets KEYSTORE_BASE64 (base64 of the keystore), STORE_PASSWORD, KEY_ALIAS and KEY_PASSWORD. Without all four the release contains an unsigned AAB, unsuitable for Play upload. Download the Windows bundle from the Foundation workflow artifacts.
