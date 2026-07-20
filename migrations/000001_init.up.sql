CREATE SCHEMA todo;

CREATE TABLE todo.users (
    id SERIAL PRIMARY KEY,
    version BIGINT NOT NULL DEFAULT 1,

    fullname VARCHAR(100) NOT NULL UNIQUE
        CHECK (char_length(fullname) BETWEEN 3 AND 100),
    phone_number VARCHAR(15) NOT NULL UNIQUE
        CHECK (phone_number ~ '^\+?[1-9]\d{1,14}$'),

    username VARCHAR(50) NOT NULL UNIQUE
        CHECK (char_length(username) BETWEEN 3 AND 50),
    email VARCHAR(100) NOT NULL UNIQUE
        CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    password_hash VARCHAR(255) NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE todo.tasks (
    id SERIAL PRIMARY KEY,
    version BIGINT NOT NULL DEFAULT 1,

    title VARCHAR(100) NOT NULL
        CHECK (char_length(title) BETWEEN 1 AND 100),
    description TEXT
        CHECK (char_length(title) BETWEEN 1 AND 1000),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_progress', 'completed')),
    completed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,

    CHECK(
        (completed = FALSE AND completed_at IS NULL)
        OR
        (completed = TRUE AND completed_at IS NOT NULL AND completed_at >= created_at)
    ),

    author_user_id INTEGER NOT NULL REFERENCES todo.users(id) ON DELETE CASCADE
);
