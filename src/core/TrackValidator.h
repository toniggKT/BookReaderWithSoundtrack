#ifndef TRACKVALIDATOR_H
#define TRACKVALIDATOR_H

#include <QObject>
#include <QString>
#include <QStringList>

class TrackValidator : public QObject {
    Q_OBJECT

public:
    explicit TrackValidator(QObject *parent = nullptr);

    Q_INVOKABLE bool isValidAudioFile(const QString &filePath) const;
    Q_INVOKABLE QString getSupportedFormats() const;
    Q_INVOKABLE qint64 getFileSize(const QString &filePath) const;
    Q_INVOKABLE bool isValidDuration(int durationSeconds) const;

private:
    QStringList m_supportedFormats;
    qint64 m_maxFileSize;
    int m_maxDuration;
};

#endif // TRACKVALIDATOR_H