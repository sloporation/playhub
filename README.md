# playhub
Game launcher and store.

One window for every game you own, whichever launcher it lives in. Built with C++20 and Qt 6 (QML).

**This is a UI mockup.** The games, shopfronts and artwork are made up, and nothing is launched, installed or bought.

## Build and run

Needs CMake 3.21+, a C++20 compiler and Qt 6.4 or newer. On Ubuntu or Debian:

```sh
sudo apt install cmake ninja-build g++ libgl1-mesa-dev qt6-base-dev qt6-declarative-dev qt6-svg-dev \
  qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts \
  qml6-module-qtquick-templates qml6-module-qtquick-window qml6-module-qtqml \
  qml6-module-qtqml-models qml6-module-qtqml-workerscript
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/playhub
```

## How it fits together

| Folder | What's there |
| --- | --- |
| `src/core` | `GameSource`, the interface each launcher implements; `GameLibrary`, which merges them into one list; `LibraryFilter`, for search and sorting |
| `src/sources` | The launchers. Steam uses `MockGameSource` for now, and `CustomGameSource` adds user-defined games on top of it |
| `src/shop` | `ShopCatalog`, which merges the shopfronts the user has added into one store |
| `qml` | The interface: `pages` for screens, `components` for shared parts, `Theme.qml` for colours and fonts |
| `mock` | The sample games and shopfronts |
| `assets` | Artwork, icons and the Barlow font (SIL Open Font License, see `assets/fonts/OFL.txt`) |

To add a launcher, write a `GameSource` for it and register it in `src/main.cpp`. It then shows up in the library and settings.
