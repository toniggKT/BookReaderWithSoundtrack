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
};

class ParagraphModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum ParagraphRoles {
        IdRole = Qt::UserRole + 1,
        ChapterIdRole,
        TextRole,
        OrderIndexRole
    };

    explicit ParagraphModel(QObject *parent = nullptr);

    void setDatabase(QSqlDatabase db);

    Q_INVOKABLE void loadByChapterId(int chapterId);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

private:
    QList<ParagraphData> m_paragraphs;
    QSqlDatabase m_db;
};

#endif // PARAGRAPHMODEL_H