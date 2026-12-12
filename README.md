# 📦 Inventory Stock-out Alert System

### Smart Inventory Monitoring and Stock-out Prediction

## 🌐 Frontend Live Demo

- **Local Frontend URL:** http://localhost:8501
- **Public Live URL:** https://YOUR-APP-NAME.streamlit.app

> Note: The public live URL will be available after deploying the application on a hosting platform.

---

## 📌 Project Overview

The Inventory Stock-out Alert System is an intelligent inventory management application designed to monitor product stock levels, analyze sales data, and predict potential stock shortages.

The system calculates average daily sales, estimates the number of days remaining before stock runs out, and generates automated stock alerts based on supplier delivery time.

It also recommends the required reorder quantity to help businesses maintain sufficient inventory and avoid unexpected stock shortages.

## ❗ Problem Statement

Traditional inventory management often relies on manual stock checking, which can lead to delayed reordering, unexpected stock shortages, and difficulties in tracking product availability.

This project addresses these challenges by automating inventory monitoring, analyzing recent sales patterns, and generating timely stock replenishment alerts.

## 🎯 Objectives

- Monitor product availability and stock levels.
- Analyze recent sales data.
- Predict potential stock shortages.
- Calculate estimated days of remaining stock.
- Generate automated reorder alerts.
- Suggest appropriate reorder quantities.
- Reduce manual inventory monitoring.

## ✨ Key Features

### 1. Inventory Monitoring
Displays product details and current available stock quantities.

### 2. Sales Management
Allows users to record product sales by selecting a product and entering the quantity sold.

### 3. Automatic Stock Reduction
Automatically reduces the available stock whenever a new sale is recorded using a MySQL trigger.

### 4. Stock-out Prediction
Analyzes the last 10 days of sales data to calculate average daily sales and estimate the remaining stock duration.

### 5. Smart Stock Alerts

The application generates four types of alerts:

- 🔴 **OUT OF STOCK:** No stock is available.
- 🔴 **ORDER NOW:** Stock may run out before the supplier delivers.
- 🟡 **ORDER SOON:** Stock may become insufficient soon.
- 🟢 **OK:** Available stock is sufficient.

### 6. Suggested Reorder Quantity
Calculates the recommended order quantity based on average daily sales, supplier delivery time, and an additional 7-day stock buffer.

### 7. Stock Replenishment
Allows users to add newly delivered stock using a MySQL stored procedure.

### 8. Interactive Dashboard
Displays total products, products requiring immediate orders, upcoming stock alerts, and detailed inventory information.

## 🔄 System Workflow

1. Store product and supplier information in the MySQL database.
2. Record product sales through the Streamlit application.
3. Automatically reduce stock after each sale.
4. Analyze recent sales information.
5. Calculate average daily sales.
6. Estimate the number of days remaining before stock runs out.
7. Generate alerts based on supplier delivery time.
8. Recommend the required reorder quantity.
9. Update inventory when new stock is received.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Python | Application logic |
| Streamlit | Frontend and interactive dashboard |
| MySQL 8 | Database management |
| Pandas | Data processing and display |
| MySQL Connector | Database connectivity |
| SQL Triggers | Automatic stock reduction |
| SQL Stored Procedures | Stock replenishment |

## 🗄️ Database Structure

**Database Name:** `inventory_alert`

**Tables:**
- `products` – Stores product details and current stock.
- `suppliers` – Stores supplier details and delivery time.
- `sales` – Stores product sales information.

**Additional Database Components:**
- `stock_alerts` – View for stock predictions and alerts.
- `before_sale_insert` – Trigger for automatic stock reduction.
- `add_stock` – Stored procedure for adding inventory.

## 📂 Project Structure

```text
Inventory-Stockout-Alert/
│
├── app.py
├── inventory_stockout_alert.sql
├── requirements.txt
├── README.md
└── run.bat
```

## ⚙️ Installation and Execution

### Prerequisites

- Python 3.x
- MySQL Server 8+
- MySQL Workbench
- Required Python packages

### Step 1: Database Setup

1. Open MySQL Workbench.
2. Open `inventory_stockout_alert.sql`.
3. Execute the SQL script.
4. The database and required tables will be created.

### Step 2: Install Dependencies

Run the following command:

```bash
pip install -r requirements.txt
```

### Step 3: Run the Application

Execute:

```bash
streamlit run app.py
```

### Step 4: Access the Frontend

Open your browser and visit:

http://localhost:8501

Enter your MySQL root password in the application sidebar to connect to the database.

## 📊 Expected Outcome

The system provides an automated approach to inventory monitoring and stock replenishment. It helps users identify products that need reordering, track stock availability, and make better purchasing decisions based on recent sales data.

## ⚠️ Limitations

- The current implementation uses a fixed demo date (2026-12-12) for sales analysis.
- Stock predictions depend on the available sales history.
- Sudden changes in customer demand may not be predicted accurately.

## 🚀 Future Enhancements

- Real-time sales data analysis.
- Email and notification-based stock alerts.
- Advanced demand forecasting.
- Multi-user authentication and access control.
- Detailed inventory analytics and visual reports.

## 🏁 Conclusion

The Inventory Stock-out Alert System demonstrates how Python, Streamlit, and MySQL can be integrated to develop an intelligent inventory management solution.

By combining sales analysis, automatic stock updates, supplier delivery information, and predictive stock alerts, the application helps businesses improve inventory control and reduce unexpected stock shortages.

---

**Project Category:** Python | Database Management | Inventory Automation

**Developed as an Inventory Stock-out Alert System Project.**
