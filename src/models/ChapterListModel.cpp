#include "ChapterListModel.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

ChapterListModel::ChapterListModel(QObject *parent)
    : QAbstractListModel(parent) {
}

void ChapterListModel::setDatabase(QSqlDatabase db) {
    m_db = db;
}

int ChapterListModel::rowCount(const QModelIndex &parent) const {
    Q_UNUSED(parent);
    return m_chapters.size();
}

QVariant ChapterListModel::data(const QModelIndex &index, int role) const {
    if (index.row() < 0 || index.row() >= m_chapters.size())
        return QVariant();

    const ChapterData &chapter = m_chapters[index.row()];

    switch (role) {
    case IdRole:
        return chapter.id;
    case BookIdRole:
        return chapter.bookId;
    case TitleRole:
        return chapter.title;
    case OrderIndexRole:
        return chapter.orderIndex;
    case StatusRole:
        return chapter.status;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> ChapterListModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles[IdRole] = "chapterId";
    roles[BookIdRole] = "bookId";
    roles[TitleRole] = "title";
    roles[OrderIndexRole] = "orderIndex";
    roles[StatusRole] = "status";
    return roles;
}

void ChapterListModel::loadByBookId(int bookId) {
    if (!m_db.isOpen()) {
        qWarning() << "База данных не открыта";
        return;
    }

    beginResetModel();
    m_chapters.clear();

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT id, book_id, title, order_index, status::text "
        "FROM Chapters "
        "WHERE book_id = :book_id "
        "ORDER BY order_index ASC"
        );
    query.bindValue(":book_id", bookId);

    if (!query.exec()) {
        qCritical() << "Ошибка загрузки глав:" << query.lastError().text();
        endResetModel();
        return;
    }

    while (query.next()) {
        ChapterData chapter;
        chapter.id = query.value(0).toInt();
        chapter.bookId = query.value(1).toInt();
        chapter.title = query.value(2).toString();
        chapter.orderIndex = query.value(3).toInt();
        chapter.status = query.value(4).toString();
        m_chapters.append(chapter);
    }

    endResetModel();
    qDebug() << "Загружено глав для книги" << bookId << ":" << m_chapters.size();
}

int ChapterListModel::getChapterId(int index) const {
    if (index < 0 || index >= m_chapters.size())
        return -1;
    return m_chapters[index].id;
}

QString ChapterListModel::getChapterTitle(int index) const {
    if (index < 0 || index >= m_chapters.size())
        return "";
    return m_chapters[index].title;
}

int ChapterListModel::getChapterOrderIndex(int index) const {
    if (index < 0 || index >= m_chapters.size())
        return -1;
    return m_chapters[index].orderIndex;
}

void ChapterListModel::clear() {
    beginResetModel();
    m_chapters.clear();
    endResetModel();
    qDebug() << "Модель глав очищена";
}

