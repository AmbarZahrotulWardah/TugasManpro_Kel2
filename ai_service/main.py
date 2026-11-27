import os
import sys
from pathlib import Path
from contextlib import asynccontextmanager
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
import joblib

# Pastikan path bundle model terbaca untuk unpickling lapau_preprocessing
BUNDLE_DIR = Path(__file__).parent / "lapau_khinara_model_bundle"
if str(BUNDLE_DIR) not in sys.path:
    sys.path.insert(0, str(BUNDLE_DIR))

import lapau_preprocessing  # Diperlukan untuk unpickling Pipeline scikit-learn

MODEL_PATH = BUNDLE_DIR / "model_pengeluaran_lapau.joblib"
model = None

@asynccontextmanager
async def lifespan(app: FastAPI):
    global model
    if not MODEL_PATH.exists():
        raise FileNotFoundError(f"File model tidak ditemukan di: {MODEL_PATH}")
    print(f"[AI Service] Memuat model dari {MODEL_PATH}...")
    model = joblib.load(MODEL_PATH)
    print("[AI Service] Model berhasil dimuat!")
    yield
    print("[AI Service] Mematikan AI Service...")

app = FastAPI(
    title="Lapau Khinara AI Service",
    description="Microservice Klasifikasi Pengeluaran menggunakan TF-IDF + Logistic Regression",
    version="1.0.0",
    lifespan=lifespan,
)

# CORS agar dapat dipanggil lokal jika diperlukan
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class PredictRequest(BaseModel):
    keterangan: str = Field(..., description="Teks keterangan/deskripsi pengeluaran", min_length=1)

class PredictResponse(BaseModel):
    kategori: str
    confidence: float
    status: str = "success"

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "lapau-khinara-ai-service",
        "model_loaded": model is not None
    }

@app.post("/predict", response_model=PredictResponse)
def predict_expense_category(payload: PredictRequest):
    if model is None:
        raise HTTPException(status_code=503, detail="Model belum siap dimuat")

    raw_text = payload.keterangan.strip()
    if not raw_text:
        raise HTTPException(status_code=400, detail="Keterangan pengeluaran tidak boleh kosong")

    # 1. Bersihkan teks sesuai preprocessing pada saat training
    cleaned_text = lapau_preprocessing.clean_text(raw_text)

    # 2. Prediksi kategori dan probabilitas confidence
    pred_category = model.predict([cleaned_text])[0]
    probabilities = model.predict_proba([cleaned_text])[0]
    confidence = float(max(probabilities))

    return PredictResponse(
        kategori=pred_category,
        confidence=round(confidence, 4),
        status="success"
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
