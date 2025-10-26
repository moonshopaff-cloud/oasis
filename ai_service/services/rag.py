from typing import List, Tuple
import os, json
import numpy as np
from pydantic import BaseModel

try:
    import faiss  # type: ignore
except ImportError:
    faiss = None

try:
    from sentence_transformers import SentenceTransformer
except ImportError:
    SentenceTransformer = None
except KeyboardInterrupt:
    raise
except Exception as e:
    print(f"[RAG] Warning: SentenceTransformers import failed: {e}")
    SentenceTransformer = None

class RAGConfig(BaseModel):
    embed_model: str
    index_path: str
    chunk_size: int = 800
    chunk_overlap: int = 120

class LocalRAG:
    def __init__(self, cfg: RAGConfig):
        self.cfg = cfg
        self.enabled = faiss is not None and SentenceTransformer is not None
        self.model = SentenceTransformer(cfg.embed_model) if self.enabled else None
        self.index = None
        self.docs: List[str] = []
        self._load_index()

    def _load_index(self):
        if not self.enabled:
            self.docs = []
            return
        if os.path.exists(self.cfg.index_path):
            self.index = faiss.read_index(self.cfg.index_path)
            docs_path = self.cfg.index_path + ".docs.json"
            if os.path.exists(docs_path):
                with open(docs_path, "r", encoding="utf-8") as f:
                    self.docs = json.load(f)

    def _save_index(self):
        if not self.enabled:
            return
        if self.index is not None:
            faiss.write_index(self.index, self.cfg.index_path)
            with open(self.cfg.index_path + ".docs.json", "w", encoding="utf-8") as f:
                json.dump(self.docs, f, ensure_ascii=False, indent=2)

    def _chunk(self, text: str) -> List[str]:
        s, size, overlap = 0, self.cfg.chunk_size, self.cfg.chunk_overlap
        chunks = []
        while s < len(text):
            e = min(len(text), s + size)
            chunks.append(text[s:e])
            s = e - overlap
            if s < 0: s = e
        return chunks

    def ingest(self, doc_id: str, content: str):
        if not self.enabled or self.model is None:
            # Fallback : simple stockage des chunks sans index vectoriel
            chunks = self._chunk(content)
            self.docs.extend(chunks)
            return {"doc_id": doc_id, "chunks": len(chunks), "mode": "mock"}
        chunks = self._chunk(content)
        embs = self.model.encode(chunks, convert_to_numpy=True, normalize_embeddings=True)
        if self.index is None:
            self.index = faiss.IndexFlatIP(embs.shape[1])
        self.index.add(embs.astype(np.float32))
        self.docs.extend(chunks)
        self._save_index()
        return {"doc_id": doc_id, "chunks": len(chunks)}

    def query(self, q: str, k: int = 5) -> List[Tuple[str, float]]:
        if not self.docs:
            return []
        if not self.enabled or self.index is None or self.model is None:
            # Fallback : renvoyer les chunks contenant le mot-clé
            q_lower = q.lower()
            results: List[Tuple[str, float]] = []
            for chunk in self.docs:
                score = 1.0 if q_lower in chunk.lower() else 0.1
                if score > 0:
                    results.append((chunk, score))
            return results[:k]
        if self.index is None:
            return []
        q_emb = self.model.encode([q], convert_to_numpy=True, normalize_embeddings=True).astype(np.float32)
        D, I = self.index.search(q_emb, k)
        res = []
        for score, idx in zip(D[0], I[0]):
            if idx < 0 or idx >= len(self.docs): 
                continue
            res.append((self.docs[idx], float(score)))
        return res
