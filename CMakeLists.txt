cmake_minimum_required(VERSION 3.21)
project(Playhub VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.4 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Svg)
qt_standard_project_setup()

qt_add_executable(playhub
    src/main.cpp
    src/core/Game.h src/core/Game.cpp
    src/core/GameSource.h
    src/core/GameLibrary.h src/core/GameLibrary.cpp
    src/core/LibraryFilter.h src/core/LibraryFilter.cpp
    src/sources/MockGameSource.h src/sources/MockGameSource.cpp
    src/sources/CustomGameSource.h src/sources/CustomGameSource.cpp
    src/shop/ShopCatalog.h src/shop/ShopCatalog.cpp
)
target_include_directories(playhub PRIVATE src)
target_compile_options(playhub PRIVATE -Wall -Wextra)

set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
file(GLOB PLAYHUB_ASSETS CONFIGURE_DEPENDS RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}
    assets/art/*.svg assets/logos/*.svg assets/icons/*.svg assets/fonts/*.ttf mock/*.json)

qt_add_qml_module(playhub
    URI Playhub
    VERSION 1.0
    RESOURCE_PREFIX /qt/qml
    QML_FILES
        qml/Main.qml
        qml/Theme.qml
        qml/components/AddCustomGameDialog.qml
        qml/components/AddLauncherDialog.qml
        qml/components/AddShopfrontDialog.qml
        qml/components/AppButton.qml
        qml/components/AppDialog.qml
        qml/components/AppComboBox.qml
        qml/components/AppField.qml
        qml/components/BottomBar.qml
        qml/components/GameCover.qml
        qml/components/InfoRow.qml
        qml/components/PlayButton.qml
        qml/components/ProductCard.qml
        qml/components/Toast.qml
        qml/components/TopBar.qml
        qml/pages/GamePage.qml
        qml/pages/LibraryPage.qml
        qml/pages/SettingsPage.qml
        qml/pages/StorePage.qml
    RESOURCES ${PLAYHUB_ASSETS}
)

target_link_libraries(playhub PRIVATE
    Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::Svg)

include(GNUInstallDirs)
install(TARGETS playhub RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
