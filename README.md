# Ashan Atelier

A website for a wedding dress rental business, built by a team of four.

## My role
Back-end developer (PHP and MySQL).

## Features
- Registration and login with role-based sessions
- Collection pages showing dress size, color, style and rental price
- Customer dashboard with order status and payment amount
- Prepared SQL statements for database queries
- Service pages for rental, made to order and made for rent

## Tech stack
PHP, MySQL, HTML, CSS

## Database
`ashanatelier.sql` covers users, measurements, dress collections, orders, payments and rentals.

- Stored procedures: `sp_calculate_late_fee`, `sp_calculate_total`, `sp_login_check`, `sp_monthly_sales`
- Triggers: `after_insert_customermeasurement_update_mfr_size`, `after_update_customermeasurement_update_mfr_size`, `before_insert_mfr_set_size_snapshot`, `trg_cancel_order_and_cleanup`, `tr_block_payment_if_cancelled`, `tr_revert_order_status_after_payment_delete`, `ad_rental_release_on_delete`, `before_insert_rental_late_fee`, `before_insert_rental_prevent_overlap`, `before_update_rental_late_fee`, `tg_mfr_to_rental_collection_after_return`, `tr_dress_mark_rented_after_rental`, `tr_rental_block_if_not_available`
- A view, `user_public_safe`, that leaves out passwords and contact details

## Run locally
1. Copy the project into your XAMPP or MAMP `htdocs` folder.
2. Create a MySQL database named `ashanatelier`. Then import `ashanatelier.sql`, which contains the tables and sample data.
3. Set your database credentials in `db_connect.php`.
4. Open http://localhost/ashanatelier/home.php

## Known limitations
- The login and registration code does not yet match the schema. The schema stores bcrypt password hashes and encrypted name, email and phone fields, while the PHP code compares plain-text passwords and looks up a plain email. Sign-in needs to be updated before it works with this schema.
