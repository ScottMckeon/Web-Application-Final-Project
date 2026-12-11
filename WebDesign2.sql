ALTER TABLE developers DROP CONSTRAINT IF EXISTS developers_founded_year_check;
ALTER TABLE developers ADD CONSTRAINT developers_founded_year_check
CHECK (founded_year BETWEEN 1800 AND 2100);  -- allows any comapnys founded year from 1800 - 2100 just in case


TRUNCATE developers, platforms, genres, games, game_platforms, game_genres, reviews
  RESTART IDENTITY CASCADE;

INSERT INTO developers (name, country, founded_year) VALUES  -- the table for developers
  ('Nintendo', 'Japan', 1889),
  ('FromSoftware', 'Japan', 1986),
  ('Supergiant Games', 'USA', 2009),
  ('CD Projekt Red', 'Poland', 2002),
  ('Rockstar Games', 'USA', 1998);

INSERT INTO platforms (name, manufacturer, release_year) VALUES -- table for platforms
  ('PC', NULL, NULL),
  ('PlayStation 5', 'Sony', 2020),
  ('Xbox Series X', 'Microsoft', 2020),
  ('Nintendo Switch 2', 'Nintendo', 2025);

INSERT INTO genres (name) VALUES   -- genres 
  ('Action'), ('RPG'), ('Roguelike'), ('Adventure'), ('Racing');

INSERT INTO games (title, release_date, price, age_rating, developer_id)   --games
SELECT v.title, v.release_date::date, v.price, v.age_rating, d.developer_id
FROM (VALUES
  ('Elden Ring', '2022-02-25', 59.99, 'M', 'FromSoftware'),
  ('Hades', '2020-09-17', 24.99, 'T', 'Supergiant Games'),
  ('The Witcher 3','2015-05-19', 29.99, 'M', 'CD Projekt Red'),
  ('Red Dead Redemption 2', '2019-11-19', 59.99, 'M', 'Rockstar Games'),
  ('Grand Theft Auto V', '2013-09-17', 29.99, 'M',    'Rockstar Games'),
  ('Grand Theft Auto VI', '2026-11-19', 79.99, 'M',    'Rockstar Games'),
  ('Mario Kart World', '2025-06-05', 79.99, 'E', 'Nintendo'),
  ('The Legend of Zelda: Breath of the Wild', '2017-03-03', 59.99, 'E+', 'Nintendo')
  
) AS v(title, release_date, price, age_rating, developer)
JOIN developers d ON d.name = v.developer;

INSERT INTO game_platforms (game_id, platform_id)    -- what games are on what platforms
SELECT g.game_id, p.platform_id
FROM (VALUES
  ('Elden Ring', 'PC'), ('Elden Ring', 'PlayStation 5'), ('Elden Ring', 'Xbox Series X'),
  ('Hades', 'PC'), ('Hades', 'PlayStation 5'),
  ('The Witcher 3', 'PC'), ('The Witcher 3', 'PlayStation 5'), ('The Witcher 3', 'Xbox Series X'),
  ('Red Dead Redemption 2', 'PC'), ('Red Dead Redemption 2', 'PlayStation 5'), ('Red Dead Redemption 2', 'Xbox Series X'),
  ('Grand Theft Auto V', 'PC'), ('Grand Theft Auto V', 'PlayStation 5'), ('Grand Theft Auto V', 'Xbox Series X'),
  ('Grand Theft Auto VI', 'PlayStation 5'), ('Grand Theft Auto VI', 'Xbox Series X'),
  ('Mario Kart World', 'Nintendo Switch 2'),
  ('The Legend of Zelda: Breath of the Wild', 'Nintendo Switch 2')
) AS v(title, platform)
JOIN games g     ON g.title = v.title
JOIN platforms p ON p.name = v.platform;

INSERT INTO game_genres (game_id, genre_id)  -- what games are what genres
SELECT g.game_id, ge.genre_id
FROM (VALUES
  ('Elden Ring', 'Action'), ('Elden Ring', 'RPG'),
  ('Hades', 'Action'), ('Hades', 'Roguelike'),
  ('The Witcher 3', 'RPG'),
  ('Red Dead Redemption 2', 'Action'), ('Red Dead Redemption 2', 'Adventure'),
  ('Grand Theft Auto V', 'Action'),
  ('Grand Theft Auto VI', 'Action'),
  ('Mario Kart World', 'Racing'),
  ('The Legend of Zelda: Breath of the Wild', 'Action'),  ('The Legend of Zelda: Breath of the Wild', 'Adventure')
) AS v(title, genre)
JOIN games g   ON g.title = v.title
JOIN genres ge ON ge.name = v.genre;

INSERT INTO reviews (game_id, reviewer, rating, comment)   -- reviews
SELECT g.game_id, v.reviewer, v.rating, v.comment
FROM (VALUES
  ('Elden Ring', 'Roman', 4,  'huuuuge map and some hard bosses'),
  ('Elden Ring', 'Scott',  5,  'Brilliant but punishing'),
  ('Hades', 'Shane',      5, 'Fantastic indie game'),
  ('The Witcher 3', 'Egor', 4, 'Great story and so many side quests'),
  ('Red Dead Redemption 2', 'Sammy', 5, 'One of the best games ever'),
  ('Mario Kart World', 'Johnathan', 3, 'Love playing this with my family'),
  ('The Legend of Zelda: Breath of the Wild', 'Ciara', 5, 'i cant put this game down!!'),
  ('Grand Theft Auto V', 'Nicole', 2, 'not my cup of tea'),
  ('Grand Theft Auto VI', 'Chris', 5, 'game of the year 2026 for sure')
) AS v(title, reviewer, rating, comment)
JOIN games g ON g.title = v.title;

SELECT g.title, d.name AS developer, ROUND(AVG(r.rating), 1) AS avg_rating 
FROM games g
JOIN developers d ON d.developer_id = g.developer_id        -- this is for testing the results
LEFT JOIN reviews r ON r.game_id = g.game_id
GROUP BY g.title, d.name;
