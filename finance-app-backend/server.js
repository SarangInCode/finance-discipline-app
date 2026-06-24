const express = require("express");
const sqlite3 = require("sqlite3").verbose();
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

const db = new sqlite3.Database("finance.db");

db.run(`
CREATE TABLE IF NOT EXISTS transactions(
id INTEGER PRIMARY KEY AUTOINCREMENT,
merchant TEXT,
amount REAL,
category TEXT,
verdict TEXT
)
`);

app.get("/api/transactions", (req, res) => {
  db.all("SELECT * FROM transactions", [], (err, rows) => {
    res.json(rows);
  });
});

app.post("/api/transactions", (req, res) => {
  const { merchant, amount, category } = req.body;

  db.run(
    "INSERT INTO transactions (merchant, amount, category, verdict) VALUES (?, ?, ?, ?)",
    [merchant, amount, category, "pending"],
    function(err) {
      if (err) {
        return res.status(500).json({ error: err.message });
      }

      res.json({
        success: true,
        id: this.lastID
      });
    }
  );
});

app.listen(3000, () => {
  console.log("Backend running on 3000");
});