#include "BookParser.h"
#include <QFile>
#include <QTextStream>
#include <QDomDocument>
#include <QDebug>
#include <QFileInfo>
#include <QRegularExpression>
#include <QSqlQuery>
#include <QSqlError>

BookParser::BookParser(QObject *parent)
    : QObject(parent) {
}

void BookParser::setDatabase(QSqlDatabase db) {
    m_db = db;
}

QVariantList BookParser::parseFile(const QString &filePath) {
    QFileInfo fileInfo(filePath);
    QString extension = fileInfo.suffix().toLower();

    if (extension == "txt") {
        return parseTxtFile(filePath);
    } else if (extension == "fb2") {
        return parseFb2File(filePath);
    } else {
        m_lastError = "Неподдерживаемый формат файла: " + extension;
        qWarning() << m_lastError;
        return QVariantList();
    }
}

QVariantList BookParser::parseTxtFile(const QString &filePath) {
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly | QIODeviceBase::Text)) {
        m_lastError = "Не удалось открыть файл: " + filePath;
        qCritical() << m_lastError;
        return QVariantList();
    }

    QTextStream stream(&file);
    QString content = stream.readAll();
    file.close();

    QList<Paragraph> paragraphs = splitTextIntoParagraphs(content);

    Chapter chapter;
    chapter.title = "Глава 1";
    chapter.orderIndex = 1;
    chapter.paragraphs = paragraphs;

    QVariantList result;
    QVariantMap chapterMap;
    chapterMap["title"] = chapter.title;
    chapterMap["orderIndex"] = chapter.orderIndex;

    QVariantList paragraphsList;
    for (const Paragraph &p : chapter.paragraphs) {
        QVariantMap paraMap;
        paraMap["orderIndex"] = p.orderIndex;
        paraMap["text"] = p.text;
        paragraphsList.append(paraMap);
    }
    chapterMap["paragraphs"] = paragraphsList;
    result.append(chapterMap);

    qDebug() << "TXT файл успешно распарсен. Абзацев:" << paragraphs.size();
    return result;
}

QVariantList BookParser::parseFb2File(const QString &filePath) {
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly | QIODeviceBase::Text)) {
        m_lastError = "Не удалось открыть FB2 файл: " + filePath;
        qCritical() << m_lastError;
        return QVariantList();
    }

    QDomDocument doc;
    if (!doc.setContent(&file)) {
        m_lastError = "Ошибка парсинга XML в FB2 файле";
        qCritical() << m_lastError;
        file.close();
        return QVariantList();
    }
    file.close();

    QVariantList result;
    QDomElement root = doc.documentElement();
    QDomNodeList bodyNodes = root.elementsByTagName("body");

    for (int i = 0; i < bodyNodes.count(); ++i) {
        QDomElement bodyElement = bodyNodes.at(i).toElement();
        QDomNodeList sectionNodes = bodyElement.elementsByTagName("section");

        for (int j = 0; j < sectionNodes.count(); ++j) {
            QDomElement sectionElement = sectionNodes.at(j).toElement();

            QVariantMap chapterMap;
            chapterMap["orderIndex"] = j + 1;

            QDomNodeList titleNodes = sectionElement.elementsByTagName("title");
            if (titleNodes.count() > 0) {
                QDomElement titleElement = titleNodes.at(0).toElement();
                chapterMap["title"] = titleElement.text().trimmed();
            } else {
                chapterMap["title"] = "Глава " + QString::number(j + 1);
            }

            QDomNodeList paragraphNodes = sectionElement.elementsByTagName("p");
            QVariantList paragraphsList;
            int paragraphIndex = 1;

            for (int k = 0; k < paragraphNodes.count(); ++k) {
                QDomElement paragraphElement = paragraphNodes.at(k).toElement();
                QString text = paragraphElement.text().trimmed();

                if (!text.isEmpty()) {
                    QVariantMap paraMap;
                    paraMap["orderIndex"] = paragraphIndex++;
                    paraMap["text"] = text;
                    paragraphsList.append(paraMap);
                }
            }

            chapterMap["paragraphs"] = paragraphsList;

            if (!paragraphsList.isEmpty()) {
                result.append(chapterMap);
            }
        }
    }

    qDebug() << "FB2 файл успешно распарсен. Глав:" << result.size();
    return result;
}

