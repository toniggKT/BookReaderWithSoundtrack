#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QSqlDatabase>
#include <QDebug>
#include "database/DatabaseManager.h"
#include "core/UserManager.h"
#include "core/BookParser.h"
#include "models/BookListModel.h"
#include "models/ChapterListModel.h"
#include "models/ParagraphModel.h"

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle("Material");

    qDebug() << "Доступные SQL-драйверы:" << QSqlDatabase::drivers();

    if (!QSqlDatabase::isDriverAvailable("QPSQL")) {
        qCritical() << "Драйвер QPSQL не найден! Подключение к PostgreSQL невозможно.";
        return -1;
    }

    DatabaseManager dbManager;
    if (!dbManager.openDatabase("localhost", 5432, "book_reader_db", "postgres", "1")) {
        qCritical() << "Не удалось подключиться к базе данных.";
        return -1;
    }

    // Получаем объект подключения к БД
    QSqlDatabase db = QSqlDatabase::database("main_connection");

    // Создаём UserManager и передаём БД
    UserManager userManager;
    userManager.setDatabase(db);

    //if (!dbManager.executeSchemaFile(":/qt/qml/BookReader/db/schema.sql")) {
    //    qWarning() << "Не удалось применить схему базы данных.";
    //}

    // Создаём BookParser и передаём БД
    BookParser bookParser;
    bookParser.setDatabase(db);

    // Создаём BookListModel и загружаем все книги
    BookListModel bookListModel;
    bookListModel.setDatabase(db);
    bookListModel.loadAllBooks();

    ChapterListModel chapterListModel;
    chapterListModel.setDatabase(db);

    ParagraphModel paragraphModel;
    paragraphModel.setDatabase(db);

    QQmlApplicationEngine engine;

    // Регистрируем объекты в QML контексте
    engine.rootContext()->setContextProperty("userManager", &userManager);
    engine.rootContext()->setContextProperty("bookParser", &bookParser);
    engine.rootContext()->setContextProperty("bookListModel", &bookListModel);
    engine.rootContext()->setContextProperty("chapterListModel", &chapterListModel);
    engine.rootContext()->setContextProperty("paragraphModel", &paragraphModel);

    engine.loadFromModule("BookReader", "Main");

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}

//test@gmail.com
//123

//if (!dbManager.executeSchemaFile(":/qt/qml/BookReader/db/schema.sql")) {
//    qWarning() << "Не удалось применить схему базы данных.";
//}
