const express = require("express");
const sqlite3 = require("sqlite3").verbose();
const cors = require("cors");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
require("dotenv").config();
const multer = require("multer");
const { v4: uuidv4 } = require("uuid");
const path = require("path");
const fs = require("fs");

// Firebase Admin (for verifying Firebase Auth ID tokens)
const admin = require("firebase-admin");

// Init Firebase Admin SDK
// Set GOOGLE_APPLICATION_CREDENTIALS env to point to your service account json.
// Example: set GOOGLE_APPLICATION_CREDENTIALS=./service-account.json
if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.applicationDefault(),
  });
}

const app = express();
const PORT = process.env.PORT || 3001;
const JWT_SECRET = process.env.JWT_SECRET || "desa_wisata_secret_key_2024";
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "7d";
const ADMIN_SECRET = process.env.ADMIN_SECRET || "admin_secret_demo_2026";
const ADMIN_EMAIL = process.env.ADMIN_EMAIL || "admin@desago.com";
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || "Admin123456";

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/uploads", express.static("uploads"));

// Create uploads folder if not exists
if (!fs.existsSync("uploads")) {
  fs.mkdirSync("uploads");
}

// Database Connection
const db = new sqlite3.Database("./desa_wisata.db", (err) => {
  if (err) {
    console.error("Error opening database:", err.message);
  } else {
    console.log("Connected to SQLite database");
  }
});

// Promisify database operations
const dbRun = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    db.run(sql, params, function (err) {
      if (err) reject(err);
      else resolve({ id: this.lastID, changes: this.changes });
    });
  });
};

const dbGet = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    db.get(sql, params, (err, row) => {
      if (err) reject(err);
      else resolve(row);
    });
  });
};

const dbAll = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    db.all(sql, params, (err, rows) => {
      if (err) reject(err);
      else resolve(rows);
    });
  });
};

// Multer Configuration for File Upload
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, "uploads/");
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, Date.now() + "-" + uuidv4() + ext);
  },
});

const upload = multer({
  storage: storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5MB
  fileFilter: (req, file, cb) => {
    const allowedTypes = ["image/jpeg", "image/png", "image/jpg", "image/webp"];
    if (allowedTypes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error("Invalid file type. Only JPEG, PNG, JPG, WEBP are allowed."));
    }
  },
});

// ==================== MIDDLEWARE ====================

// Authentication Middleware
const authenticateToken = async (req, res, next) => {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1];

  if (!token) {
    return res.status(401).json({ success: false, message: "Access token required" });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;

    // Get user data from database
    const userData = await dbGet("SELECT id, name, email, phone, role, photo_url FROM users WHERE id = ?", [decoded.id]);

    if (!userData) {
      return res.status(401).json({ success: false, message: "User not found" });
    }

    req.userData = userData;
    next();
  } catch (error) {
    return res.status(403).json({ success: false, message: "Invalid or expired token" });
  }
};

// Admin Middleware
const isAdmin = async (req, res, next) => {
  if (req.userData.role !== "admin") {
    return res.status(403).json({ success: false, message: "Admin access required" });
  }
  next();
};

// ==================== AUTHENTICATION APIs ====================

// Helper: get id token and verify with Firebase
const verifyFirebaseIdToken = async (idToken) => {
  const decoded = await admin.auth().verifyIdToken(idToken);

  return {
    uid: decoded.uid,
    email: decoded.email ?? null,
    name: decoded.name ?? null,
    photoUrl: decoded.picture ?? null,
  };
};

const normalizeEmail = (email) => (email ?? "").trim().toLowerCase();

