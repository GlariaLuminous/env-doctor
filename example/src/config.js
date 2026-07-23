const express = require("express");

const app = express();
const PORT = process.env.PORT || 3000;
const DB_URL = process.env.DATABASE_URL;
const API_KEY = process.env.API_KEY;

const stripe = require("stripe")("sk_live_XXXXXXXXXXXXXX");

app.get("/", (req, res) => {
  res.send(`Server running on port ${PORT}`);
});

if (process.env.NODE_ENV === "development") {
  app.use(require("morgan")("dev"));
}

app.listen(PORT, () => {
  console.log(`Listening on port ${PORT}`);
});
