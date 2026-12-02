DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'chapter_status') THEN
        CREATE TYPE chapter_status AS ENUM ('draft', 'published');
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS Users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    avatar_path VARCHAR(500),
    about TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_users_email ON Users(email);

CREATE TABLE IF NOT EXISTS Books (
    id SERIAL PRIMARY KEY,
    author_id INTEGER NOT NULL,
    title VARCHAR(500) NOT NULL,
    annotation TEXT,
    cover_path VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_books_author FOREIGN KEY (author_id) REFERENCES Users(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_books_author ON Books(author_id);
CREATE INDEX IF NOT EXISTS idx_books_title ON Books(title);

CREATE TABLE IF NOT EXISTS Chapters (
    id SERIAL PRIMARY KEY,
    book_id INTEGER NOT NULL,
    title VARCHAR(500),
    order_index INTEGER NOT NULL,
    status chapter_status NOT NULL DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_chapters_book FOREIGN KEY (book_id) REFERENCES Books(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_chapters_book ON Chapters(book_id, order_index);

CREATE TABLE IF NOT EXISTS Paragraphs (
    id SERIAL PRIMARY KEY,
    chapter_id INTEGER NOT NULL,
    text TEXT NOT NULL,
    order_index INTEGER NOT NULL,
    CONSTRAINT fk_paragraphs_chapter FOREIGN KEY (chapter_id) REFERENCES Chapters(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_paragraphs_chapter ON Paragraphs(chapter_id, order_index);

CREATE TABLE IF NOT EXISTS UserTracks (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    name VARCHAR(500) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    duration_seconds INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_tracks_owner FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_user_tracks_owner ON UserTracks(user_id);

CREATE TABLE IF NOT EXISTS AudioTracks (
    id SERIAL PRIMARY KEY,
    chapter_id INTEGER NOT NULL,
    user_track_id INTEGER NOT NULL,
    start_paragraph_id INTEGER NOT NULL,
    end_paragraph_id INTEGER NOT NULL,
    order_index INTEGER NOT NULL,
    CONSTRAINT fk_audio_tracks_chapter FOREIGN KEY (chapter_id) REFERENCES Chapters(id) ON DELETE CASCADE,
    CONSTRAINT fk_audio_tracks_user_track FOREIGN KEY (user_track_id) REFERENCES UserTracks(id) ON DELETE CASCADE,
    CONSTRAINT fk_audio_tracks_start_paragraph FOREIGN KEY (start_paragraph_id) REFERENCES Paragraphs(id) ON DELETE CASCADE,
    CONSTRAINT fk_audio_tracks_end_paragraph FOREIGN KEY (end_paragraph_id) REFERENCES Paragraphs(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_audio_tracks_chapter ON AudioTracks(chapter_id, order_index);

CREATE TABLE IF NOT EXISTS Favorites (
    user_id INTEGER NOT NULL,
    book_id INTEGER NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, book_id),
    CONSTRAINT fk_favorites_user FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
    CONSTRAINT fk_favorites_book FOREIGN KEY (book_id) REFERENCES Books(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Bookmarks (
    user_id INTEGER NOT NULL,
    book_id INTEGER NOT NULL,
    chapter_id INTEGER NOT NULL,
    paragraph_index INTEGER NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, book_id),
    CONSTRAINT fk_bookmarks_user FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
    CONSTRAINT fk_bookmarks_book FOREIGN KEY (book_id) REFERENCES Books(id) ON DELETE CASCADE,
    CONSTRAINT fk_bookmarks_chapter FOREIGN KEY (chapter_id) REFERENCES Chapters(id) ON DELETE CASCADE
);

CREATE OR REPLACE FUNCTION update_book_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_book_updated_at ON Books;
CREATE TRIGGER trigger_book_updated_at
    BEFORE UPDATE ON Books
    FOR EACH ROW
    EXECUTE FUNCTION update_book_updated_at();




