#include "DatabaseManager.h"
#include <QSqlQuery>
#include <QFile>
#include <QTextStream>
#include <QDebug>

DatabaseManager::DatabaseManager(QObject *parent)
    : QObject(parent) {
}

DatabaseManager::~DatabaseManager() {
    closeDatabase();
}

bool DatabaseManager::openDatabase(const QString &host, int port,
                                   const QString &dbName,
                                   const QString &user,
                                   const QString &password) {
    m_db = QSqlDatabase::addDatabase("QPSQL", "main_connection");
    m_db.setHostName(host);
    m_db.setPort(port);
    m_db.setDatabaseName(dbName);
    m_db.setUserName(user);
    m_db.setPassword(password);

    if (!m_db.open()) {
        qCritical() << "Не удалось открыть базу данных:" << m_db.lastError().text();
        return false;
    }
    qDebug() << "Подключение к PostgreSQL установлено.";
    return true;
}

bool DatabaseManager::executeSchemaFile(const QString &filePath) {
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qCritical() << "Не удалось открыть файл схемы:" << filePath;
        return false;
    }

    QTextStream stream(&file);
    const QString sql = stream.readAll();
    file.close();

    QSqlQuery query(m_db);

    if (!query.exec(sql)) {
        qCritical() << "Ошибка выполнения SQL-схемы:";
        qCritical() << query.lastError().text();
        return false;
    }

    qDebug() << "Схема базы данных успешно применена.";
    return true;
}

void DatabaseManager::closeDatabase() {
    if (m_db.isOpen()) {
        m_db.close();
    }

    const QString name = m_db.connectionName();
    m_db = QSqlDatabase();
    QSqlDatabase::removeDatabase(name);
}

QSqlError DatabaseManager::lastError() const {
    return m_db.lastError();
}