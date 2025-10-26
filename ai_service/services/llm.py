import os

try:
    from llama_cpp import Llama  # type: ignore
except ImportError:
    Llama = None  # llama-cpp-python non installé (fallback mock)

class LocalLLM:
    _instance = None
    def __init__(self, model_path: str, ctx_tokens: int = 4096, n_threads: int | None = None):
        if n_threads is None:
            n_threads = int(os.getenv("OASIS_AI_THREADS", "4"))
        self.model_path = model_path
        # Mode mock si aucune lib ou si explicitement demandé
        mock_flag = os.getenv("OASIS_AI_LLM_MOCK", "0").lower() in ("1", "true", "yes")
        if Llama is None or mock_flag or not os.path.exists(model_path):
            self.llm = None
            self.mock = True
        else:
            self.llm = Llama(model_path=model_path, n_ctx=ctx_tokens, n_threads=n_threads, verbose=False)
            self.mock = False

    @classmethod
    def get(cls, model_path: str, ctx_tokens: int = 4096, n_threads: int | None = None):
        if cls._instance is None:
            cls._instance = LocalLLM(model_path, ctx_tokens, n_threads)
        return cls._instance

    def chat(self, system: str, user: str, **gen):
        if self.llm is None:
            preview = user.strip().splitlines()[0][:160]
            return f"[Mock LLM] {preview} — réponse simulée. Installez llama-cpp-python et un modèle GGUF pour obtenir une réponse réelle."
        messages = [{"role": "system", "content": system}, {"role": "user", "content": user}]
        out = self.llm.create_chat_completion(messages=messages, **gen)
        return out["choices"][0]["message"]["content"]
