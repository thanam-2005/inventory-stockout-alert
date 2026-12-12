@echo off
cd /d "%~dp0"
python -m pip install streamlit mysql-connector-python pandas
python -m streamlit run app.py
pause
