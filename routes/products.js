const express = require('express');
const router = express.Router();
const db = require('../db');

// GET ALL PRODUCTS (using View - Lab 07)
router.get('/', (req, res) => {
    db.query('SELECT * FROM ProductsView', (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, products: results });
    });
});

// GET SINGLE PRODUCT
router.get('/:id', (req, res) => {
    db.query('SELECT * FROM ProductsView WHERE product_id = ?', [req.params.id], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        if (results.length === 0) return res.status(404).json({ success: false, message: 'Product not found' });
        res.json({ success: true, product: results[0] });
    });
});

// GET PRODUCTS BY CATEGORY (Stored Procedure - Lab 10)
router.get('/category/:id', (req, res) => {
    db.query('CALL GetProductsByCategory(?)', [req.params.id], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, products: results[0] });
    });
});

// GET ALL CATEGORIES
router.get('/all/categories', (req, res) => {
    db.query('SELECT * FROM categories', (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, categories: results });
    });
});

module.exports = router;
