#!/bin/bash
apt-get update -y
apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev
if [ ! -d "flutter" ]; then
  git clone --depth 1 https://github.com/flutter/flutter.git
fi
export PATH="$PWD/flutter/bin:$PATH"
flutter pub get
flutter config --enable-web