QList<Paragraph> BookParser::splitTextIntoParagraphs(const QString &text) {
    QList<Paragraph> paragraphs;
    QStringList rawParagraphs = text.split("\n\n", Qt::SkipEmptyParts);
    int index = 1;
    for (const QString &rawParagraph : rawParagraphs) {
        QString cleanedText = rawParagraph.trimmed();
        cleanedText.replace("\n", " ");
        cleanedText.replace(QRegularExpression("\\s+"), " ");
        if (!cleanedText.isEmpty()) {
            Paragraph paragraph;
            paragraph.orderIndex = index++;
            paragraph.text = cleanedText;
            paragraphs.append(paragraph);
        }
    }
    return paragraphs;
}

QString BookParser::extractTextFromFb2Node(const QDomNode &node) {
    QString text;
    QDomNode child = node.firstChild();

    while (!child.isNull()) {
        if (child.isText()) {
            text += child.toText().data();
        } else if (child.isElement()) {
            text += extractTextFromFb2Node(child);
        }
        child = child.nextSibling();
    }

    return text;
}

bool BookParser::saveBook(int userId, const QString &title, const QString &annotation,
                          const QString &coverPath, const QVariantList &chapters) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        qCritical() << m_lastError;
        return false;
    }

    QSqlQuery query(m_db);

    query.prepare(
        "INSERT INTO Books (author_id, title, annotation, cover_path) "
        "VALUES (:author_id, :title, :annotation, :cover_path) "
        "RETURNING id"
        );
    query.bindValue(":author_id", userId);
    query.bindValue(":title", title);
    query.bindValue(":annotation", annotation);
    query.bindValue(":cover_path", coverPath);

    if (!query.exec()) {
        m_lastError = "Ошибка создания книги: " + query.lastError().text();
        qCritical() << m_lastError;
        return false;
    }

    if (!query.next()) {
        m_lastError = "Не удалось получить ID книги";
        return false;
    }

    int bookId = query.value(0).toInt();
    qDebug() << "Книга создана с ID:" << bookId;

    for (const QVariant &chapterVar : chapters) {
        QVariantMap chapterMap = chapterVar.toMap();

        QSqlQuery chapterQuery(m_db);
        chapterQuery.prepare(
            "INSERT INTO Chapters (book_id, title, order_index, status) "
            "VALUES (:book_id, :title, :order_index, 'published') "
            "RETURNING id"
            );
        chapterQuery.bindValue(":book_id", bookId);
        chapterQuery.bindValue(":title", chapterMap["title"].toString());
        chapterQuery.bindValue(":order_index", chapterMap["orderIndex"].toInt());

        if (!chapterQuery.exec() || !chapterQuery.next()) {
            m_lastError = "Ошибка создания главы: " + chapterQuery.lastError().text();
            qCritical() << m_lastError;
            return false;
        }

        int chapterId = chapterQuery.value(0).toInt();

        QVariantList paragraphs = chapterMap["paragraphs"].toList();
        for (const QVariant &paraVar : paragraphs) {
            QVariantMap paraMap = paraVar.toMap();

            QSqlQuery paraQuery(m_db);
            paraQuery.prepare(
                "INSERT INTO Paragraphs (chapter_id, text, order_index) "
                "VALUES (:chapter_id, :text, :order_index)"
                );
            paraQuery.bindValue(":chapter_id", chapterId);
            paraQuery.bindValue(":text", paraMap["text"].toString());
            paraQuery.bindValue(":order_index", paraMap["orderIndex"].toInt());

            if (!paraQuery.exec()) {
                m_lastError = "Ошибка создания абзаца: " + paraQuery.lastError().text();
                qCritical() << m_lastError;
                return false;
            }
        }
    }

    qDebug() << "Книга успешно сохранена в БД";
    return true;
}

bool BookParser::updateBook(int bookId, const QString &title,
                            const QString &annotation, const QString &coverPath) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return false;
    }

    QSqlQuery query(m_db);
    query.prepare(
        "UPDATE Books SET title = :title, annotation = :annotation, cover_path = :cover_path "
        "WHERE id = :id"
        );
    query.bindValue(":title", title);
    query.bindValue(":annotation", annotation);
    query.bindValue(":cover_path", coverPath);
    query.bindValue(":id", bookId);

    if (!query.exec()) {
        m_lastError = "Ошибка обновления книги: " + query.lastError().text();
        qCritical() << m_lastError;
        return false;
    }

    qDebug() << "Книга ID:" << bookId << "успешно обновлена";
    return true;
}

