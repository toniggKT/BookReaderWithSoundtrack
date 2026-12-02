#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>

#include <QSqlDatabase>
#include <QDebug>
#include "database/DatabaseManager.h"
#include "core/UserManager.h"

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

    UserManager userManager;
    userManager.setDatabase(QSqlDatabase::database("main_connection"));

    //if (!dbManager.executeSchemaFile(":/qt/qml/BookReader/db/schema.sql")) {
    //    qWarning() << "Не удалось применить схему базы данных.";
    //}

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("userManager", &userManager);

    engine.loadFromModule("BookReader", "Main");
    
    if (engine.rootObjects().isEmpty())
        return -1;
    
    return app.exec();
}