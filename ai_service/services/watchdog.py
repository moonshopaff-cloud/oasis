from typing import List, Dict, Any
from pydantic import BaseModel
from datetime import datetime

class LogItem(BaseModel):
    company_id: str
    source: str
    level: str
    message: str
    created_at: datetime | None = None

class Watchdog:
    def __init__(self):
        self.buffer: List[LogItem] = []
        self.report: Dict[str, Any] = {"summary":"", "recommendations": [], "created_at": None}

    def push_logs(self, items: List[LogItem]):
        for it in items:
            if it.created_at is None:
                it.created_at = datetime.utcnow()
            self.buffer.append(it)

    def diagnose(self) -> Dict[str, Any]:
        # Simple heuristics
        errors = [x for x in self.buffer if x.level.lower() in ("error","critical")]
        warnings = [x for x in self.buffer if x.level.lower() == "warning"]
        summary = f"{len(errors)} erreurs / {len(warnings)} avertissements / {len(self.buffer)} logs."
        recs: List[str] = []
        if errors:
            recs.append("Vérifier les Edge Functions et redéployer si nécessaire.")
            recs.append("Contrôler les quotas Supabase et la connectivité.")
        if warnings:
            recs.append("Auditer la configuration (variables, licences, modèles).")
        if not recs:
            recs.append("Rien à signaler. Surveiller régulièrement.")
        self.report = {"summary": summary, "recommendations": recs, "created_at": datetime.utcnow().isoformat()}
        return self.report

    def current_report(self) -> Dict[str, Any]:
        return self.report