bool BookParser::saveOrUpdateChapter(int bookId, const QString &title,
                                     int orderIndex, const QVariantList &paragraphs) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return false;
    }

    QSqlQuery query(m_db);
    int chapterId = -1;

    query.prepare("SELECT id FROM Chapters WHERE book_id = :book_id AND order_index = :order_index");
    query.bindValue(":book_id", bookId);
    query.bindValue(":order_index", orderIndex);

    if (query.exec() && query.next()) {
        chapterId = query.value(0).toInt();

        QSqlQuery updateQuery(m_db);
        updateQuery.prepare("UPDATE Chapters SET title = :title WHERE id = :id");
        updateQuery.bindValue(":title", title);
        updateQuery.bindValue(":id", chapterId);

        if (!updateQuery.exec()) {
            m_lastError = "Ошибка обновления главы: " + updateQuery.lastError().text();
            return false;
        }

        QSqlQuery deleteParaQuery(m_db);
        deleteParaQuery.prepare("DELETE FROM Paragraphs WHERE chapter_id = :chapter_id");
        deleteParaQuery.bindValue(":chapter_id", chapterId);
        deleteParaQuery.exec();

        qDebug() << "Глава" << orderIndex << "обновлена (ID:" << chapterId << ")";
    } else {
        QSqlQuery insertQuery(m_db);
        insertQuery.prepare(
            "INSERT INTO Chapters (book_id, title, order_index, status) "
            "VALUES (:book_id, :title, :order_index, 'published') "
            "RETURNING id"
            );
        insertQuery.bindValue(":book_id", bookId);
        insertQuery.bindValue(":title", title);
        insertQuery.bindValue(":order_index", orderIndex);

        if (!insertQuery.exec() || !insertQuery.next()) {
            m_lastError = "Ошибка создания главы: " + insertQuery.lastError().text();
            return false;
        }
        chapterId = insertQuery.value(0).toInt();
        qDebug() << "Создана новая глава" << orderIndex << "(ID:" << chapterId << ")";
    }

    // Добавляем абзацы
    for (const QVariant &paraVar : paragraphs) {
        QVariantMap paraMap = paraVar.toMap();

        QSqlQuery paraQuery(m_db);
        paraQuery.prepare(
            "INSERT INTO Paragraphs (chapter_id, text, order_index) "
            "VALUES (:chapter_id, :text, :order_index)"
            );
        paraQuery.bindValue(":chapter_id", chapterId);
        paraQuery.bindValue(":text", paraMap["text"].toString());
        paraQuery.bindValue(":order_index", paraMap["orderIndex"].toInt());

        if (!paraQuery.exec()) {
            m_lastError = "Ошибка создания абзаца: " + paraQuery.lastError().text();
            return false;
        }
    }

    return true;
}

bool BookParser::saveSoundtrack(int paragraphId, const QString &trackPath) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return false;
    }

    QSqlQuery query(m_db);
    query.prepare(
        "INSERT INTO UserTracks (paragraph_id, track_path) "
        "VALUES (:paragraph_id, :track_path) "
        "ON CONFLICT (paragraph_id) DO UPDATE SET track_path = :track_path"
        );
    query.bindValue(":paragraph_id", paragraphId);
    query.bindValue(":track_path", trackPath);

    if (!query.exec()) {
        m_lastError = "Ошибка сохранения саундтрека: " + query.lastError().text();
        qCritical() << m_lastError;
        return false;
    }

    qDebug() << "Саундтрек сохранен для абзаца:" << paragraphId;
    return true;
}

int BookParser::getOrCreateUserTrack(int userId, const QString &name,
                                     const QString &filePath) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return -1;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT id FROM UserTracks WHERE user_id = :user_id AND file_path = :file_path");
    query.bindValue(":user_id", userId);
    query.bindValue(":file_path", filePath);

    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }

    QSqlQuery insertQuery(m_db);
    insertQuery.prepare(
        "INSERT INTO UserTracks (user_id, name, file_path) "
        "VALUES (:user_id, :name, :file_path) "
        "RETURNING id"
        );
    insertQuery.bindValue(":user_id", userId);
    insertQuery.bindValue(":name", name);
    insertQuery.bindValue(":file_path", filePath);

    if (!insertQuery.exec() || !insertQuery.next()) {
        m_lastError = "Ошибка создания UserTrack: " + insertQuery.lastError().text();
        return -1;
    }

    return insertQuery.value(0).toInt();
}

