const fs = require("fs");
const path = require("path");

const DATA_DIR = path.join(__dirname, "../data");

/**
 * Read a JSON file and return its parsed content.
 * @param {string} filename - e.g. "users"
 */
function readDB(filename) {
  const filePath = path.join(DATA_DIR, `${filename}.json`);
  try {
    const raw = fs.readFileSync(filePath, "utf-8");
    return JSON.parse(raw);
  } catch (err) {
    console.error(`[DB] Error reading ${filename}.json:`, err.message);
    return [];
  }
}

/**
 * Write data array to a JSON file (pretty-printed).
 * @param {string} filename - e.g. "users"
 * @param {Array} data
 */
function writeDB(filename, data) {
  const filePath = path.join(DATA_DIR, `${filename}.json`);
  try {
    fs.writeFileSync(filePath, JSON.stringify(data, null, 2), "utf-8");
    return true;
  } catch (err) {
    console.error(`[DB] Error writing ${filename}.json:`, err.message);
    return false;
  }
}

module.exports = { readDB, writeDB };
