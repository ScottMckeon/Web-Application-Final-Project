// load express (the server) and our database connection from db.js
const express = require("express");
const pool = require("./db");

// makes server
const app = express();
// lets the server read json sent from forms (needed for the post route)
app.use(express.json());
// serves the website files from the public folder
app.use(express.static("public"));

// all games, with optional search like /api/games?search=elden
app.get("/api/games", (request, response) => {
  // grabs the search word from the url, if there isn't one it uses empty text
  const search = request.query.search || "";
  // asks the database for games that has whatever the user inputted 
  // ilike ignores caps, % means "anything before/after", $1 is where the search goes in safely
  pool.query("SELECT * FROM games WHERE title ILIKE $1 ORDER BY title", ["%" + search + "%"])
    // runs when the query works: sends the games back as json
    .then((result) => response.json(result.rows))
    // catches error if the games fail to load, sends 500 (server error)
    .catch((error) => response.status(500).json({ error: error.message }));
});

// top 5 rated games
app.get("/api/games/top", (request, response) => {
  // join links games to their reviews
  // group by makes one row per game and average gets the average rating for each of the games
  // order by puts the best first, limit 5 keeps only the top 5
  const sql = `
    SELECT g.game_id, g.title, ROUND(AVG(r.rating), 1) AS avg_rating
    FROM games g
    JOIN reviews r ON r.game_id = g.game_id
    GROUP BY g.game_id, g.title  
    ORDER BY avg_rating DESC
    LIMIT 5`;
  pool.query(sql)
    // sends the top games back as json
    .then((result) => response.json(result.rows))
    // catches error if the top games fail to load
    .catch((error) => response.status(500).json({ error: error.message }));
});

// one game with its reviews
app.get("/api/games/:id", (request, response) => {
  // grabs the id from the url (the 1 in /api/games/1)
  const id = request.params.id;
  // this query finds the game with that id
  pool.query("SELECT * FROM games WHERE game_id = $1", [id])
    .then((gameResult) => {
      // if no rows came back the game doesn't exist, so it sends the 404 error message
      if (gameResult.rows.length === 0) {
        response.status(404).json({ error: "Game not found" });
        return;
      }
      // this finds all the reviews for a game
      return pool.query("SELECT * FROM reviews WHERE game_id = $1", [id])
        .then((reviewResult) => {
          // takes the game (first row) and sticks the reviews onto it
          const game = gameResult.rows[0];
          game.reviews = reviewResult.rows;
          // sends the game and its reviews back as one json object
          response.json(game);
        });
    })
    // catches error if anything fails here
    .catch((error) => response.status(500).json({ error: error.message }));
});

// average rating per genre
app.get("/api/stats/genres", (request, response) => {
  // genres -> game_genres -> reviews, joined through the link table
  const sql = `
    SELECT ge.name, ROUND(AVG(r.rating), 1) AS avg_rating
    FROM genres ge
    JOIN game_genres gg ON gg.genre_id = ge.genre_id
    JOIN reviews r ON r.game_id = gg.game_id
    GROUP BY ge.name
    ORDER BY avg_rating DESC`;
  pool.query(sql)
    // sends the genre averages back as json
    .then((result) => response.json(result.rows))
    // catches error
    .catch((error) => response.status(500).json({ error: error.message }));
});

// number of games per platform
app.get("/api/stats/platforms", (request, response) => {
  // joins platforms to game_platforms, count adds up how many games each platform has
  const sql = `
    SELECT p.name, COUNT(*) AS game_count
    FROM platforms p
    JOIN game_platforms gp ON gp.platform_id = p.platform_id
    GROUP BY p.name
    ORDER BY game_count DESC`;
  pool.query(sql)
    // sends the platform counts back as json
    .then((result) => response.json(result.rows))
    // catches error
    .catch((error) => response.status(500).json({ error: error.message }));
});

// add a new review (post means we're sending data in, not just reading)
app.post("/api/reviews", (request, response) => {
  // pulls each piece of data out of what the form sent
  const gameId = request.body.game_id;
  const reviewer = request.body.reviewer;
  const rating = request.body.rating;
  const comment = request.body.comment;

  // if game id, name or rating is missing it gives an error
  if (!gameId || !reviewer || !rating) {
    response.status(400).json({ error: "game_id, reviewer and rating are required" });
    return;
  }
  // this checks to make sure the rating is between 1 and 10 otherwise error
  if (rating < 1 || rating > 10) {
    response.status(400).json({ error: "Rating must be between 1 and 10" });
    return;
  }

  // saves the review, returning * gives back the row that was just saved
  const sql = "INSERT INTO reviews (game_id, reviewer, rating, comment) VALUES ($1, $2, $3, $4) RETURNING *";
  pool.query(sql, [gameId, reviewer, rating, comment])
    // 201 means created, sends the new review back
    .then((result) => response.status(201).json(result.rows[0]))
    // catches error if the review fails to save
    .catch((error) => response.status(500).json({ error: error.message }));
});

// games released per year
app.get("/api/stats/years", (request, response) => {
  const sql = `
    SELECT EXTRACT(YEAR FROM release_date) AS year, COUNT(*) AS game_count
    FROM games
    GROUP BY year
    ORDER BY year`;
  pool.query(sql)
    .then((result) => response.json(result.rows))
});

// starts the server on port 3000
app.listen(3000, () => {
  console.log("Server running on http://localhost:3000");
});