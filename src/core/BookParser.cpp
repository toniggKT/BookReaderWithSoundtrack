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

    // 1. Создаём запись книги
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

    // 2. Создаём главы и абзацы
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

    // 1. Проверяем, существует ли уже глава с таким номером
    query.prepare("SELECT id FROM Chapters WHERE book_id = :book_id AND order_index = :order_index");
    query.bindValue(":book_id", bookId);
    query.bindValue(":order_index", orderIndex);

    if (query.exec() && query.next()) {
        chapterId = query.value(0).toInt();

        // ОБНОВЛЕНИЕ СУЩЕСТВУЮЩЕЙ ГЛАВЫ
        QSqlQuery updateQuery(m_db);
        updateQuery.prepare("UPDATE Chapters SET title = :title WHERE id = :id");
        updateQuery.bindValue(":title", title);
        updateQuery.bindValue(":id", chapterId);

        if (!updateQuery.exec()) {
            m_lastError = "Ошибка обновления главы: " + updateQuery.lastError().text();
            return false;
        }

        // Удаляем старые абзацы перед добавлением новых
        QSqlQuery deleteParaQuery(m_db);
        deleteParaQuery.prepare("DELETE FROM Paragraphs WHERE chapter_id = :chapter_id");
        deleteParaQuery.bindValue(":chapter_id", chapterId);
        deleteParaQuery.exec();

        qDebug() << "Глава" << orderIndex << "обновлена (ID:" << chapterId << ")";
    } else {
        // СОЗДАНИЕ НОВОЙ ГЛАВЫ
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

    // 2. Добавляем абзацы (для новой или обновленной главы)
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

QString BookParser::lastError() const {
    return m_lastError;
}