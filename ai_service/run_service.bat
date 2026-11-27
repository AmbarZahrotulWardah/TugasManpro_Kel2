@echo off
echo ==============================================
echo   Menjalankan Lapau Khinara AI Service (FastAPI)
echo ==============================================
python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
pause
