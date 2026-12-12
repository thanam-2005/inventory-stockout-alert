# Inventory Stock-out Alert System

Shows which products will run out before the supplier can deliver.

**Tech:** MySQL 8, Python, Streamlit

## How to run (Windows)
1. Install MySQL Server, MySQL Workbench and Python (tick "Add Python to PATH").
2. In Workbench, open `inventory_stockout_alert.sql` and execute it (run only once).
3. Double-click `run.bat`.
4. Type your MySQL password in the left side box of the page.

## Features
- Tables for products, suppliers and sales
- View for stock-out alerts and suggested order quantity
- Trigger to reduce stock on each sale
- Stored procedure to add stock

## Limitation
The alert uses the last 10 days of sales up to a fixed demo date (2026-12-12),
so sudden demand changes such as festivals are not predicted.
