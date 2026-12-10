//loads the values from .env
require('dotenv').config();

// bring in the pool class from the pg package
const { Pool } = require('pg');

// pool manages connections to the database for us
const pool = new Pool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME
});

// Share the pool so other files can use it
module.exports = pool;