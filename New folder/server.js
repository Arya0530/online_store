const express = require('express');
const { Pool } = require('pg');
const bcrypt = require('bcrypt');
const cors = require('cors');
const session = require('express-session');
const path = require('path');
const helmet = require('helmet');

const app = express();

// Middleware
app.use(cors({
  origin: 'http://localhost:3000',
  credentials: true
}));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Konfigurasi helmet dengan CSP yang lebih fleksibel
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      imgSrc: ["'self'", "data:", "blob:"],
      scriptSrc: ["'self'", "'unsafe-inline'"], // Untuk inline scripts
      styleSrc: ["'self'", "'unsafe-inline'"],
      connectSrc: ["'self'"],
      objectSrc: ["'none'"],
      upgradeInsecureRequests: null, // Disable untuk development
    },
  },
  crossOriginEmbedderPolicy: false // Disable untuk development
}));

// Konfigurasi sesi
app.use(session({
  secret: 'shopease-secret-key-2025', // Ganti dengan secret yang lebih aman di produksi
  resave: false,
  saveUninitialized: false,
  cookie: { 
    secure: false, // Set ke true jika menggunakan HTTPS
    httpOnly: true,
    maxAge: 24 * 60 * 60 * 1000 // 24 jam
  },
}));

// Konfigurasi koneksi ke PostgreSQL
const pool = new Pool({
  user: 'postgres',
  host: 'localhost',
  database: 'online_store',
  password: '123', // Ganti dengan password yang sesuai
  port: 5432,
  max: 20, // Maximum number of clients in pool
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Tes koneksi ke PostgreSQL
pool.connect((err, client, release) => {
  if (err) {
    console.error('❌ Error connecting to PostgreSQL:', err.stack);
    console.error('Make sure PostgreSQL is running and database "online_store" exists');
  } else {
    console.log('✅ Connected to PostgreSQL successfully');
  }
  if (release) release();
});

// Tes query untuk memastikan tabel ada
pool.query('SELECT NOW() as current_time', (err, result) => {
  if (err) {
    console.error('❌ Database query test failed:', err);
  } else {
    console.log('✅ Database query test successful:', result.rows[0]);
  }
});

// Test tabel pengguna
pool.query('SELECT COUNT(*) FROM pengguna', (err, result) => {
  if (err) {
    console.error('❌ Table "pengguna" not found or accessible:', err.message);
    console.log('Make sure to run the SQL script to create the database tables');
  } else {
    console.log(`✅ Table "pengguna" found with ${result.rows[0].count} records`);
  }
});

// Middleware untuk proteksi halaman
const authMiddleware = (req, res, next) => {
  if (!req.session.user) {
    return res.status(403).json({ error: 'Please login first' });
  }
  next();
};

// Serve file statis dari root direktori
app.use(express.static(path.join(__dirname)));

// Routes untuk halaman statis
app.get('/', (req, res) => {
  console.log('Serving login page');
  res.sendFile(path.join(__dirname, 'login.html'));
});

app.get('/register', (req, res) => {
  console.log('Serving register page');
  res.sendFile(path.join(__dirname, 'register.html'));
});

app.get('/login', (req, res) => {
  console.log('Serving login page via /login route');
  res.sendFile(path.join(__dirname, 'login.html'));
});

app.get('/toko_online', authMiddleware, (req, res) => {
  console.log('Serving toko_online page');
  res.sendFile(path.join(__dirname, 'toko_online.html'));
});

// Endpoint untuk registrasi
app.post('/register', async (req, res) => {
  console.log('📝 Registration request received:', req.body);
  
  const { username, email, phone, password } = req.body;

  // Validasi input
  if (!username || !email || !password) {
    console.log('❌ Registration failed: Missing required fields');
    return res.status(400).json({ error: 'Username, email, and password are required' });
  }

  if (username.length < 3) {
    console.log('❌ Registration failed: Username too short');
    return res.status(400).json({ error: 'Username must be at least 3 characters long' });
  }

  if (password.length < 8) {
    console.log('❌ Registration failed: Password too short');
    return res.status(400).json({ error: 'Password must be at least 8 characters long' });
  }

  // Validasi format email
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailRegex.test(email)) {
    console.log('❌ Registration failed: Invalid email format');
    return res.status(400).json({ error: 'Please enter a valid email address' });
  }

  try {
    // Check apakah email sudah ada
    const existingUser = await pool.query('SELECT id FROM pengguna WHERE email = $1', [email]);
    if (existingUser.rows.length > 0) {
      console.log('❌ Registration failed: Email already exists');
      return res.status(400).json({ error: 'Email already exists. Please use a different email address.' });
    }

    // Hash password
    console.log('🔐 Hashing password...');
    const hashedPassword = await bcrypt.hash(password, 12);

    // Insert ke database
    console.log('💾 Inserting user to database...');
    const result = await pool.query(
      'INSERT INTO pengguna (name, email, phone, password, is_seller, created_at) VALUES ($1, $2, $3, $4, $5, NOW()) RETURNING id, name, email, created_at',
      [username, email, phone || null, hashedPassword, true]
    );

    console.log('✅ User registered successfully:', {
      id: result.rows[0].id,
      name: result.rows[0].name,
      email: result.rows[0].email,
      created_at: result.rows[0].created_at
    });

    res.status(201).json({
      message: 'Registration successful! You can now login with your new account.',
      user: {
        id: result.rows[0].id,
        name: result.rows[0].name,
        email: result.rows[0].email
      }
    });
  } catch (err) {
    console.error('❌ Registration error:', err);

    if (err.code === '23505') { // Unique violation
      res.status(400).json({ error: 'Email already exists. Please use a different email address.' });
    } else if (err.code === '42P01') { // Table tidak ada
      res.status(500).json({ error: 'Database table not found. Please contact administrator.' });
    } else if (err.code === '28P01') { // Authentication failed
      res.status(500).json({ error: 'Database connection failed. Please contact administrator.' });
    } else {
      res.status(500).json({ error: 'Registration failed. Please try again later.' });
    }
  }
});

// Endpoint untuk login
app.post('/login', async (req, res) => {
  console.log('🔑 Login request received:', { username: req.body.username });
  
  const { username, password } = req.body;

  if (!username || !password) {
    console.log('❌ Login failed: Missing credentials');
    return res.status(400).json({ error: 'Email and password are required' });
  }

  try {
    // Cari user berdasarkan email
    const result = await pool.query('SELECT * FROM pengguna WHERE email = $1', [username]);
    const user = result.rows[0];

    if (!user) {
      console.log('❌ Login failed: User not found');
      return res.status(400).json({ error: 'Invalid email or password' });
    }

    // Verify password
    console.log('🔐 Verifying password...');
    const passwordMatch = await bcrypt.compare(password, user.password);
    if (!passwordMatch) {
      console.log('❌ Login failed: Invalid password');
      return res.status(400).json({ error: 'Invalid email or password' });
    }

    // Simpan user di session
    req.session.user = {
      id: user.id,
      name: user.name,
      email: user.email,
      is_seller: user.is_seller
    };

    console.log('✅ Login successful for user:', user.name);

    res.json({
      message: 'Login successful',
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        is_seller: user.is_seller
      },
      redirect: '/toko_online'
    });
  } catch (err) {
    console.error('❌ Login error:', err);
    res.status(500).json({ error: 'Server error during login. Please try again.' });
  }
});