const upsertSocialUser = async ({ provider, uid, email, name, photoUrl }) => {
  const safeEmail = normalizeEmail(email);
  if (!safeEmail) {
    throw new Error("Email is required for social login");
  }

  const providerColumn = provider === "google" ? "google_uid" : "facebook_uid";

  // Try find by provider uid first
  const existingByProvider = await dbGet(`SELECT id, name, email, phone, role, photo_url FROM users WHERE ${providerColumn} = ?`, [uid]);

  if (existingByProvider) {
    // Update basic profile fields
    await dbRun(`UPDATE users SET name = COALESCE(?, name), photo_url = COALESCE(?, photo_url), email = ? WHERE id = ?`, [name, photoUrl, safeEmail, existingByProvider.id]);

    return existingByProvider;
  }

  // Otherwise find by email
  const existingByEmail = await dbGet(`SELECT id, name, email, phone, role, photo_url FROM users WHERE email = ?`, [safeEmail]);

  if (existingByEmail) {
    await dbRun(`UPDATE users SET ${providerColumn} = ?, name = COALESCE(?, name), photo_url = COALESCE(?, photo_url) WHERE id = ?`, [uid, name, photoUrl, existingByEmail.id]);

    return existingByEmail;
  }

  // Create new user
  const userId = uuidv4();
  const randomPasswordHash = await bcrypt.hash(uuidv4(), 10);

  await dbRun(
    `INSERT INTO users (id, name, email, phone, password, role, photo_url, ${providerColumn})
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    [userId, name ?? "Social User", safeEmail, "", randomPasswordHash, "user", photoUrl, uid],
  );

  // Fetch inserted user data
  const created = await dbGet(`SELECT id, name, email, phone, role, photo_url FROM users WHERE id = ?`, [userId]);

  return created;
};

app.post("/api/auth/social/google", async (req, res) => {
  try {
    const { idToken } = req.body;
    if (!idToken) {
      return res.status(400).json({ success: false, message: "idToken is required" });
    }

    const decoded = await verifyFirebaseIdToken(idToken);
    const { uid, email, name, photoUrl } = decoded;

    const user = await upsertSocialUser({
      provider: "google",
      uid,
      email,
      name,
      photoUrl,
    });

    const token = jwt.sign({ id: user.id, email: user.email, role: user.role }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.json({
      success: true,
      message: "Login successful",
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        photo_url: user.photo_url,
        token,
      },
    });
  } catch (e) {
    console.error("Social google login error:", e);
    res.status(401).json({ success: false, message: e.message ?? "Social login failed" });
  }
});

app.post("/api/auth/social/facebook", async (req, res) => {
  try {
    const { idToken } = req.body;
    if (!idToken) {
      return res.status(400).json({ success: false, message: "idToken is required" });
    }

    const decoded = await verifyFirebaseIdToken(idToken);
    const { uid, email, name, photoUrl } = decoded;

    const user = await upsertSocialUser({
      provider: "facebook",
      uid,
      email,
      name,
      photoUrl,
    });

    const token = jwt.sign({ id: user.id, email: user.email, role: user.role }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.json({
      success: true,
      message: "Login successful",
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        photo_url: user.photo_url,
        token,
      },
    });
  } catch (e) {
    console.error("Social facebook login error:", e);
    res.status(401).json({ success: false, message: e.message ?? "Social login failed" });
  }
});

// Register
app.post("/api/auth/register", async (req, res) => {
  try {
    const { name, email, phone = "", password } = req.body;

    // Validation
    if (!name || !email || !password) {
      return res.status(400).json({ success: false, message: "All fields are required" });
    }

    if (password.length < 6) {
      return res.status(400).json({ success: false, message: "Password must be at least 6 characters" });
    }

    // Check if user exists
    const existingUser = await dbGet("SELECT id FROM users WHERE email = ?", [email]);

    if (existingUser) {
      return res.status(400).json({ success: false, message: "Email already registered" });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert user
    const userId = uuidv4();
    await dbRun("INSERT INTO users (id, name, email, phone, password, role) VALUES (?, ?, ?, ?, ?, ?)", [userId, name, email, phone, hashedPassword, "user"]);

    // Generate token
    const token = jwt.sign({ id: userId, email, role: "user" }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.status(201).json({
      success: true,
      message: "Registration successful",
      data: {
        id: userId,
        name,
        email,
        phone,
        role: "user",
        token,
      },
    });
  } catch (error) {
    console.error("Register error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Admin Register (hidden flow, requires ADMIN_SECRET)
app.post("/api/auth/admin/register", async (req, res) => {
  try {
    const { name, email, phone = "", password, secret } = req.body;

    if (secret !== ADMIN_SECRET) {
      return res.status(403).json({ success: false, message: "Admin registration is not allowed" });
    }

    if (!name || !email || !password) {
      return res.status(400).json({ success: false, message: "All fields are required" });
    }

    if (password.length < 6) {
      return res.status(400).json({ success: false, message: "Password must be at least 6 characters" });
    }

    const existingUser = await dbGet("SELECT id FROM users WHERE email = ?", [email]);
    if (existingUser) {
      return res.status(400).json({ success: false, message: "Email already registered" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const userId = uuidv4();
    await dbRun("INSERT INTO users (id, name, email, phone, password, role) VALUES (?, ?, ?, ?, ?, ?)", [userId, name, email, phone, hashedPassword, "admin"]);

    const token = jwt.sign({ id: userId, email, role: "admin" }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.status(201).json({
      success: true,
      message: "Admin account created successfully",
      data: {
        id: userId,
        name,
        email,
        phone,
        role: "admin",
        token,
      },
    });
  } catch (error) {
    console.error("Admin register error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Login
app.post("/api/auth/login", async (req, res) => {
  try {
    const { email, password } = req.body;
    const loginIdentifier = (email ?? "").trim();

    if (!loginIdentifier || !password) {
      return res.status(400).json({ success: false, message: "Email/Nama pengguna dan password diperlukan" });
    }

    // Get user by email or username
    const user = await dbGet("SELECT id, name, email, phone, password, role, photo_url FROM users WHERE email = ? OR name = ?", [loginIdentifier, loginIdentifier]);

    if (!user) {
      return res.status(401).json({ success: false, message: "Email/Nama pengguna atau password salah" });
    }

    // Verify password
    const isValidPassword = await bcrypt.compare(password, user.password);
    if (!isValidPassword) {
      return res.status(401).json({ success: false, message: "Invalid email or password" });
    }

    // Generate token
    const token = jwt.sign({ id: user.id, email: user.email, role: user.role }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

    res.json({
      success: true,
      message: "Login successful",
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        photo_url: user.photo_url,
        token,
      },
    });
  } catch (error) {
    console.error("Login error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get Current User
app.get("/api/auth/me", authenticateToken, async (req, res) => {
  try {
    res.json({
      success: true,
      data: req.userData,
    });
  } catch (error) {
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Update Profile
app.put("/api/auth/profile", authenticateToken, upload.single("photo"), async (req, res) => {
  try {
    const { name, phone } = req.body;
    const userId = req.user.id;

    let updateQuery = "UPDATE users SET name = ?, phone = ?";
    const updateValues = [name, phone];

    if (req.file) {
      updateQuery += ", photo_url = ?";
      updateValues.push("/uploads/" + req.file.filename);
    }

    updateQuery += " WHERE id = ?";
    updateValues.push(userId);

    await dbRun(updateQuery, updateValues);

    res.json({
      success: true,
      message: "Profile updated successfully",
    });
  } catch (error) {
    console.error("Update profile error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Change Password
app.put("/api/auth/change-password", authenticateToken, async (req, res) => {
  try {
    const { old_password, new_password } = req.body;
    const userId = req.user.id;

    // Get current password
    const userRow = await dbGet("SELECT password FROM users WHERE id = ?", [userId]);

    if (!userRow) {
      return res.status(404).json({ success: false, message: "User not found" });
    }

    const isValid = await bcrypt.compare(old_password, userRow.password);
    if (!isValid) {
      return res.status(400).json({ success: false, message: "Current password is incorrect" });
    }

    if (new_password.length < 6) {
      return res.status(400).json({ success: false, message: "New password must be at least 6 characters" });
    }

    const hashedPassword = await bcrypt.hash(new_password, 10);
    await dbRun("UPDATE users SET password = ? WHERE id = ?", [hashedPassword, userId]);

    res.json({ success: true, message: "Password changed successfully" });
  } catch (error) {
    console.error("Change password error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// ==================== DESA WISATA APIs ====================

// Get all desa wisata
app.get("/api/desa", async (req, res) => {
  try {
    const desaList = await dbAll("SELECT * FROM desa_wisata ORDER BY created_at DESC");

    res.json({ success: true, data: desaList });
  } catch (error) {
    console.error("Get desa error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get desa wisata by ID
app.get("/api/desa/:id", async (req, res) => {
  try {
    const { id } = req.params;

    const desa = await dbGet("SELECT * FROM desa_wisata WHERE id = ?", [id]);

    if (!desa) {
      return res.status(404).json({ success: false, message: "Desa wisata not found" });
    }

    // Increment view count
    await dbRun("UPDATE desa_wisata SET view_count = view_count + 1 WHERE id = ?", [id]);

    res.json({ success: true, data: desa });
  } catch (error) {
    console.error("Get desa by id error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Search desa wisata
app.get("/api/desa/search/:keyword", async (req, res) => {
  try {
    const { keyword } = req.params;

    const desaList = await dbAll("SELECT * FROM desa_wisata WHERE nama LIKE ? OR lokasi LIKE ? ORDER BY created_at DESC", [`%${keyword}%`, `%${keyword}%`]);

    res.json({ success: true, data: desaList });
  } catch (error) {
    console.error("Search desa error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Create desa wisata (Admin only)
app.post("/api/desa", authenticateToken, isAdmin, upload.single("image"), async (req, res) => {
  try {
    const { nama, lokasi, harga_tiket, deskripsi, jam_buka, fasilitas } = req.body;

    const id = uuidv4();
    const imageUrl = req.file ? "/uploads/" + req.file.filename : null;

    await dbRun("INSERT INTO desa_wisata (id, nama, lokasi, harga_tiket, deskripsi, jam_buka, fasilitas, image_url, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, DATETIME('now'))", [
      id,
      nama,
      lokasi,
      harga_tiket,
      deskripsi,
      jam_buka,
      JSON.stringify(fasilitas.split(",")),
      imageUrl,
    ]);

    res.status(201).json({ success: true, message: "Desa wisata created successfully", data: { id } });
  } catch (error) {
    console.error("Create desa error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Update desa wisata (Admin only)
app.put("/api/desa/:id", authenticateToken, isAdmin, upload.single("image"), async (req, res) => {
  try {
    const { id } = req.params;
    const { nama, lokasi, harga_tiket, deskripsi, jam_buka, fasilitas } = req.body;

    let updateQuery = "UPDATE desa_wisata SET nama = ?, lokasi = ?, harga_tiket = ?, deskripsi = ?, jam_buka = ?, fasilitas = ?";
    const updateValues = [nama, lokasi, harga_tiket, deskripsi, jam_buka, JSON.stringify(fasilitas.split(","))];

    if (req.file) {
      updateQuery += ", image_url = ?";
      updateValues.push("/uploads/" + req.file.filename);
    }

    updateQuery += " WHERE id = ?";
    updateValues.push(id);

    await dbRun(updateQuery, updateValues);

    res.json({ success: true, message: "Desa wisata updated successfully" });
  } catch (error) {
    console.error("Update desa error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Delete desa wisata (Admin only)
app.delete("/api/desa/:id", authenticateToken, isAdmin, async (req, res) => {
  try {
    const { id } = req.params;

    await dbRun("DELETE FROM desa_wisata WHERE id = ?", [id]);

    res.json({ success: true, message: "Desa wisata deleted successfully" });
  } catch (error) {
    console.error("Delete desa error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get popular desa wisata
app.get("/api/desa/popular/limit/:limit", async (req, res) => {
  try {
    const { limit } = req.params;

    const desaList = await dbAll("SELECT * FROM desa_wisata ORDER BY booking_count DESC LIMIT ?", [parseInt(limit)]);

    res.json({ success: true, data: desaList });
  } catch (error) {
    console.error("Get popular desa error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// ==================== BOOKING APIs ====================

// Create booking
app.post("/api/bookings", authenticateToken, async (req, res) => {
  try {
    const { desa_id, tanggal_kunjungan, jumlah_tiket, paket, total_harga, catatan } = req.body;
    const user_id = req.user.id;

    const booking_id = uuidv4();
    const booking_code = "DSG" + Date.now().toString().slice(-8);

    await dbRun(
      `INSERT INTO bookings (id, booking_code, user_id, desa_id, tanggal_kunjungan, jumlah_tiket, paket, total_harga, catatan, status, created_at) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending', DATETIME('now'))`,
      [booking_id, booking_code, user_id, desa_id, tanggal_kunjungan, jumlah_tiket, paket, total_harga, catatan],
    );

    // Increment booking count for desa
    await dbRun("UPDATE desa_wisata SET booking_count = booking_count + 1 WHERE id = ?", [desa_id]);

    res.status(201).json({
      success: true,
      message: "Booking created successfully",
      data: { booking_id, booking_code },
    });
  } catch (error) {
    console.error("Create booking error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get user bookings
app.get("/api/bookings/my", authenticateToken, async (req, res) => {
  try {
    const user_id = req.user.id;

    const bookings = await dbAll(
      `SELECT b.*, d.nama as desa_nama, d.image_url, d.lokasi 
             FROM bookings b 
             JOIN desa_wisata d ON b.desa_id = d.id 
             WHERE b.user_id = ? 
             ORDER BY b.created_at DESC`,
      [user_id],
    );

    res.json({ success: true, data: bookings });
  } catch (error) {
    console.error("Get user bookings error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get booking detail
app.get("/api/bookings/:id", authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    const booking = await dbGet(
      `SELECT b.*, d.nama as desa_nama, d.image_url, d.lokasi, d.deskripsi as desa_deskripsi 
             FROM bookings b 
             JOIN desa_wisata d ON b.desa_id = d.id 
             WHERE b.id = ? AND b.user_id = ?`,
      [id, req.user.id],
    );

    if (!booking) {
      return res.status(404).json({ success: false, message: "Booking not found" });
    }

    res.json({ success: true, data: booking });
  } catch (error) {
    console.error("Get booking detail error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Update payment
app.put("/api/bookings/:id/payment", authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { payment_method, payment_status } = req.body;

    await dbRun("UPDATE bookings SET payment_method = ?, payment_status = ?, status = ? WHERE id = ? AND user_id = ?", [payment_method, payment_status, payment_status === "paid" ? "confirmed" : "pending", id, req.user.id]);

    res.json({ success: true, message: "Payment status updated" });
  } catch (error) {
    console.error("Update payment error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Cancel booking
app.put("/api/bookings/:id/cancel", authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;

    await dbRun('UPDATE bookings SET status = "cancelled" WHERE id = ? AND user_id = ?', [id, req.user.id]);

    res.json({ success: true, message: "Booking cancelled successfully" });
  } catch (error) {
    console.error("Cancel booking error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// ==================== REVIEW APIs ====================

// Get reviews by desa
app.get("/api/reviews/desa/:desa_id", async (req, res) => {
  try {
    const { desa_id } = req.params;

    const reviews = await dbAll(
      `SELECT r.*, u.name as user_name, u.photo_url 
             FROM reviews r 
             JOIN users u ON r.user_id = u.id 
             WHERE r.desa_id = ? 
             ORDER BY r.created_at DESC`,
      [desa_id],
    );

    res.json({ success: true, data: reviews });
  } catch (error) {
    console.error("Get reviews error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Create review
app.post("/api/reviews", authenticateToken, async (req, res) => {
  try {
    const { desa_id, rating, comment } = req.body;
    const user_id = req.user.id;

    // Check if user has booked this desa
    const bookingExists = await dbGet('SELECT id FROM bookings WHERE user_id = ? AND desa_id = ? AND status = "confirmed"', [user_id, desa_id]);

    if (!bookingExists) {
      return res.status(400).json({ success: false, message: "You can only review desa you have visited" });
    }

    const review_id = uuidv4();
    await dbRun("INSERT INTO reviews (id, user_id, desa_id, rating, comment, created_at) VALUES (?, ?, ?, ?, ?, DATETIME('now'))", [review_id, user_id, desa_id, rating, comment]);

    // Update average rating for desa
    await updateDesaRating(desa_id);

    res.status(201).json({ success: true, message: "Review added successfully" });
  } catch (error) {
    console.error("Create review error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Helper function to update desa rating
async function updateDesaRating(desa_id) {
  const ratings = await dbGet("SELECT AVG(rating) as avg_rating, COUNT(*) as total FROM reviews WHERE desa_id = ?", [desa_id]);

  await dbRun("UPDATE desa_wisata SET rating = ?, total_reviews = ? WHERE id = ?", [ratings.avg_rating || 0, ratings.total || 0, desa_id]);
}

// ==================== WISHLIST APIs ====================

// Get user wishlist
app.get("/api/wishlist", authenticateToken, async (req, res) => {
  try {
    const user_id = req.user.id;

    const wishlist = await dbAll(
      `SELECT w.*, d.nama, d.lokasi, d.harga_tiket, d.image_url, d.rating 
             FROM wishlists w 
             JOIN desa_wisata d ON w.desa_id = d.id 
             WHERE w.user_id = ? 
             ORDER BY w.created_at DESC`,
      [user_id],
    );

    res.json({ success: true, data: wishlist });
  } catch (error) {
    console.error("Get wishlist error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Add to wishlist
app.post("/api/wishlist", authenticateToken, async (req, res) => {
  try {
    const { desa_id } = req.body;
    const user_id = req.user.id;

    // Check if already exists
    const existing = await dbGet("SELECT id FROM wishlists WHERE user_id = ? AND desa_id = ?", [user_id, desa_id]);

    if (existing) {
      return res.status(400).json({ success: false, message: "Already in wishlist" });
    }

    const wishlist_id = uuidv4();
    await dbRun("INSERT INTO wishlists (id, user_id, desa_id, created_at) VALUES (?, ?, ?, DATETIME('now'))", [wishlist_id, user_id, desa_id]);

    res.status(201).json({ success: true, message: "Added to wishlist" });
  } catch (error) {
    console.error("Add to wishlist error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Remove from wishlist
app.delete("/api/wishlist/:desa_id", authenticateToken, async (req, res) => {
  try {
    const { desa_id } = req.params;
    const user_id = req.user.id;

    await dbRun("DELETE FROM wishlists WHERE user_id = ? AND desa_id = ?", [user_id, desa_id]);

    res.json({ success: true, message: "Removed from wishlist" });
  } catch (error) {
    console.error("Remove from wishlist error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// ==================== ADMIN APIs ====================

// Get all users (Admin only)
app.get("/api/admin/users", authenticateToken, isAdmin, async (req, res) => {
  try {
    const users = await dbAll("SELECT id, name, email, phone, role, photo_url, created_at FROM users ORDER BY created_at DESC");

    res.json({ success: true, data: users });
  } catch (error) {
    console.error("Get users error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get all bookings (Admin only)
app.get("/api/admin/bookings", authenticateToken, isAdmin, async (req, res) => {
  try {
    const bookings = await dbAll(
      `SELECT b.*, u.name as user_name, u.email, d.nama as desa_nama 
             FROM bookings b 
             JOIN users u ON b.user_id = u.id 
             JOIN desa_wisata d ON b.desa_id = d.id 
             ORDER BY b.created_at DESC`,
    );

    res.json({ success: true, data: bookings });
  } catch (error) {
    console.error("Get admin bookings error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Update booking status (Admin only)
app.put("/api/admin/bookings/:id/status", authenticateToken, isAdmin, async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    await dbRun("UPDATE bookings SET status = ? WHERE id = ?", [status, id]);

    res.json({ success: true, message: "Booking status updated" });
  } catch (error) {
    console.error("Update booking status error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Get dashboard stats (Admin only)
app.get("/api/admin/stats", authenticateToken, isAdmin, async (req, res) => {
  try {
    const totalUsers = await dbGet("SELECT COUNT(*) as total FROM users");
    const totalDesa = await dbGet("SELECT COUNT(*) as total FROM desa_wisata");
    const totalBookings = await dbGet("SELECT COUNT(*) as total FROM bookings");
    const totalRevenue = await dbGet('SELECT SUM(total_harga) as total FROM bookings WHERE status = "confirmed"');

    res.json({
      success: true,
      data: {
        total_users: totalUsers.total,
        total_desa: totalDesa.total,
        total_bookings: totalBookings.total,
        total_revenue: totalRevenue.total || 0,
      },
    });
  } catch (error) {
    console.error("Get stats error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// ==================== NOTIFICATION APIs ====================

// Get user notifications
app.get("/api/notifications", authenticateToken, async (req, res) => {
  try {
    const user_id = req.user.id;

    const notifications = await dbAll("SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC LIMIT 50", [user_id]);

    res.json({ success: true, data: notifications });
  } catch (error) {
    console.error("Get notifications error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// Mark notification as read
app.put("/api/notifications/:id/read", authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const user_id = req.user.id;

    await dbRun("UPDATE notifications SET is_read = 1 WHERE id = ? AND user_id = ?", [id, user_id]);

    res.json({ success: true, message: "Notification marked as read" });
  } catch (error) {
    console.error("Mark notification error:", error);
    res.status(500).json({ success: false, message: "Internal server error" });
  }
});

// ==================== SQL DATABASE SCHEMA ====================

// Run this SQL to create database and tables
const initDatabase = async () => {
  try {
    // Users table
    await dbRun(`
            CREATE TABLE IF NOT EXISTS users (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                email TEXT UNIQUE NOT NULL,
                google_uid TEXT,
                facebook_uid TEXT,
                phone TEXT,
                password TEXT NOT NULL,
                role TEXT DEFAULT 'user',
                photo_url TEXT,
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        `);

    // Desa Wisata table
    await dbRun(`
            CREATE TABLE IF NOT EXISTS desa_wisata (
                id TEXT PRIMARY KEY,
                nama TEXT NOT NULL,
                lokasi TEXT NOT NULL,
                harga_tiket INTEGER DEFAULT 0,
                deskripsi TEXT,
                jam_buka TEXT,
                fasilitas TEXT,
                image_url TEXT,
                rating REAL DEFAULT 0,
                total_reviews INTEGER DEFAULT 0,
                view_count INTEGER DEFAULT 0,
                booking_count INTEGER DEFAULT 0,
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        `);

    // Bookings table
    await dbRun(`
            CREATE TABLE IF NOT EXISTS bookings (
                id TEXT PRIMARY KEY,
                booking_code TEXT UNIQUE NOT NULL,
                user_id TEXT NOT NULL,
                desa_id TEXT NOT NULL,
                tanggal_kunjungan DATE NOT NULL,
                jumlah_tiket INTEGER NOT NULL,
                paket TEXT DEFAULT 'Reguler',
                total_harga INTEGER NOT NULL,
                catatan TEXT,
                status TEXT DEFAULT 'pending',
                payment_method TEXT,
                payment_status TEXT DEFAULT 'unpaid',
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id),
                FOREIGN KEY (desa_id) REFERENCES desa_wisata(id)
            )
        `);

    // Reviews table
    await dbRun(`
            CREATE TABLE IF NOT EXISTS reviews (
                id TEXT PRIMARY KEY,
                user_id TEXT NOT NULL,
                desa_id TEXT NOT NULL,
                rating INTEGER CHECK (rating >= 1 AND rating <= 5),
                comment TEXT,
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id),
                FOREIGN KEY (desa_id) REFERENCES desa_wisata(id),
                UNIQUE(user_id, desa_id)
            )
        `);

    // Wishlists table
    await dbRun(`
            CREATE TABLE IF NOT EXISTS wishlists (
                id TEXT PRIMARY KEY,
                user_id TEXT NOT NULL,
                desa_id TEXT NOT NULL,
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id),
                FOREIGN KEY (desa_id) REFERENCES desa_wisata(id),
                UNIQUE(user_id, desa_id)
            )
        `);

    // Notifications table
    await dbRun(`
            CREATE TABLE IF NOT EXISTS notifications (
                id TEXT PRIMARY KEY,
                user_id TEXT NOT NULL,
                title TEXT NOT NULL,
                message TEXT NOT NULL,
                type TEXT,
                is_read INTEGER DEFAULT 0,
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id)
            )
        `);

    console.log("Database tables created successfully");

    // Create default admin if not exists
    const adminCheck = await dbGet("SELECT id FROM users WHERE email = ?", [ADMIN_EMAIL]);

    if (!adminCheck) {
      const adminId = uuidv4();
      const hashedPassword = await bcrypt.hash(ADMIN_PASSWORD, 10);
      await dbRun("INSERT INTO users (id, name, email, phone, password, role) VALUES (?, ?, ?, ?, ?, ?)", [adminId, "Administrator", ADMIN_EMAIL, "081234567890", hashedPassword, "admin"]);
      console.log(`Default admin created: ${ADMIN_EMAIL} / ${ADMIN_PASSWORD}`);
    }
  } catch (error) {
    console.error("Database initialization error:", error);
  }
};

// ==================== START SERVER ====================

initDatabase().then(async () => {
  const { seedData } = require("./seed");
  await seedData(dbRun, dbGet, uuidv4);

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`Server running on port ${PORT}`);
    console.log(`API Base URL: http://10.10.30.67:${PORT}/api`);
  });
});


