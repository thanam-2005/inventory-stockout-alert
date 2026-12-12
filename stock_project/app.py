import mysql.connector
import pandas as pd
import streamlit as st

DEMO_DATE = "2026-12-12"        # same date as the stock_alerts view


def get_connection():
    return mysql.connector.connect(
        host="localhost", user="root", password=password,
        database="inventory_alert", autocommit=True,
    )


def fetch(sql):
    cur = conn.cursor(dictionary=True)
    cur.execute(sql)
    return pd.DataFrame(cur.fetchall())


st.set_page_config(page_title="Stock-out Alert", layout="wide")
st.title("Inventory Stock-out Alert System")

password = st.sidebar.text_input("MySQL root password", type="password")
if not password:
    st.info("Type your MySQL password in the left side box and press Enter.")
    st.stop()

try:
    conn = get_connection()
except mysql.connector.Error as err:
    st.error(f"Cannot connect to MySQL: {err.msg}")
    st.stop()

# Show the message saved before the page refreshed
if "msg" in st.session_state:
    st.success(st.session_state.pop("msg"))

products = fetch("SELECT product_id, product_name FROM products ORDER BY product_name")
names = dict(zip(products["product_name"], products["product_id"]))

left, right = st.columns(2)

with left.form("sale"):
    st.subheader("Record a sale")
    name = st.selectbox("Product", list(names), key="sale_product")
    qty = st.number_input("Quantity sold", min_value=1, step=1)
    if st.form_submit_button("Save sale"):
        try:
            conn.cursor().execute(
                "INSERT INTO sales (product_id, quantity, sale_date) VALUES (%s, %s, %s)",
                (int(names[name]), int(qty), DEMO_DATE),
            )
            st.session_state["msg"] = "Sale saved"
            st.rerun()
        except mysql.connector.Error as err:
            st.error(err.msg)

with right.form("stock"):
    st.subheader("Add stock")
    name2 = st.selectbox("Product", list(names), key="stock_product")
    qty2 = st.number_input("Quantity received", min_value=1, step=1)
    if st.form_submit_button("Add stock"):
        conn.cursor().callproc("add_stock", (int(names[name2]), int(qty2)))
        st.session_state["msg"] = "Stock added"
        st.rerun()

alerts = fetch("SELECT * FROM stock_alerts ORDER BY days_left IS NULL, days_left")

c1, c2, c3 = st.columns(3)
c1.metric("Total products", len(alerts))
c2.metric("Order now", int(alerts["alert"].isin(["ORDER NOW", "OUT OF STOCK"]).sum()))
c3.metric("Order soon", int((alerts["alert"] == "ORDER SOON").sum()))

st.subheader("Stock alerts")


def colour(value):
    colours = {"OUT OF STOCK": "#ffb3b3", "ORDER NOW": "#ffb3b3",
               "ORDER SOON": "#ffe599", "OK": "#c6efce"}
    return f"background-color: {colours[value]}; color: black" if value in colours else ""


st.dataframe(alerts.style.map(colour, subset=["alert"]),
             hide_index=True, width="stretch")

conn.close()
