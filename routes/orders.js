const express = require('express');
const router = express.Router();
const db = require('../db');

// PLACE ORDER (Transaction + Stored Procedure - Lab 10, 12)
router.post('/place', (req, res) => {
    const { user_id, items, total_amount, tax } = req.body;

    // Start Transaction
    db.beginTransaction((err) => {
        if (err) return res.status(500).json({ success: false, message: 'Transaction failed' });

        // Insert order
        db.query(
            'INSERT INTO orders (user_id, total_amount, tax) VALUES (?, ?, ?)',
            [user_id, total_amount, tax],
            (err, result) => {
                if (err) {
                    return db.rollback(() => {
                        res.status(500).json({ success: false, message: 'Order failed' });
                    });
                }

                const order_id = result.insertId;

                // Insert order items
                const itemValues = items.map(item => [order_id, item.product_id, item.quantity, item.price]);

                db.query(
                    'INSERT INTO order_items (order_id, product_id, quantity, price) VALUES ?',
                    [itemValues],
                    (err) => {
                        if (err) {
                            return db.rollback(() => {
                                res.status(500).json({ success: false, message: 'Order items failed' });
                            });
                        }

                        // Clear cart after order
                        db.query('DELETE FROM cart WHERE user_id = ?', [user_id], (err) => {
                            if (err) {
                                return db.rollback(() => {
                                    res.status(500).json({ success: false, message: 'Cart clear failed' });
                                });
                            }

                            // Commit transaction
                            db.commit((err) => {
                                if (err) {
                                    return db.rollback(() => {
                                        res.status(500).json({ success: false, message: 'Commit failed' });
                                    });
                                }
                                res.json({ success: true, message: 'Order placed successfully!', order_id });
                            });
                        });
                    }
                );
            }
        );
    });
});

// GET USER ORDERS (Stored Procedure - Lab 10)
router.get('/user/:user_id', (req, res) => {
    db.query('CALL GetUserOrders(?)', [req.params.user_id], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, orders: results[0] });
    });
});

// GET ORDER DETAILS with items (Join - Lab 06)
router.get('/details/:order_id', (req, res) => {
    const query = `
        SELECT oi.item_id, oi.quantity, oi.price,
               p.product_name, p.image,
               (oi.quantity * oi.price) AS subtotal
        FROM order_items oi
        JOIN products p ON oi.product_id = p.product_id
        WHERE oi.order_id = ?`;

    db.query(query, [req.params.order_id], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, items: results });
    });
});

// GET DASHBOARD STATS (Stored Procedure - Lab 10)
router.get('/stats/dashboard', (req, res) => {
    db.query('CALL GetDashboardStats()', (err, results) => {
        if (err) return res.status(500).json({ success: false, message: 'Database error' });
        res.json({ success: true, stats: results[0][0] });
    });
});

module.exports = router;
