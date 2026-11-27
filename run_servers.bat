@echo off
echo ========================================================
echo   MENJALANKAN SERVER LAPAU KHINARA (AI SERVICE + BACKEND)
echo ========================================================
echo.
echo [1/2] Menyalakan AI Service (FastAPI - Port 8000)...
start "Lapau Khinara - AI Service (Port 8000)" cmd /k "cd ai_service && python -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload"

timeout /t 2 /nobreak >nul

echo [2/2] Menyalakan Backend Express (Port 4000)...
start "Lapau Khinara - Backend Express (Port 4000)" cmd /k "cd backend && node server.js"

echo.
echo ========================================================
echo   Semua server backend aktif!
echo   - AI Service : http://127.0.0.1:8000/docs
echo   - Express API: http://localhost:4000/api
echo.
echo   Sekarang buka terminal baru dan jalankan Flutter:
echo   cd frontend_flutter
echo   flutter run -d chrome
echo ========================================================
pause
