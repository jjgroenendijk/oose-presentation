-- Database layer: one table. The controller runs this file when it starts.
CREATE TABLE IF NOT EXISTS trees (
    id      serial PRIMARY KEY,
    name    text NOT NULL,
    species text NOT NULL
);
