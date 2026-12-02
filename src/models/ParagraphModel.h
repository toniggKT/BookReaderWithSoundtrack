#ifndef PARAGRAPHMODEL_H
#define PARAGRAPHMODEL_H

#include <QObject>

class ParagraphModel : public QObject {
    Q_OBJECT
public:
    explicit ParagraphModel(QObject *parent = nullptr);
};

#endif // PARAGRAPHMODEL_H