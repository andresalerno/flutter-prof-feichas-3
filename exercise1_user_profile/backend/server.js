const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = 3001;
const DATA_FILE = path.join(__dirname, 'data', 'profile.json');

app.use(cors());
app.use(express.json());

// Ensure data directory and file exist
if (!fs.existsSync(path.join(__dirname, 'data'))) {
  fs.mkdirSync(path.join(__dirname, 'data'));
}
if (!fs.existsSync(DATA_FILE)) {
  fs.writeFileSync(DATA_FILE, JSON.stringify({ name: 'Andre Salerno', email: 'salerno@email.com' }, null, 2));
}

// GET /profile - returns saved profile
app.get('/profile', (req, res) => {
  try {
    const data = fs.readFileSync(DATA_FILE, 'utf8');
    res.json(JSON.parse(data));
  } catch (err) {
    res.status(500).json({ error: 'Failed to read profile' });
  }
});

// POST /profile - saves profile
app.post('/profile', (req, res) => {
  const { name, email } = req.body;

  if (typeof name !== 'string' || typeof email !== 'string') {
    return res.status(400).json({ error: 'name and email must be strings' });
  }

  const profile = { name: name.trim(), email: email.trim() };

  try {
    fs.writeFileSync(DATA_FILE, JSON.stringify(profile, null, 2));
    res.json({ success: true, profile });
  } catch (err) {
    res.status(500).json({ error: 'Failed to save profile' });
  }
});

app.listen(PORT, () => {
  console.log(`User Profile backend running at http://localhost:${PORT}`);
});
