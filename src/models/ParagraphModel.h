#ifndef PARAGRAPHMODEL_H
#define PARAGRAPHMODEL_H

#include <QAbstractListModel>
#include <QSqlDatabase>
#include <QList>

struct ParagraphData {
    int id;
    int chapterId;
    QString text;
    int orderIndex;
    QString trackPath;
};

class ParagraphModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum ParagraphRoles {
        IdRole = Qt::UserRole + 1,
        ChapterIdRole,
        TextRole,
        OrderIndexRole,
        TrackPathRole,
        HasTrackRole
    };

    explicit ParagraphModel(QObject *parent = nullptr);

    void setDatabase(QSqlDatabase db);

    Q_INVOKABLE void loadByChapterId(int chapterId);
    Q_INVOKABLE void clear();

    Q_INVOKABLE int getParagraphId(int index) const;
    Q_INVOKABLE QString getTrackPath(int index) const;
    Q_INVOKABLE int getFirstTrackIndex() const;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

private:
    QList<ParagraphData> m_paragraphs;
    QSqlDatabase m_db;
};

#endif // PARAGRAPHMODEL_H