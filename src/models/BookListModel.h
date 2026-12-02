#ifndef BOOKLISTMODEL_H
#define BOOKLISTMODEL_H

#include <QObject>

class BookListModel : public QObject {
    Q_OBJECT
public:
    explicit BookListModel(QObject *parent = nullptr);
};

#endif // BOOKLISTMODEL_H