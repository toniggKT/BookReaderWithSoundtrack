#include "TrackValidator.h"
#include <QFileInfo>
#include <QDebug>

TrackValidator::TrackValidator(QObject *parent)
    : QObject(parent)
    , m_supportedFormats({"mp3", "wav", "ogg", "flac", "aac", "m4a"})
    , m_maxFileSize(50 * 1024 * 1024)
    , m_maxDuration(600)
{
}

bool TrackValidator::isValidAudioFile(const QString &filePath) const {
    QFileInfo fileInfo(filePath);

    if (!fileInfo.exists()) {
        qWarning() << "Файл не существует:" << filePath;
        return false;
    }

    if (!fileInfo.isFile()) {
        qWarning() << "Не является файлом:" << filePath;
        return false;
    }

    QString extension = fileInfo.suffix().toLower();
    if (!m_supportedFormats.contains(extension)) {
        qWarning() << "Неподдерживаемый формат:" << extension;
        return false;
    }

    if (fileInfo.size() > m_maxFileSize) {
        qWarning() << "Файл слишком большой:" << fileInfo.size() << "байт";
        return false;
    }

    return true;
}

QString TrackValidator::getSupportedFormats() const {
    return m_supportedFormats.join(", ");
}

qint64 TrackValidator::getFileSize(const QString &filePath) const {
    QFileInfo fileInfo(filePath);
    return fileInfo.exists() ? fileInfo.size() : -1;
}

bool TrackValidator::isValidDuration(int durationSeconds) const {
    return durationSeconds > 0 && durationSeconds <= m_maxDuration;
}