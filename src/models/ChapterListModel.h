#ifndef CHAPTERLISTMODEL_H
#define CHAPTERLISTMODEL_H

#include <QAbstractListModel>
#include <QSqlDatabase>
#include <QList>

struct ChapterData {
    int id;
    int bookId;
    QString title;
    int orderIndex;
    QString status;
};

class ChapterListModel : public QAbstractListModel {
    Q_OBJECT

public:
    enum ChapterRoles {
        IdRole = Qt::UserRole + 1,
        BookIdRole,
        TitleRole,
        OrderIndexRole,
        StatusRole
    };

    explicit ChapterListModel(QObject *parent = nullptr);

    void setDatabase(QSqlDatabase db);

    Q_INVOKABLE void loadByBookId(int bookId);
    Q_INVOKABLE void clear();

    Q_INVOKABLE int getChapterId(int index) const;
    Q_INVOKABLE QString getChapterTitle(int index) const;
    Q_INVOKABLE int getChapterOrderIndex(int index) const;


    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

private:
    QList<ChapterData> m_chapters;
    QSqlDatabase m_db;
};

#endif // CHAPTERLISTMODEL_H