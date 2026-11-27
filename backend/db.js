import Database from "better-sqlite3";
import bcrypt from "bcryptjs";

const db = new Database("lapau.db");

db.exec(`
CREATE TABLE IF NOT EXISTS users(
  id INTEGER PRIMARY KEY,
  username TEXT UNIQUE,
  password TEXT,
  nama TEXT
);
CREATE TABLE IF NOT EXISTS pemasukan(
  id INTEGER PRIMARY KEY,
  jenis TEXT,
  jumlah INTEGER,
  foto TEXT,
  tanggal TEXT DEFAULT (date('now','localtime'))
);
CREATE TABLE IF NOT EXISTS pengeluaran(
  id INTEGER PRIMARY KEY,
  kategori TEXT,
  jumlah INTEGER,
  keterangan TEXT,
  tanggal TEXT DEFAULT (date('now','localtime'))
);
CREATE TABLE IF NOT EXISTS kasbon(
  id INTEGER PRIMARY KEY,
  nama TEXT,
  jumlah INTEGER,
  tanggal TEXT,
  catatan TEXT,
  lunas INTEGER DEFAULT 0
);
`);

// Migrasi aman untuk database yang sudah ada: tambahkan kolom keterangan jika belum ada
try {
  db.exec("ALTER TABLE pengeluaran ADD COLUMN keterangan TEXT DEFAULT ''");
} catch (_) {
  // Kolom sudah ada, abaikan
}

// User awal: username "mita", password "rahasia123"
if (!db.prepare("SELECT 1 FROM users WHERE username='mita'").get()) {
  db.prepare("INSERT INTO users(username,password,nama) VALUES(?,?,?)")
    .run("mita", bcrypt.hashSync("rahasia123", 10), "Mita");
}

export default db;