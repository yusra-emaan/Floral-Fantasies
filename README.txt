=======================================
  FLORAL FANTASIES - SETUP GUIDE
=======================================

STEP 1: MySQL Database Setup
------------------------------
1. MySQL Workbench kholo
2. New Query window kholo
3. floral.sql file ka poora content paste karo
4. Execute karo (Ctrl+Enter ya lightning button)
5. Database "floralDB" ban jayega

STEP 2: Node.js Install
------------------------------
1. https://nodejs.org pe jao
2. LTS version download karo
3. Install karo (Next Next Finish)
4. CMD kholo aur check karo: node --version

STEP 3: Backend Setup
------------------------------
1. VS Code kholo
2. Is folder (floral-backend) ko VS Code mein kholo
3. Terminal kholo (Ctrl + `)
4. Yeh command run karo:
   npm install
5. Phir yeh:
   node server.js

STEP 4: Test karo
------------------------------
Browser mein jao:
http://localhost:3000

"Floral Fantasies API is Running!" dikhega toh sab theek hai!

=======================================
  API ENDPOINTS
=======================================

AUTH:
  POST http://localhost:3000/api/auth/register
  POST http://localhost:3000/api/auth/login

PRODUCTS:
  GET  http://localhost:3000/api/products
  GET  http://localhost:3000/api/products/:id
  GET  http://localhost:3000/api/products/category/:id

CART:
  GET    http://localhost:3000/api/cart/:user_id
  POST   http://localhost:3000/api/cart/add
  PUT    http://localhost:3000/api/cart/update
  DELETE http://localhost:3000/api/cart/remove/:cart_id

ORDERS:
  POST http://localhost:3000/api/orders/place
  GET  http://localhost:3000/api/orders/user/:user_id
  GET  http://localhost:3000/api/orders/details/:order_id

=======================================
  DATABASE CONCEPTS COVERED
=======================================

Lab 01-02: DDL, DML - Tables banaye, data insert kiya
Lab 03:    Aggregate Functions - Dashboard stats
Lab 04:    Constraints, FK - users, products, orders linked
Lab 05:    Data Types - ENUM, DECIMAL, DATETIME used
Lab 06:    Joins - Cart aur Order details queries
Lab 07:    Views - ProductsView, OrderSummaryView
Lab 08:    Indexes - product_name, email, user_id indexes
Lab 09:    Subqueries - Order stats query
Lab 10:    Stored Procedures - GetAllProducts, PlaceOrder, etc.
Lab 11:    Triggers - Stock update, user audit, order audit
Lab 12:    Transactions - Order placement with rollback
