import os, hmac, hashlib, json, time, pathlib
from typing import Dict, List

LIC_DIR = pathlib.Path(".oasis_licenses")

class LicenseManager:
    def __init__(self, secret: str):
        self.secret = secret.encode("utf-8")
        LIC_DIR.mkdir(exist_ok=True)

    def _sign(self, payload: dict) -> str:
        data = json.dumps(payload, sort_keys=True, separators=(",",":")).encode("utf-8")
        return hmac.new(self.secret, data, hashlib.sha256).hexdigest()

    def issue(self, company_id: str, modules: List[str], ttl_days: int | None = None) -> str:
        exp = int(time.time()) + ttl_days * 86400 if ttl_days else None
        payload = {"company_id": company_id, "modules": sorted(modules), "exp": exp}
        sig = self._sign(payload)
        token = json.dumps({"p": payload, "s": sig})
        for m in modules:
            (LIC_DIR / f"{company_id}.{m}.lic").write_text(token, encoding="utf-8")
        return token

    def verify(self, token: str) -> bool:
        try:
            obj = json.loads(token)
            payload, sig = obj["p"], obj["s"]
            if payload.get("exp") and time.time() > payload["exp"]:
                return False
            return hmac.new(self.secret, json.dumps(payload, sort_keys=True, separators=(",",":")).encode("utf-8"), hashlib.sha256).hexdigest() == sig
        except Exception:
            return False

    def status_for_company(self, company_id: str) -> Dict[str, bool]:
        res: Dict[str,bool] = {}
        for f in LIC_DIR.glob(f"{company_id}.*.lic"):
            token = f.read_text(encoding="utf-8")
            ok = self.verify(token)
            mod = f.name.split(".")[1]
            res[mod] = ok
        return res

    def available_modules(self) -> List[str]:
        try:
            import json, pathlib
            data = json.loads(pathlib.Path("billing/pricing.json").read_text(encoding="utf-8"))
            return [m["code"] for m in data.get("modules",[])]
        except Exception:
            return ["ai_summary","ai_extract","ai_forecast","ai_relance","ai_sentiment","ai_price_suggest","ai_copilot"]
