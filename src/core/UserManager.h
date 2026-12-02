#ifndef USERMANAGER_H
#define USERMANAGER_H

#include <QObject>
#include <QString>
#include <QSqlDatabase>

class UserManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(int currentUserId READ currentUserId NOTIFY currentUserChanged)
    Q_PROPERTY(QString currentEmail READ currentEmail NOTIFY currentUserChanged)
    Q_PROPERTY(QString currentAvatarPath READ currentAvatarPath NOTIFY currentUserChanged)
    Q_PROPERTY(QString currentAbout READ currentAbout NOTIFY currentUserChanged)
    Q_PROPERTY(bool isLoggedIn READ isLoggedIn NOTIFY currentUserChanged)

public:
    explicit UserManager(QObject *parent = nullptr);

    int currentUserId() const;
    QString currentEmail() const;
    QString currentAvatarPath() const;
    QString currentAbout() const;
    bool isLoggedIn() const;

    void setDatabase(QSqlDatabase db);

public slots:
    bool registerUser(const QString &email, const QString &password);

    bool loginUser(const QString &email, const QString &password);

    void logout();

    bool updateProfile(const QString &avatarPath, const QString &about);

signals:
    void currentUserChanged();
    void registrationSuccess();
    void registrationFailed(const QString &error);
    void loginSuccess();
    void loginFailed(const QString &error);
    void logoutCompleted();

private:
    QString hashPassword(const QString &password) const;

    // Текущий пользователь
    int m_currentUserId;
    QString m_currentEmail;
    QString m_currentAvatarPath;
    QString m_currentAbout;

    QSqlDatabase m_db;
};

#endif // USERMANAGER_H