#ifndef BOOKPARSER_H
#define BOOKPARSER_H

#include <QObject>

class BookParser : public QObject {
    Q_OBJECT
public:
    explicit BookParser(QObject *parent = nullptr);
};

#endif // BOOKPARSER_H