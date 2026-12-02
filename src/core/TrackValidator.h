#ifndef TRACKVALIDATOR_H
#define TRACKVALIDATOR_H

#include <QObject>

class TrackValidator : public QObject {
    Q_OBJECT
public:
    explicit TrackValidator(QObject *parent = nullptr);
};

#endif // TRACKVALIDATOR_H