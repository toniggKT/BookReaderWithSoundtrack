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
    case TrackPathRole:
        return para.trackPath;
    case HasTrackRole:
        return !para.trackPath.isEmpty();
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
    roles[TrackPathRole] = "trackPath";
    roles[HasTrackRole] = "hasTrack";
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
        "SELECT p.id, p.chapter_id, p.text, p.order_index, "
        "COALESCE(( "
        "    SELECT ut.file_path "
        "    FROM AudioTracks at "
        "    JOIN UserTracks ut ON at.user_track_id = ut.id "
        "    WHERE at.chapter_id = p.chapter_id "
        "      AND p.id BETWEEN at.start_paragraph_id AND at.end_paragraph_id "
        "    LIMIT 1 "
        "), '') AS track_path "
        "FROM Paragraphs p "
        "WHERE p.chapter_id = :chapter_id "
        "ORDER BY p.order_index ASC"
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
        para.trackPath = query.value(4).toString();
        m_paragraphs.append(para);
    }

    endResetModel();
    qDebug() << "Загружено абзацев для главы" << chapterId
             << ":" << m_paragraphs.size()
             << ", первый трек на индексе:" << getFirstTrackIndex();
}

void ParagraphModel::clear() {
    beginResetModel();
    m_paragraphs.clear();
    endResetModel();
    qDebug() << "Модель абзацев очищена";
}

int ParagraphModel::getParagraphId(int index) const {
    if (index < 0 || index >= m_paragraphs.size())
        return -1;
    return m_paragraphs[index].id;
}

QString ParagraphModel::getTrackPath(int index) const {
    if (index < 0 || index >= m_paragraphs.size())
        return "";
    return m_paragraphs[index].trackPath;
}

int ParagraphModel::getFirstTrackIndex() const {
    for (int i = 0; i < m_paragraphs.size(); ++i) {
        if (!m_paragraphs[i].trackPath.isEmpty()) {
            return i;
        }
    }
    return -1;
}