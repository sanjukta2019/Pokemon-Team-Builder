-- =========================================
-- Extension
-- =========================================
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =========================================
-- Requirement 1: Core Tables
-- =========================================

CREATE TABLE pokemon_type (
    id   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT UNIQUE NOT NULL
);

CREATE TABLE pokemon (
    id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name    TEXT NOT NULL,
    type_id UUID NOT NULL REFERENCES pokemon_type(id),
    image   TEXT,
    power   INT NOT NULL CHECK (power BETWEEN 10 AND 100),
    life    INT NOT NULL CHECK (life BETWEEN 50 AND 100)
);

CREATE TABLE weakness (
    id     UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type1  UUID NOT NULL REFERENCES pokemon_type(id),
    type2  UUID NOT NULL REFERENCES pokemon_type(id),
    factor FLOAT NOT NULL
);

-- =========================================
-- Requirement 4: Team Tables
-- =========================================

CREATE TABLE team (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name       TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE team_pokemon (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    team_id    UUID NOT NULL REFERENCES team(id) ON DELETE CASCADE,
    pokemon_id UUID NOT NULL REFERENCES pokemon(id),
    slot_index INT NOT NULL CHECK (slot_index BETWEEN 1 AND 6),
    UNIQUE (team_id, slot_index)
);

-- =========================================
-- View: Team Total Power
-- =========================================

CREATE VIEW team_with_power AS
SELECT
    t.id   AS team_id,
    t.name,
    SUM(p.power) AS total_power
FROM team t
JOIN team_pokemon tp ON tp.team_id = t.id
JOIN pokemon p ON p.id = tp.pokemon_id
GROUP BY t.id, t.name;

-- =========================================
-- Requirement 2: Seed Data (Types & Weakness)
-- =========================================

INSERT INTO pokemon_type (name) VALUES
('fire'),
('water'),
('grass');

INSERT INTO weakness (type1, type2, factor)
VALUES
-- fire
((SELECT id FROM pokemon_type WHERE name='fire'),
 (SELECT id FROM pokemon_type WHERE name='fire'), 1.0),
((SELECT id FROM pokemon_type WHERE name='fire'),
 (SELECT id FROM pokemon_type WHERE name='water'), 0.5),
((SELECT id FROM pokemon_type WHERE name='fire'),
 (SELECT id FROM pokemon_type WHERE name='grass'), 2.0),

-- water
((SELECT id FROM pokemon_type WHERE name='water'),
 (SELECT id FROM pokemon_type WHERE name='fire'), 2.0),
((SELECT id FROM pokemon_type WHERE name='water'),
 (SELECT id FROM pokemon_type WHERE name='water'), 1.0),
((SELECT id FROM pokemon_type WHERE name='water'),
 (SELECT id FROM pokemon_type WHERE name='grass'), 0.5),

-- grass
((SELECT id FROM pokemon_type WHERE name='grass'),
 (SELECT id FROM pokemon_type WHERE name='fire'), 0.5),
((SELECT id FROM pokemon_type WHERE name='grass'),
 (SELECT id FROM pokemon_type WHERE name='water'), 2.0),
((SELECT id FROM pokemon_type WHERE name='grass'),
 (SELECT id FROM pokemon_type WHERE name='grass'), 1.0);

-- =========================================
-- Requirement 3: Pokemon Data
-- =========================================

-- Fire
INSERT INTO pokemon (name, type_id, image, power, life) VALUES
('Charmander', (SELECT id FROM pokemon_type WHERE name='fire'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/004.png', 52, 60),
('Charmeleon', (SELECT id FROM pokemon_type WHERE name='fire'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/005.png', 64, 65),
('Charizard',  (SELECT id FROM pokemon_type WHERE name='fire'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/006.png', 84, 78),
('Vulpix',     (SELECT id FROM pokemon_type WHERE name='fire'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/037.png', 41, 55),
('Growlithe',  (SELECT id FROM pokemon_type WHERE name='fire'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/058.png', 70, 65);

-- Water
INSERT INTO pokemon (name, type_id, image, power, life) VALUES
('Squirtle',   (SELECT id FROM pokemon_type WHERE name='water'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/007.png', 48, 60),
('Wartortle',  (SELECT id FROM pokemon_type WHERE name='water'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/008.png', 63, 65),
('Blastoise',  (SELECT id FROM pokemon_type WHERE name='water'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/009.png', 83, 79),
('Poliwag',    (SELECT id FROM pokemon_type WHERE name='water'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/060.png', 50, 55),
('Psyduck',    (SELECT id FROM pokemon_type WHERE name='water'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/054.png', 52, 60);

-- Grass
INSERT INTO pokemon (name, type_id, image, power, life) VALUES
('Bulbasaur',  (SELECT id FROM pokemon_type WHERE name='grass'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/001.png', 49, 55),
('Ivysaur',    (SELECT id FROM pokemon_type WHERE name='grass'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/002.png', 62, 65),
('Venusaur',   (SELECT id FROM pokemon_type WHERE name='grass'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/003.png', 82, 80),
('Oddish',     (SELECT id FROM pokemon_type WHERE name='grass'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/043.png', 50, 55),
('Bellsprout', (SELECT id FROM pokemon_type WHERE name='grass'), 'https://assets.pokemon.com/assets/cms2/img/pokedex/full/069.png', 75, 60);

-- =========================================
-- Requirement 5: Functions
-- =========================================

CREATE OR REPLACE FUNCTION create_team(
    p_team_name TEXT,
    p_pokemon_ids UUID[]
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
    v_team_id UUID;
BEGIN
    IF array_length(p_pokemon_ids, 1) <> 6 THEN
        RAISE EXCEPTION 'A team must contain exactly 6 pokemons';
    END IF;

    INSERT INTO team (name)
    VALUES (p_team_name)
    RETURNING id INTO v_team_id;

    INSERT INTO team_pokemon (team_id, pokemon_id, slot_index)
    SELECT
        v_team_id,
        p_pokemon_ids[i],
        i
    FROM generate_series(1, 6) AS s(i);

    RETURN v_team_id;
END;
$$;

CREATE OR REPLACE FUNCTION get_teams_ordered_by_power()
RETURNS TABLE (
    team_id UUID,
    team_name TEXT,
    total_power INT
)
LANGUAGE sql
AS $$
    SELECT
        t.id,
        t.name,
        SUM(p.power) AS total_power
    FROM team t
    JOIN team_pokemon tp ON tp.team_id = t.id
    JOIN pokemon p ON p.id = tp.pokemon_id
    GROUP BY t.id, t.name
    ORDER BY total_power DESC;
$$;
