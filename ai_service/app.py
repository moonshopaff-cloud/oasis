import os, yaml
from typing import List
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from services.llm import LocalLLM
from services.rag import LocalRAG, RAGConfig
from services.watchdog import Watchdog, LogItem

# Ensure repository root is on sys.path so sibling package 'billing' is importable when running from ai_service/
import sys as _sys
try:
    _ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
    if _ROOT not in _sys.path:
        _sys.path.insert(0, _ROOT)
except Exception as _e:
    print(f"[ai_service] WARNING: failed to adjust sys.path for billing import: {_e}")

from billing.license_service import LicenseManager

# Load config relative to this file to avoid CWD issues
_BASE_DIR = os.path.dirname(__file__)
_CFG_PATH = os.path.join(_BASE_DIR, "config.yaml")
with open(_CFG_PATH, "r", encoding="utf-8") as f:
    CFG = yaml.safe_load(f)

app = FastAPI(title="Oasis AI 2025 Pro (Local CPU)")

LLM = LocalLLM.get(
    model_path=CFG["model_path"],
    ctx_tokens=CFG.get("ctx_tokens", 4096),
    n_threads=None
)

rag_cfg = RAGConfig(
    embed_model=CFG["embed_model"],
    index_path=CFG["faiss_index_path"],
    chunk_size=CFG["chunk_size"],
    chunk_overlap=CFG["chunk_overlap"],
)
RAG = LocalRAG(rag_cfg)
_env = os.getenv("OASIS_ENV", os.getenv("ENV", "development")).lower()
_license_secret = os.getenv("OASIS_AI_LICENSE_SECRET")
if _env in ("production", "prod") and not _license_secret:
    raise RuntimeError("OASIS_AI_LICENSE_SECRET must be set in production environment")
if not _license_secret:
    # allow a clear dev fallback when running locally
    _license_secret = "dev_secret"
    print("[ai_service] WARNING: OASIS_AI_LICENSE_SECRET not set, using development fallback (dev_secret). Set OASIS_ENV=production and provide a real secret for production.")

LM = LicenseManager(secret=_license_secret)
WD = Watchdog()
_is_mock = os.getenv("OASIS_AI_LLM_MOCK", "0") == "1"

# CORS configuration: open in development, controlled via env in production
if _env in ("production", "prod"):
    cors_env = os.getenv("OASIS_AI_CORS", "")
    allow_origins = [o.strip() for o in cors_env.split(",") if o.strip()]
    if not allow_origins:
        print("[ai_service] WARNING: OASIS_AI_CORS not set in production; CORS will be restrictive (no cross-origin).")
else:
    allow_origins = ["*"]

app.add_middleware(
    CORSMiddleware,
    allow_origins=allow_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class GenRequest(BaseModel):
    prompt: str
    system: str = "You are Oasis AI Copilot. Be concise and helpful."
    temperature: float = CFG.get("temperature", 0.7)
    top_p: float = CFG.get("top_p", 0.95)
    top_k: int = CFG.get("top_k", 40)
    max_tokens: int = CFG.get("max_tokens", 512)
    repeat_penalty: float = CFG.get("repeat_penalty", 1.1)

class SummarizeRequest(BaseModel):
    text: str
    style: str = "bullet"
    max_tokens: int = 256

class ClassifyRequest(BaseModel):
    text: str
    labels: List[str]

class ExtractRequest(BaseModel):
    text: str
    fields: List[str] = Field(default_factory=lambda: ["client_name","amount","date","invoice_number","vat"])

class RAGIngestRequest(BaseModel):
    doc_id: str
    content: str

class RAGQueryRequest(BaseModel):
    question: str
    k: int = 5
    system: str = "Use the provided context to answer as Oasis AI Copilot. If unknown, say you don't know."

class LicenseStatusRequest(BaseModel):
    company_id: str

@app.get("/api/health")
def health():
    return {
        "ok": True,
        "env": _env,
        "model_path": CFG["model_path"],
        "mock": _is_mock,
    }

@app.post("/api/generate")
def generate(req: GenRequest):
    out = LLM.chat(req.system, req.prompt, temperature=req.temperature, top_p=req.top_p, top_k=req.top_k, max_tokens=req.max_tokens, repeat_penalty=req.repeat_penalty)
    return {"completion": out}

@app.post("/api/summarize")
def summarize(req: SummarizeRequest):
    sys = "You are a professional summarizer for business documents."
    prompt = f"Summarize the following text in {req.style} style, max {req.max_tokens} tokens. Text:\n'''{req.text}'''"
    out = LLM.chat(sys, prompt, max_tokens=req.max_tokens)
    return {"summary": out}

@app.post("/api/classify")
def classify(req: ClassifyRequest):
    sys = "You are an expert text classifier. You must respond with exactly one label from the provided set."
    prompt = f"Given the text, choose one label from: {', '.join(req.labels)}. Reply ONLY the label.\nText:\n'''{req.text}'''"
    out = LLM.chat(sys, prompt, max_tokens=16)
    label = out.strip().split()[0]
    return {"label": label}

@app.post("/api/extract")
def extract(req: ExtractRequest):
    sys = "You extract structured fields from business text. Return strict JSON with the requested keys only."
    fields_csv = ", ".join(req.fields)
    prompt = f"Extract the fields [{fields_csv}] from the text. Output strict JSON only, no commentary.\nText:\n'''{req.text}'''"
    out = LLM.chat(sys, prompt, max_tokens=256)
    return {"json": out}

@app.post("/api/rag/ingest")
def rag_ingest(req: RAGIngestRequest):
    res = RAG.ingest(req.doc_id, req.content)
    return {"status": "ok", **res}

@app.post("/api/rag/query")
def rag_query(req: RAGQueryRequest):
    chunks = RAG.query(req.question, k=req.k)
    context = "\n\n".join([c for c,_ in chunks])
    user = f"Context:\n{context}\n\nQuestion: {req.question}\nAnswer in French."
    out = LLM.chat(req.system, user, max_tokens=384)
    return {"answer": out, "matches": [{"text": c, "score": s} for c,s in chunks]}

@app.get("/api/license/modules")
def license_modules():
    return {"modules": LM.available_modules()}

@app.post("/api/license/status")
def license_status(req: LicenseStatusRequest):
    return {"status": LM.status_for_company(req.company_id)}

# ---- Watchdog ----
@app.get("/api/watchdog/health")
def watchdog_health():
    return {"ok": True}

class WatchdogLogsRequest(BaseModel):
    items: List[LogItem]

@app.post("/api/watchdog/logs")
def watchdog_logs(req: WatchdogLogsRequest):
    WD.push_logs(req.items)
    return {"accepted": len(req.items)}

@app.get("/api/watchdog/report")
def watchdog_report():
    return {"report": WD.current_report()}

class DiagnoseRequest(BaseModel):
    note: str | None = None

@app.post("/api/watchdog/diagnose")
def watchdog_diagnose(req: DiagnoseRequest):
    rep = WD.diagnose()
    if req.note:
        rep["note"] = req.note
    return {"report": rep}
