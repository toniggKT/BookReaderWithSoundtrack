#include "UserManager.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QCryptographicHash>
#include <QDebug>

UserManager::UserManager(QObject *parent)
    : QObject(parent)
    , m_currentUserId(-1) {
}

void UserManager::setDatabase(QSqlDatabase db) {
    m_db = db;
}

int UserManager::currentUserId() const {
    return m_currentUserId;
}

QString UserManager::currentEmail() const {
    return m_currentEmail;
}

QString UserManager::currentAvatarPath() const {
    return m_currentAvatarPath;
}

QString UserManager::currentAbout() const {
    return m_currentAbout;
}

bool UserManager::isLoggedIn() const {
    return m_currentUserId != -1;
}

QString UserManager::hashPassword(const QString &password) const {
    QByteArray hash = QCryptographicHash::hash(
        password.toUtf8(),
        QCryptographicHash::Sha256
        );
    return QString(hash.toHex());
}

bool UserManager::registerUser(const QString &email, const QString &password) {
    if (email.isEmpty() || password.isEmpty()) {
        emit registrationFailed("Email и пароль не могут быть пустыми");
        return false;
    }

    QSqlQuery checkQuery(m_db);
    checkQuery.prepare("SELECT id FROM Users WHERE email = :email");
    checkQuery.bindValue(":email", email);

    if (!checkQuery.exec()) {
        QString error = checkQuery.lastError().text();
        qCritical() << "Ошибка проверки email:" << error;
        emit registrationFailed("Ошибка базы данных: " + error);
        return false;
    }

    if (checkQuery.next()) {
        emit registrationFailed("Пользователь с таким email уже существует");
        return false;
    }

    // Хешируем пароль
    QString passwordHash = hashPassword(password);

    QSqlQuery insertQuery(m_db);
    insertQuery.prepare(
        "INSERT INTO Users (email, password_hash) "
        "VALUES (:email, :password_hash) "
        "RETURNING id"
        );
    insertQuery.bindValue(":email", email);
    insertQuery.bindValue(":password_hash", passwordHash);

    if (!insertQuery.exec()) {
        QString error = insertQuery.lastError().text();
        qCritical() << "Ошибка регистрации:" << error;
        emit registrationFailed("Ошибка базы данных: " + error);
        return false;
    }

    if (insertQuery.next()) {
        m_currentUserId = insertQuery.value(0).toInt();
        m_currentEmail = email;
        m_currentAvatarPath = "";
        m_currentAbout = "";

        qDebug() << "Пользователь зарегистрирован с ID:" << m_currentUserId;
        emit currentUserChanged();
        emit registrationSuccess();
        return true;
    }

    emit registrationFailed("Не удалось получить ID нового пользователя");
    return false;
}

bool UserManager::loginUser(const QString &email, const QString &password) {
    if (email.isEmpty() || password.isEmpty()) {
        emit loginFailed("Email и пароль не могут быть пустыми");
        return false;
    }

    QString passwordHash = hashPassword(password);

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT id, email, avatar_path, about "
        "FROM Users "
        "WHERE email = :email AND password_hash = :password_hash"
        );
    query.bindValue(":email", email);
    query.bindValue(":password_hash", passwordHash);

    if (!query.exec()) {
        QString error = query.lastError().text();
        qCritical() << "Ошибка авторизации:" << error;
        emit loginFailed("Ошибка базы данных: " + error);
        return false;
    }

    if (query.next()) {
        m_currentUserId = query.value(0).toInt();
        m_currentEmail = query.value(1).toString();
        m_currentAvatarPath = query.value(2).toString();
        m_currentAbout = query.value(3).toString();

        qDebug() << "Пользователь авторизован:" << m_currentEmail;
        emit currentUserChanged();
        emit loginSuccess();
        return true;
    }

    emit loginFailed("Неверный email или пароль");
    return false;
}

void UserManager::logout() {
    m_currentUserId = -1;
    m_currentEmail = "";
    m_currentAvatarPath = "";
    m_currentAbout = "";

    qDebug() << "Пользователь вышел из системы";
    emit currentUserChanged();
    emit logoutCompleted();
}

bool UserManager::updateProfile(const QString &avatarPath, const QString &about) {
    if (m_currentUserId == -1) {
        qWarning() << "Пользователь не авторизован";
        return false;
    }

    QSqlQuery query(m_db);
    query.prepare(
        "UPDATE Users "
        "SET avatar_path = :avatar_path, about = :about "
        "WHERE id = :id"
        );
    query.bindValue(":avatar_path", avatarPath);
    query.bindValue(":about", about);
    query.bindValue(":id", m_currentUserId);

    if (!query.exec()) {
        QString error = query.lastError().text();
        qCritical() << "Ошибка обновления профиля:" << error;
        return false;
    }

    m_currentAvatarPath = avatarPath;
    m_currentAbout = about;

    qDebug() << "Профиль обновлен";
    emit currentUserChanged();
    return true;
}