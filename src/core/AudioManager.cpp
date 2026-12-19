#include "AudioManager.h"
#include <QDebug>

AudioManager::AudioManager(QObject *parent)
    : QObject(parent)
    , m_isPlaying(false)
    , m_volume(50)
    , m_fadeDuration(1000)
{
    m_player = new QMediaPlayer(this);
    m_audioOutput = new QAudioOutput(this);

    m_player->setAudioOutput(m_audioOutput);
    m_audioOutput->setVolume(m_volume / 100.0);

    m_fadeAnimation = new QPropertyAnimation(m_audioOutput, "volume", this);
    m_fadeAnimation->setDuration(m_fadeDuration);

    connect(m_player, &QMediaPlayer::mediaStatusChanged, this,
            [this](QMediaPlayer::MediaStatus status) {
                if (status == QMediaPlayer::EndOfMedia) {
                    m_isPlaying = false;
                    emit playbackStateChanged(false);
                }
            });

    connect(m_player, &QMediaPlayer::errorOccurred, this,
            [this](QMediaPlayer::Error error) {
                Q_UNUSED(error);
                QString errorMsg = m_player->errorString();
                qCritical() << "AudioPlayer error:" << errorMsg;
                emit errorOccurred(errorMsg);
            });

    connect(m_fadeAnimation, &QPropertyAnimation::finished, this, [this]() {
        if (m_fadeAnimation->endValue().toFloat() <= 0.0f) {
            m_player->stop();
            m_isPlaying = false;
            m_currentTrack.clear();
            emit playbackStateChanged(false);
            emit trackChanged("");
            emit fadeFinished();

            if (!m_pendingTrack.isEmpty()) {
                QString next = m_pendingTrack;
                m_pendingTrack.clear();
                qDebug() << "Fade out завершён, переключаемся на:" << next;
                play(next);
            } else {
                qDebug() << "Fade out завершён, плеер остановлен";
            }
        } else {
            emit fadeFinished();
            qDebug() << "Fade in завершён";
        }
    });
}

AudioManager::~AudioManager() {
    if (m_player) {
        m_player->stop();
    }
}

void AudioManager::play(const QString &filePath) {
    if (filePath.isEmpty()) {
        emit errorOccurred("Путь к файлу пустой");
        return;
    }

    m_pendingTrack.clear();
    m_fadeAnimation->stop();

    QUrl url = QUrl::fromLocalFile(filePath);
    m_player->setSource(url);
    m_player->play();

    m_isPlaying = true;
    m_currentTrack = filePath;

    emit playbackStateChanged(true);
    emit trackChanged(filePath);

    fadeIn();

    qDebug() << "Воспроизведение:" << filePath;
}

void AudioManager::pause() {
    if (m_isPlaying) {
        m_player->pause();
        m_isPlaying = false;
        emit playbackStateChanged(false);
        qDebug() << "Пауза";
    }
}

void AudioManager::stop() {
    m_pendingTrack.clear();
    fadeOut();
}

void AudioManager::setVolume(int volume) {
    m_volume = qBound(0, volume, 100);
    if (m_audioOutput) {
        m_audioOutput->setVolume(m_volume / 100.0);
    }
    emit volumeChanged(m_volume);
    qDebug() << "Громкость:" << m_volume;
}

void AudioManager::fadeOut() {
    if (!m_audioOutput)
        return;

    m_fadeAnimation->stop();

    float currentVolume = m_audioOutput->volume();
    if (currentVolume <= 0.0f) {
        m_player->stop();
        m_isPlaying = false;
        m_currentTrack.clear();
        emit playbackStateChanged(false);
        emit trackChanged("");
        emit fadeFinished();

        if (!m_pendingTrack.isEmpty()) {
            QString next = m_pendingTrack;
            m_pendingTrack.clear();
            play(next);
        }
        return;
    }

    m_fadeAnimation->setStartValue(currentVolume);
    m_fadeAnimation->setEndValue(0.0f);
    m_fadeAnimation->setDuration(m_fadeDuration);
    m_fadeAnimation->start();

    qDebug() << "Fade out:" << currentVolume << "-> 0 за" << m_fadeDuration << "мс";
}

void AudioManager::fadeIn() {
    if (!m_audioOutput)
        return;

    m_fadeAnimation->stop();

    float targetVolume = m_volume / 100.0f;

    m_fadeAnimation->setStartValue(0.0f);
    m_fadeAnimation->setEndValue(targetVolume);
    m_fadeAnimation->setDuration(m_fadeDuration);
    m_fadeAnimation->start();

    qDebug() << "Fade in: 0 ->" << targetVolume << "за" << m_fadeDuration << "мс";
}

void AudioManager::fadeToTrack(const QString &filePath) {
    if (filePath.isEmpty()) {
        stop();
        return;
    }

    if (filePath == m_currentTrack) {
        if (m_fadeAnimation->state() == QAbstractAnimation::Running &&
            m_fadeAnimation->endValue().toFloat() <= 0.0f) {
            m_pendingTrack.clear();
            fadeIn();
        }
        return;
    }

    if (m_isPlaying || m_audioOutput->volume() > 0.01f) {
        m_pendingTrack = filePath;
        fadeOut();
    } else {
        play(filePath);
    }
}

bool AudioManager::isPlaying() const {
    return m_isPlaying;
}

QString AudioManager::currentTrack() const {
    return m_currentTrack;
}

int AudioManager::volume() const {
    return m_volume;
}

int AudioManager::fadeDuration() const {
    return m_fadeDuration;
}

void AudioManager::setFadeDuration(int ms) {
    m_fadeDuration = qBound(100, ms, 5000);
    qDebug() << "Длительность затухания:" << m_fadeDuration << "мс";
}