const express = require('express');
const router = express.Router();
const db = require('../db');

// ✅ SPECIFIC routes PEHLE — warna /:user_id sab kuch match kar leta hai

// ADD TO CART
router.post('/add', (req, res) => {
    const { user_id, product_id, quantity } = req.body;

    if (!user_id || !product_id || !quantity) {
        return res.status(400).json({ success: false, message: 'Missing required fields' });
    }

    // Check if already in cart — update quantity
    db.query('SELECT * FROM cart WHERE user_id = ? AND product_id = ?', [user_id, product_id], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });

        if (results.length > 0) {
            db.query(
                'UPDATE cart SET quantity = quantity + ? WHERE user_id = ? AND product_id = ?',
                [quantity, user_id, product_id],
                (err) => {
                    if (err) return res.status(500).json({ success: false, message: 'Update failed' });
                    res.json({ success: true, message: 'Cart updated!' });
                }
            );
        } else {
            db.query(
                'INSERT INTO cart (user_id, product_id, quantity) VALUES (?, ?, ?)',
                [user_id, product_id, quantity],
                (err) => {
                    if (err) return res.status(500).json({ success: false, message: 'Add to cart failed' });
                    res.json({ success: true, message: 'Added to cart!' });
                }
            );
        }
    });
});

// UPDATE QUANTITY
router.put('/update', (req, res) => {
    const { cart_id, quantity } = req.body;

    if (!cart_id || !quantity) {
        return res.status(400).json({ success: false, message: 'Missing cart_id or quantity' });
    }

    db.query('UPDATE cart SET quantity = ? WHERE cart_id = ?', [quantity, cart_id], (err) => {
        if (err) return res.status(500).json({ success: false, message: 'Update failed' });
        res.json({ success: true, message: 'Quantity updated!' });
    });
});

// REMOVE FROM CART
router.delete('/remove/:cart_id', (req, res) => {
    db.query('DELETE FROM cart WHERE cart_id = ?', [req.params.cart_id], (err) => {
        if (err) return res.status(500).json({ success: false, message: 'Remove failed' });
        res.json({ success: true, message: 'Item removed from cart!' });
    });
});

// CLEAR CART
router.delete('/clear/:user_id', (req, res) => {
    db.query('DELETE FROM cart WHERE user_id = ?', [req.params.user_id], (err) => {
        if (err) return res.status(500).json({ success: false, message: 'Clear failed' });
        res.json({ success: true, message: 'Cart cleared!' });
    });
});

// ✅ GENERIC route SABSE AKHIR MEIN — specific routes ke baad
// GET CART ITEMS (Join - Lab 06)
router.get('/:user_id', (req, res) => {
    const query = `
        SELECT c.cart_id, c.quantity, c.added_at,
               p.product_id, p.product_name, p.price, p.image,
               (c.quantity * p.price) AS subtotal
        FROM cart c
        JOIN products p ON c.product_id = p.product_id
        WHERE c.user_id = ?`;

    db.query(query, [req.params.user_id], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, cart: results });
    });
});

module.exports = router;
