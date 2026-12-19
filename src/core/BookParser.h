#ifndef BOOKPARSER_H
#define BOOKPARSER_H

#include <QObject>
#include <QString>
#include <QStringList>
#include <QList>
#include <QDomDocument>
#include <QVariant>
#include <QVariantList>
#include <QVariantMap>
#include <QSqlDatabase>

struct Paragraph {
    int orderIndex;
    QString text;
};

struct Chapter {
    QString title;
    int orderIndex;
    QList<Paragraph> paragraphs;
};

class BookParser : public QObject {
    Q_OBJECT

public:
    explicit BookParser(QObject *parent = nullptr);

    void setDatabase(QSqlDatabase db);

    Q_INVOKABLE QVariantList parseFile(const QString &filePath);
    Q_INVOKABLE QVariantList parseTxtFile(const QString &filePath);
    Q_INVOKABLE QVariantList parseFb2File(const QString &filePath);

    Q_INVOKABLE bool saveBook(int userId, const QString &title,
                              const QString &annotation,
                              const QString &coverPath,
                              const QVariantList &chapters);

    Q_INVOKABLE QString lastError() const;
    Q_INVOKABLE bool saveOrUpdateChapter(int bookId, const QString &title,
                                         int orderIndex, const QVariantList &paragraphs);
    Q_INVOKABLE bool updateBook(int bookId, const QString &title,
                                const QString &annotation, const QString &coverPath);
    Q_INVOKABLE bool saveSoundtrack(int paragraphId, const QString &trackPath);

    Q_INVOKABLE int getOrCreateUserTrack(int userId, const QString &name,
                                         const QString &filePath);

    Q_INVOKABLE bool attachTrackToParagraphRange(int chapterId, int userId,
                                                 int fromOrderIndex, int toOrderIndex,
                                                 const QString &trackPath,
                                                 const QString &trackName);

    Q_INVOKABLE int getChapterId(int bookId, int orderIndex);
    Q_INVOKABLE bool removeAudioTracksForChapter(int chapterId);

    Q_INVOKABLE QString getFirstTrackForChapter(int chapterId);

private:
    QList<Paragraph> splitTextIntoParagraphs(const QString &text);
    QString extractTextFromFb2Node(const QDomNode &node);

    QSqlDatabase m_db;
    QString m_lastError;
};

#endif // BOOKPARSER_H