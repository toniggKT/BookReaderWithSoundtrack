#ifndef BOOKLISTMODEL_H
#define BOOKLISTMODEL_H

#include <QAbstractListModel>
#include <QSqlDatabase>
#include <QList>

struct BookData {
    int id;
    int authorId;
    QString title;
    QString annotation;
    QString coverPath;
    QString authorEmail;
};

class BookListModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum BookRoles {
        IdRole = Qt::UserRole + 1,
        AuthorIdRole,
        TitleRole,
        AnnotationRole,
        CoverPathRole,
        AuthorEmailRole
    };


    explicit BookListModel(QObject *parent = nullptr);

    void setDatabase(QSqlDatabase db);

    Q_INVOKABLE void loadAllBooks();
    Q_INVOKABLE void loadByAuthorId(int authorId);
    Q_INVOKABLE void loadByAuthor(int userId);
    Q_INVOKABLE void loadFavorites(int userId);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

private:
    QList<BookData> m_books;
    QSqlDatabase m_db;
};

#endif // BOOKLISTMODEL_H