bool BookParser::attachTrackToParagraphRange(int chapterId, int userId,
                                             int fromOrderIndex, int toOrderIndex,
                                             const QString &trackPath,
                                             const QString &trackName) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return false;
    }

    if (trackPath.isEmpty()) {
        m_lastError = "Путь к треку пустой";
        return false;
    }

    if (fromOrderIndex > toOrderIndex) {
        m_lastError = "Некорректный диапазон абзацев";
        return false;
    }

    // Находим ID абзацев
    QSqlQuery findStart(m_db);
    findStart.prepare(
        "SELECT id FROM Paragraphs WHERE chapter_id = :chapter_id AND order_index = :order_index"
        );
    findStart.bindValue(":chapter_id", chapterId);
    findStart.bindValue(":order_index", fromOrderIndex);

    if (!findStart.exec() || !findStart.next()) {
        m_lastError = "Начальный абзац не найден";
        return false;
    }
    int startParagraphId = findStart.value(0).toInt();

    QSqlQuery findEnd(m_db);
    findEnd.prepare(
        "SELECT id FROM Paragraphs WHERE chapter_id = :chapter_id AND order_index = :order_index"
        );
    findEnd.bindValue(":chapter_id", chapterId);
    findEnd.bindValue(":order_index", toOrderIndex);

    if (!findEnd.exec() || !findEnd.next()) {
        m_lastError = "Конечный абзац не найден";
        return false;
    }
    int endParagraphId = findEnd.value(0).toInt();

    // Находим или создаём UserTrack
    int userTrackId = getOrCreateUserTrack(userId, trackName, trackPath);
    if (userTrackId < 0) {
        return false;
    }

    // Определяем order_index
    QSqlQuery maxOrder(m_db);
    maxOrder.prepare(
        "SELECT COALESCE(MAX(order_index), 0) FROM AudioTracks WHERE chapter_id = :chapter_id"
        );
    maxOrder.bindValue(":chapter_id", chapterId);
    int nextOrder = 1;
    if (maxOrder.exec() && maxOrder.next()) {
        nextOrder = maxOrder.value(0).toInt() + 1;
    }

    // Вставляем запись
    QSqlQuery insertAudio(m_db);
    insertAudio.prepare(
        "INSERT INTO AudioTracks (chapter_id, user_track_id, start_paragraph_id, "
        "end_paragraph_id, order_index) "
        "VALUES (:chapter_id, :user_track_id, :start_id, :end_id, :order_index)"
        );
    insertAudio.bindValue(":chapter_id", chapterId);
    insertAudio.bindValue(":user_track_id", userTrackId);
    insertAudio.bindValue(":start_id", startParagraphId);
    insertAudio.bindValue(":end_id", endParagraphId);
    insertAudio.bindValue(":order_index", nextOrder);

    if (!insertAudio.exec()) {
        m_lastError = "Ошибка создания AudioTrack: " + insertAudio.lastError().text();
        return false;
    }

    qDebug() << "AudioTrack создан: глава" << chapterId
             << ", абзацы" << fromOrderIndex << "-" << toOrderIndex
             << ", трек:" << trackName;
    return true;
}

int BookParser::getChapterId(int bookId, int orderIndex) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return -1;
    }

    QSqlQuery query(m_db);
    query.prepare("SELECT id FROM Chapters WHERE book_id = :book_id AND order_index = :order_index");
    query.bindValue(":book_id", bookId);
    query.bindValue(":order_index", orderIndex);

    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }

    m_lastError = "Глава не найдена";
    return -1;
}

QString BookParser::getFirstTrackForChapter(int chapterId) {
    if (!m_db.isOpen()) {
        return "";
    }

    QSqlQuery query(m_db);
    query.prepare(
        "SELECT ut.file_path "
        "FROM AudioTracks at "
        "JOIN UserTracks ut ON at.user_track_id = ut.id "
        "WHERE at.chapter_id = :chapter_id "
        "ORDER BY at.order_index ASC "
        "LIMIT 1"
        );
    query.bindValue(":chapter_id", chapterId);

    if (query.exec() && query.next()) {
        return query.value(0).toString();
    }

    return "";
}

bool BookParser::removeAudioTracksForChapter(int chapterId) {
    if (!m_db.isOpen()) {
        m_lastError = "База данных не открыта";
        return false;
    }

    QSqlQuery query(m_db);
    query.prepare("DELETE FROM AudioTracks WHERE chapter_id = :chapter_id");
    query.bindValue(":chapter_id", chapterId);

    if (!query.exec()) {
        m_lastError = "Ошибка удаления AudioTracks: " + query.lastError().text();
        return false;
    }

    qDebug() << "Удалены старые AudioTracks для главы" << chapterId;
    return true;
}

QString BookParser::lastError() const {
    return m_lastError;
}