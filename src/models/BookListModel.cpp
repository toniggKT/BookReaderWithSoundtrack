#include "BookListModel.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

BookListModel::BookListModel(QObject *parent)
    : QAbstractListModel(parent) {
}

void BookListModel::setDatabase(QSqlDatabase db) {
    m_db = db;
}

int BookListModel::rowCount(const QModelIndex &parent) const {
    Q_UNUSED(parent);
    return m_books.size();
}

QVariant BookListModel::data(const QModelIndex &index, int role) const {
    if (index.row() < 0 || index.row() >= m_books.size())
        return QVariant();

    const BookData &book = m_books[index.row()];

    switch (role) {
    case IdRole:
        return book.id;
    case AuthorIdRole:
        return book.authorId;
    case TitleRole:
        return book.title;
    case AnnotationRole:
        return book.annotation;
    case CoverPathRole:
        return book.coverPath;
    case AuthorEmailRole:
        return book.authorEmail;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> BookListModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles[IdRole] = "bookId";
    roles[AuthorIdRole] = "authorId";
    roles[TitleRole] = "title";
    roles[AnnotationRole] = "annotation";
    roles[CoverPathRole] = "coverPath";
    roles[AuthorEmailRole] = "authorEmail";
    return roles;
}

void BookListModel::loadAllBooks() {
    if (!m_db.isOpen()) {
        qWarning() << "База данных не открыта";
        return;
    }

    beginResetModel();
    m_books.clear();

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT b.id, b.author_id, b.title, b.annotation, b.cover_path, u.email "
        "FROM Books b "
        "LEFT JOIN Users u ON b.author_id = u.id "
        "ORDER BY b.created_at DESC"
        );

    if (!query.exec()) {
        qCritical() << "Ошибка загрузки книг:" << query.lastError().text();
        endResetModel();
        return;
    }

    while (query.next()) {
        BookData book;
        book.id = query.value(0).toInt();
        book.authorId = query.value(1).toInt();
        book.title = query.value(2).toString();
        book.annotation = query.value(3).toString();
        book.coverPath = query.value(4).toString();
        book.authorEmail = query.value(5).toString();
        m_books.append(book);
    }

    endResetModel();
    qDebug() << "Загружено книг:" << m_books.size();
}

void BookListModel::loadByAuthor(int userId) {
    if (!m_db.isOpen()) {
        qWarning() << "База данных не открыта";
        return;
    }

    beginResetModel();
    m_books.clear();

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT id, author_id, title, annotation, cover_path, '' "
        "FROM Books "
        "WHERE author_id = :author_id "
        "ORDER BY created_at DESC"
        );
    query.bindValue(":author_id", userId);

    if (!query.exec()) {
        qCritical() << "Ошибка загрузки книг автора:" << query.lastError().text();
        endResetModel();
        return;
    }

    while (query.next()) {
        BookData book;
        book.id = query.value(0).toInt();
        book.authorId = query.value(1).toInt();
        book.title = query.value(2).toString();
        book.annotation = query.value(3).toString();
        book.coverPath = query.value(4).toString();
        book.authorEmail = "";
        m_books.append(book);
    }

    endResetModel();
    qDebug() << "Загружено книг автора:" << m_books.size();
}

void BookListModel::loadByAuthorId(int authorId) {
    if (!m_db.isOpen()) {
        qWarning() << "База данных не открыта";
        return;
    }

    beginResetModel();
    m_books.clear();

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT b.id, b.title, b.annotation, b.cover_path, b.author_id, u.email "
        "FROM Books b "
        "JOIN Users u ON b.author_id = u.id "
        "WHERE b.author_id = :author_id "
        "ORDER BY b.created_at DESC"
        );
    query.bindValue(":author_id", authorId);

    if (!query.exec()) {
        qCritical() << "Ошибка загрузки книг автора:" << query.lastError().text();
        endResetModel();
        return;
    }

    while (query.next()) {
        BookData book;
        book.id = query.value(0).toInt();
        book.title = query.value(1).toString();
        book.annotation = query.value(2).toString();
        book.coverPath = query.value(3).toString();
        book.authorId = query.value(4).toInt();
        book.authorEmail = query.value(5).toString();
        m_books.append(book);
    }

    endResetModel();
    qDebug() << "Загружено книг автора" << authorId << ":" << m_books.size();
}

void BookListModel::loadFavorites(int userId) {
    if (!m_db.isOpen()) {
        qWarning() << "База данных не открыта";
        return;
    }

    beginResetModel();
    m_books.clear();

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT b.id, b.author_id, b.title, b.annotation, b.cover_path, u.email "
        "FROM Books b "
        "JOIN Favorites f ON b.id = f.book_id "
        "LEFT JOIN Users u ON b.author_id = u.id "
        "WHERE f.user_id = :user_id "
        "ORDER BY f.added_at DESC"
        );
    query.bindValue(":user_id", userId);

    if (!query.exec()) {
        qCritical() << "Ошибка загрузки избранных книг:" << query.lastError().text();
        endResetModel();
        return;
    }

    while (query.next()) {
        BookData book;
        book.id = query.value(0).toInt();
        book.authorId = query.value(1).toInt();
        book.title = query.value(2).toString();
        book.annotation = query.value(3).toString();
        book.coverPath = query.value(4).toString();
        book.authorEmail = query.value(5).toString();
        m_books.append(book);
    }

    endResetModel();
    qDebug() << "Загружено избранных книг:" << m_books.size();
}


//#include "BookListModel.moc"