# Fedora workstation
On x86_64 Fedora install the native build tools and Flutter.

```sh
sudo dnf install git curl unzip xz zip clang cmake ninja-build gtk3-devel libstdc++-devel pkgconf-pkg-config mesa-libGLU java-17-openjdk-devel
mkdir -p ~/development
git clone --branch stable https://github.com/flutter/flutter.git ~/development/flutter
echo 'export PATH="$HOME/development/flutter/bin:$HOME/Android/Sdk/platform-tools:$PATH"' >> ~/.bashrc
source ~/.bashrc
flutter config --enable-linux-desktop
```

Download the Linux archive from [Android Studio](https://developer.android.com/studio), extract android-studio into your home directory and launch ~/android-studio/bin/studio. Complete setup with SDK location ~/Android/Sdk. In SDK Manager install the latest stable Android SDK platform (including API 37), Build Tools, Platform Tools, Command-line Tools (latest), CMake and NDK (side by side).

```sh
flutter config --android-sdk ~/Android/Sdk --jdk-dir ~/android-studio/jbr
flutter doctor --android-licenses
flutter doctor -v
git clone https://github.com/thegreatkashif/helpmate.git
cd helpmate/app
flutter pub get
flutter analyze
flutter test --coverage
flutter build linux
flutter build apk --debug
flutter run -d linux
```

Resolve Android and Linux doctor errors first. Initial builds need internet. Press q to exit. For Android enable USB debugging, connect and authorize the phone, run `flutter devices` then `flutter run -d DEVICE_ID` replacing DEVICE_ID with its listed ID. Debug output is build/app/outputs/flutter-apk/app-debug.apk.
