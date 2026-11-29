import express from "express";
import cors from "cors";
import jwt from "jsonwebtoken";
import bcrypt from "bcryptjs";
import multer from "multer";
import ExcelJS from "exceljs";
import fs from "fs";
import db from "./db.js";

const SECRET = process.env.JWT_SECRET || "ganti-rahasia-ini";
fs.mkdirSync("uploads", { recursive: true });
const upload = multer({ dest: "uploads/" });

const app = express();
app.use(cors());
app.use(express.json());
app.use("/uploads", express.static("uploads"));

// ---------- Auth ----------
app.post("/api/login", (req, res) => {
  const { username, password } = req.body;
  const u = db.prepare("SELECT * FROM users WHERE username=?").get(username);
  if (!u || !bcrypt.compareSync(password, u.password))
    return res.status(401).json({ message: "Username atau password salah" });
  const token = jwt.sign({ id: u.id }, SECRET, { expiresIn: "7d" });
  res.json({ token, nama: u.nama });
});

const auth = (req, res, next) => {
  try {
    jwt.verify((req.headers.authorization || "").replace("Bearer ", ""), SECRET);
    next();
  } catch {
    res.status(401).json({ message: "Belum login" });
  }
};
app.use("/api", (req, res, next) =>
  req.path === "/login" ? next() : auth(req, res, next)
);

const sum = (sql, ...p) => db.prepare(sql).get(...p).t || 0;

// ---------- Dashboard ----------
app.get("/api/dashboard", (req, res) => {
  const omzet = sum("SELECT SUM(jumlah) t FROM pemasukan WHERE tanggal=date('now','localtime')");
  const keluar = sum("SELECT SUM(jumlah) t FROM pengeluaran WHERE tanggal=date('now','localtime')");
  const kasbon = db.prepare("SELECT COUNT(*) n, SUM(jumlah) t FROM kasbon WHERE lunas=0").get();
  res.json({
    omzet,
    pengeluaran: keluar,
    untung: omzet - keluar,
    kasbonOrang: kasbon.n,
    kasbonTotal: kasbon.t || 0,
  });
});

// ---------- Pemasukan ----------
app.post("/api/pemasukan", upload.single("foto"), (req, res) => {
  const { jenis, jumlah } = req.body;
  if (!jenis || !(+jumlah > 0))
    return res.status(400).json({ message: "Data tidak valid" });
  db.prepare("INSERT INTO pemasukan(jenis,jumlah,foto) VALUES(?,?,?)")
    .run(jenis, +jumlah, req.file?.filename || null);
  res.json({ ok: true });
});

// ---------- Pengeluaran ----------
app.post("/api/pengeluaran/klasifikasi", async (req, res) => {
  const { keterangan } = req.body;
  if (!keterangan || !keterangan.trim()) {
    return res.status(400).json({ message: "Keterangan tidak boleh kosong" });
  }

  try {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 15000); // 15 detik untuk cold-start cloud
    const aiBaseUrl = (process.env.AI_SERVICE_URL || "http://127.0.0.1:8000").replace(/\/$/, "");
    const aiRes = await fetch(`${aiBaseUrl}/predict`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ keterangan: keterangan.trim() }),
      signal: controller.signal,
    });
    clearTimeout(timeout);

    if (!aiRes.ok) {
      const err = await aiRes.json().catch(() => ({}));
      return res.status(aiRes.status).json({ message: err.detail || "Gagal memproses klasifikasi AI" });
    }

    const data = await aiRes.json();
    res.json({
      kategori: data.kategori,
      confidence: data.confidence,
    });
  } catch (err) {
    // Graceful error: jika AI service offline / timeout
    if (err.cause?.code === "ECONNREFUSED" || err.message?.includes("fetch failed")) {
      console.warn("[AI Service Offline] Port 8000 belum aktif. Pastikan uvicorn di folder ai_service sudah dijalankan.");
    } else {
      console.error("[AI Service Error]:", err.message);
    }
    res.status(503).json({
      message: "Layanan klasifikasi AI belum aktif di port 8000",
      offline: true,
    });
  }
});

app.post("/api/pengeluaran", (req, res) => {
  const { kategori, jumlah, keterangan } = req.body;
  if (!kategori || !(+jumlah > 0))
    return res.status(400).json({ message: "Data tidak valid" });
  db.prepare("INSERT INTO pengeluaran(kategori,jumlah,keterangan) VALUES(?,?,?)")
    .run(kategori, +jumlah, (keterangan || "").trim());
  res.json({ ok: true });
});

// ---------- Laporan ----------
app.get("/api/laporan", (req, res) => {
  const harian = db.prepare(`
    WITH RECURSIVE hari(tanggal, n) AS (
      SELECT date('now', 'localtime', '-6 days'), 0
      UNION ALL
      SELECT date(tanggal, '+1 day'), n + 1 FROM hari WHERE n < 6
    )
    SELECT hari.tanggal, COALESCE(SUM(pemasukan.jumlah), 0) AS total
    FROM hari
    LEFT JOIN pemasukan ON pemasukan.tanggal = hari.tanggal
    GROUP BY hari.tanggal
    ORDER BY hari.tanggal
  `).all();
  const total7Hari = harian.reduce((total, hari) => total + hari.total, 0);
  const pemasukan90Hari = sum(
    "SELECT SUM(jumlah) t FROM pemasukan WHERE tanggal >= date('now','localtime','-89 days')"
  );

  res.json({
    harian,
    total7Hari,
    prediksiMingguDepan: Math.round((pemasukan90Hari * 7) / 90),
  });
});

// ---------- Kasbon ----------
app.get("/api/kasbon", (req, res) => {
  const list = db.prepare(
    "SELECT id, nama, jumlah, tanggal, catatan FROM kasbon WHERE lunas=0 ORDER BY tanggal DESC, id DESC"
  ).all();
  const total = list.reduce((jumlah, kasbon) => jumlah + kasbon.jumlah, 0);
  res.json({ list, total });
});

app.post("/api/kasbon", (req, res) => {
  const { nama, jumlah, tanggal, catatan } = req.body;
  if (!nama?.trim() || !(Number(jumlah) > 0) || !tanggal)
    return res.status(400).json({ message: "Data tidak valid" });

  db.prepare("INSERT INTO kasbon(nama,jumlah,tanggal,catatan) VALUES(?,?,?,?)")
    .run(nama.trim(), Number(jumlah), tanggal, catatan || "");
  res.json({ ok: true });
});

app.patch("/api/kasbon/:id/lunas", (req, res) => {
  const result = db.prepare("UPDATE kasbon SET lunas=1 WHERE id=? AND lunas=0")
    .run(req.params.id);
  if (result.changes === 0)
    return res.status(404).json({ message: "Kasbon tidak ditemukan atau sudah lunas" });
  res.json({ ok: true });
});

const port = process.env.PORT || 4000;
app.listen(port, () => {
  console.log(`Server berjalan di port ${port}`);
});