// Endpoint untuk logout
app.post('/logout', (req, res) => {
  console.log('👋 Logout request received');
  req.session.destroy((err) => {
    if (err) {
      console.error('❌ Logout error:', err);
      return res.status(500).json({ error: 'Logout failed' });
    }
    console.log('✅ User logged out successfully');
    res.json({
      message: 'Logged out successfully',
      redirect: '/'
    });
  });
});

// Endpoint untuk mendapatkan daftar produk
app.get('/products', authMiddleware, async (req, res) => {
  console.log('📦 Products request received');
  try {
    const result = await pool.query(`
      SELECT p.*, k.name as category_name 
      FROM produk p 
      LEFT JOIN kategori k ON p.category_id = k.id 
      ORDER BY p.created_at DESC
    `);
    console.log(`✅ Returning ${result.rows.length} products`);
    res.json(result.rows);
  } catch (err) {
    console.error('❌ Products fetch error:', err);
    res.status(500).json({ error: 'Failed to fetch products' });
  }
});

// Endpoint untuk mendapatkan daftar kategori
app.get('/categories', authMiddleware, async (req, res) => {
  console.log('📂 Categories request received');
  try {
    const result = await pool.query('SELECT * FROM kategori ORDER BY name');
    console.log(`✅ Returning ${result.rows.length} categories`);
    res.json(result.rows);
  } catch (err) {
    console.error('❌ Categories fetch error:', err);
    res.status(500).json({ error: 'Failed to fetch categories' });
  }
});

// Endpoint untuk mendapatkan info user yang sedang login
app.get('/user', authMiddleware, (req, res) => {
  console.log('👤 User info request received');
  res.json(req.session.user);
});

