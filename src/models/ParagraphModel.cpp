#include "ParagraphModel.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

ParagraphModel::ParagraphModel(QObject *parent)
    : QAbstractListModel(parent) {
}

void ParagraphModel::setDatabase(QSqlDatabase db) {
    m_db = db;
}

int ParagraphModel::rowCount(const QModelIndex &parent) const {
    Q_UNUSED(parent);
    return m_paragraphs.size();
}

QVariant ParagraphModel::data(const QModelIndex &index, int role) const {
    if (index.row() < 0 || index.row() >= m_paragraphs.size())
        return QVariant();

    const ParagraphData &para = m_paragraphs[index.row()];

    switch (role) {
    case IdRole:
        return para.id;
    case ChapterIdRole:
        return para.chapterId;
    case TextRole:
        return para.text;
    case OrderIndexRole:
        return para.orderIndex;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> ParagraphModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles[IdRole] = "paragraphId";
    roles[ChapterIdRole] = "chapterId";
    roles[TextRole] = "text";
    roles[OrderIndexRole] = "orderIndex";
    return roles;
}

void ParagraphModel::loadByChapterId(int chapterId) {
    if (!m_db.isOpen()) {
        qWarning() << "База данных не открыта";
        return;
    }

    beginResetModel();
    m_paragraphs.clear();

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT id, chapter_id, text, order_index "
        "FROM Paragraphs "
        "WHERE chapter_id = :chapter_id "
        "ORDER BY order_index ASC"
        );
    query.bindValue(":chapter_id", chapterId);

    if (!query.exec()) {
        qCritical() << "Ошибка загрузки абзацев:" << query.lastError().text();
        endResetModel();
        return;
    }

    while (query.next()) {
        ParagraphData para;
        para.id = query.value(0).toInt();
        para.chapterId = query.value(1).toInt();
        para.text = query.value(2).toString();
        para.orderIndex = query.value(3).toInt();
        m_paragraphs.append(para);
    }

    endResetModel();
    qDebug() << "Загружено абзацев для главы" << chapterId << ":" << m_paragraphs.size();
}