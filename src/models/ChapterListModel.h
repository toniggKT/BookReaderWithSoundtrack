#ifndef CHAPTERLISTMODEL_H
#define CHAPTERLISTMODEL_H

#include <QObject>

class ChapterListModel : public QObject {
    Q_OBJECT
public:
    explicit ChapterListModel(QObject *parent = nullptr);
};

#endif // CHAPTERLISTMODEL_H