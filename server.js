const express = require('express');
const cors = require('cors');
const path = require('path');
const db = require('./db');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Serve frontend files (HTML, CSS, JS, Images)
app.use(express.static(__dirname));

// API Routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/products', require('./routes/products'));
app.use('/api/cart', require('./routes/cart'));
app.use('/api/orders', require('./routes/orders'));

// Homepage
app.get('/', (req, res) => {
res.sendFile(path.join(__dirname, 'index.html'));
});

// Start Server
app.listen(PORT, () => {
console.log(`🚀 Server running at http://localhost:${PORT}`);
console.log('🌸 Floral Fantasies Website Ready');
});

const path = require('path');

// Yeh line add karo — apna frontend folder ka path do
app.use(express.static(path.join(__dirname, '../')));
// Ya agar same folder mein hain:
app.use(express.static(path.join(__dirname, 'public')));
