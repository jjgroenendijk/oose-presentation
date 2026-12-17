-- Database layer: one table. The controller runs this file when it starts.
CREATE TABLE IF NOT EXISTS trees (
    id       serial PRIMARY KEY,
    species  text NOT NULL,
    location text NOT NULL,
    planted  integer NOT NULL
);
