# GramUdyam AI backend

## 1. Setup

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
copy .env.example .env   # Windows
# or: cp .env.example .env
```

Put your Gemini API key in `.env` as `GEMINI_API_KEY=...`.

## 2. Run

```bash
uvicorn main:app --host 0.0.0.0 --port 8000
```

The Flutter Android emulator uses `http://10.0.2.2:8000` by default. For a physical phone, run the backend on your computer's LAN and launch Flutter with:

```bash
flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000
```

For production, deploy this backend to Cloud Run, Render, Railway, etc. and pass its HTTPS URL as `API_BASE_URL`.