// Endpoint untuk menambah produk (seller only)
app.post('/products', authMiddleware, async (req, res) => {
  console.log('➕ Add product request received:', req.body);
  
  const { name, description, price, category_id, stock, image } = req.body;
  const user_id = req.session.user.id;

  // Validasi input
  if (!name || !price || !category_id) {
    return res.status(400).json({ error: 'Name, price, and category are required' });
  }

  if (price <= 0) {
    return res.status(400).json({ error: 'Price must be greater than 0' });
  }

  try {
    const result = await pool.query(
      'INSERT INTO produk (name, description, price, category_id, user_id, stock, image, created_at) VALUES ($1, $2, $3, $4, $5, $6, $7, NOW()) RETURNING *',
      [name, description, parseFloat(price), parseInt(category_id), user_id, parseInt(stock) || 0, image || null]
    );

    console.log('✅ Product added successfully:', result.rows[0]);
    res.status(201).json({
      message: 'Product added successfully',
      product: result.rows[0]
    });
  } catch (err) {
    console.error('❌ Add product error:', err);
    res.status(500).json({ error: 'Failed to add product' });
  }
});

// Endpoint untuk update produk
app.put('/products/:id', authMiddleware, async (req, res) => {
  console.log('✏️ Update product request received:', req.params.id, req.body);
  
  const productId = req.params.id;
  const { name, description, price, category_id, stock, image } = req.body;
  const user_id = req.session.user.id;

  try {
    // Cek apakah produk milik user
    const checkResult = await pool.query('SELECT * FROM produk WHERE id = $1 AND user_id = $2', [productId, user_id]);
    if (checkResult.rows.length === 0) {
      return res.status(403).json({ error: 'You can only update your own products' });
    }

    const result = await pool.query(
      'UPDATE produk SET name = $1, description = $2, price = $3, category_id = $4, stock = $5, image = $6, updated_at = NOW() WHERE id = $7 AND user_id = $8 RETURNING *',
      [name, description, parseFloat(price), parseInt(category_id), parseInt(stock), image, productId, user_id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    console.log('✅ Product updated successfully:', result.rows[0]);
    res.json({
      message: 'Product updated successfully',
      product: result.rows[0]
    });
  } catch (err) {
    console.error('❌ Update product error:', err);
    res.status(500).json({ error: 'Failed to update product' });
  }
});

// Endpoint untuk delete produk
app.delete('/products/:id', authMiddleware, async (req, res) => {
  console.log('🗑️ Delete product request received:', req.params.id);
  
  const productId = req.params.id;
  const user_id = req.session.user.id;

  try {
    const result = await pool.query('DELETE FROM produk WHERE id = $1 AND user_id = $2 RETURNING *', [productId, user_id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found or you do not have permission to delete it' });
    }

    console.log('✅ Product deleted successfully:', result.rows[0]);
    res.json({
      message: 'Product deleted successfully',
      product: result.rows[0]
    });
  } catch (err) {
    console.error('❌ Delete product error:', err);
    res.status(500).json({ error: 'Failed to delete product' });
  }
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({
    status: 'OK',
    timestamp: new Date().toISOString(),
    uptime: process.uptime()
  });
});

// Middleware untuk menangkap error 404
app.use((req, res, next) => {
  console.log('❌ 404 - Page not found:', req.url);
  res.status(404).json({ error: 'Page not found' });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('❌ Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

// Jalankan server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log('\n🚀 ShopEase Server Started!');
  console.log(`📍 Server running on http://localhost:${PORT}`);
  console.log('🔗 Routes available:');
  console.log('   - GET  /           → Login page');
  console.log('   - GET  /register   → Register page');
  console.log('   - POST /register   → Register user');
  console.log('   - POST /login      → Login user');
  console.log('   - POST /logout     → Logout user');
  console.log('   - GET  /products   → Get products (auth required)');
  console.log('   - GET  /toko_online → Main shop page (auth required)');
  console.log('\n🗄️ Database: PostgreSQL on localhost:5432');
  console.log('📋 Database name: online_store');
  console.log('\nMake sure PostgreSQL is running and tables are created!');
  console.log('═'.repeat(60));
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\n🛑 Shutting down server...');
  pool.end(() => {
    console.log('📊 Database connection closed');
    console.log('👋 Server stopped gracefully');
    process.exit(0);
  });
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (err, promise) => {
  console.error('❌ Unhandled Promise Rejection:', err);
});

// Handle uncaught exceptions
process.on('uncaughtException', (err) => {
  console.error('❌ Uncaught Exception:', err);
  process.exit(1);
});