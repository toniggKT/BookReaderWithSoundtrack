#ifndef DATABASEMANAGER_H
#define DATABASEMANAGER_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlError>
#include <QString>

class DatabaseManager : public QObject {
    Q_OBJECT
public:
    explicit DatabaseManager(QObject *parent = nullptr);
    ~DatabaseManager();

    bool openDatabase(const QString &host, int port,
                      const QString &dbName,
                      const QString &user,
                      const QString &password);
    bool executeSchemaFile(const QString &filePath);
    void closeDatabase();
    QSqlError lastError() const;

private:
    QSqlDatabase m_db; //поле для подключения
};

#endif // DATABASEMANAGER_H