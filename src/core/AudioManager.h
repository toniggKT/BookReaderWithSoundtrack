#ifndef AUDIOMANAGER_H
#define AUDIOMANAGER_H

#include <QObject>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QUrl>
#include <QPropertyAnimation>

class AudioManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool isPlaying READ isPlaying NOTIFY playbackStateChanged)
    Q_PROPERTY(QString currentTrack READ currentTrack NOTIFY trackChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(int fadeDuration READ fadeDuration WRITE setFadeDuration)

public:
    explicit AudioManager(QObject *parent = nullptr);
    ~AudioManager();

    Q_INVOKABLE void play(const QString &filePath);
    Q_INVOKABLE void pause();
    Q_INVOKABLE void stop();
    Q_INVOKABLE void setVolume(int volume);

    Q_INVOKABLE void fadeOut();
    Q_INVOKABLE void fadeIn();
    Q_INVOKABLE void fadeToTrack(const QString &filePath);

    Q_INVOKABLE bool isPlaying() const;
    Q_INVOKABLE QString currentTrack() const;
    Q_INVOKABLE int volume() const;
    Q_INVOKABLE int fadeDuration() const;
    Q_INVOKABLE void setFadeDuration(int ms);

signals:
    void playbackStateChanged(bool isPlaying);
    void trackChanged(const QString &filePath);
    void volumeChanged(int volume);
    void errorOccurred(const QString &error);
    void fadeFinished();

private:
    QMediaPlayer *m_player;
    QAudioOutput *m_audioOutput;
    bool m_isPlaying;
    QString m_currentTrack;
    QString m_pendingTrack;
    int m_volume;
    int m_fadeDuration;

    QPropertyAnimation *m_fadeAnimation;
};

#endif // AUDIOMANAGER_H