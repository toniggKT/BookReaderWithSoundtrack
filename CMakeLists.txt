cmake_minimum_required(VERSION 3.16)
project(BookReaderWithSoundtrack VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# ← ДОБАВЛЕН модуль Xml для BookParser (QDomDocument)
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Sql Multimedia Network Core Gui Xml)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(BookReader
    src/main.cpp
    src/core/AudioManager.h src/core/AudioManager.cpp
    src/core/BookParser.h src/core/BookParser.cpp
    src/core/TrackValidator.h src/core/TrackValidator.cpp
    src/core/UserManager.h src/core/UserManager.cpp
    src/database/DatabaseManager.h src/database/DatabaseManager.cpp
    src/models/BookListModel.h src/models/BookListModel.cpp
    src/models/ChapterListModel.h src/models/ChapterListModel.cpp
    src/models/ParagraphModel.h src/models/ParagraphModel.cpp
)

qt_add_qml_module(BookReader
    URI BookReader
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/pages/HomePage.qml
        qml/pages/LoginPage.qml
        qml/pages/ProfilePage.qml
        qml/pages/FavoritesPage.qml
        qml/pages/MyBooksPage.qml
        qml/pages/BookCoverPage.qml
        qml/pages/ChaptersNavPage.qml
        qml/pages/ChapterReaderPage.qml
        qml/pages/ChapterAuthorPage.qml
        qml/pages/ChapterEditorPage.qml
        qml/pages/TrackPickerPage.qml
        qml/pages/BookCreationPage.qml
        qml/pages/BookEditPage.qml
        qml/components/BookCard.qml
        qml/components/AudioPlayerBar.qml
        qml/components/ParagraphDelegate.qml
        qml/components/TopBar.qml
    RESOURCES
        resources/icons/play.svg
        resources/icons/pause.svg
        resources/icons/stop.svg
        resources/icons/back.svg
        resources/icons/edit.svg
        resources/fonts/main.ttf
        db/schema.sql

)

target_link_libraries(BookReader PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Sql
    Qt6::Multimedia
    Qt6::Network
    Qt6::Core
    Qt6::Gui
    Qt6::Xml        # ← ДОБАВЛЕНО для QDomDocument
)

if(WIN32)
    set_target_properties(BookReader PROPERTIES WIN32_EXECUTABLE TRUE)
endif()

message(STATUS "=== BookReader Configuration ===")
message(STATUS "Qt version: ${Qt6_VERSION}")