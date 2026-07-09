"""
Reference implementation: RAG Query Pipeline
See: rag/knowledge-base.md, documents/document-analysis.md

Demonstrates:
- Chunking
- Embedding + naive in-memory vector search (swap for a real vector DB in production)
- Grounded, cited synthesis
"""

import anthropic
import numpy as np

client = anthropic.Anthropic()
MODEL = "claude-sonnet-5"


def chunk_text(text: str, chunk_size: int = 500, overlap: int = 50) -> list[str]:
    words = text.split()
    chunks = []
    start = 0
    while start < len(words):
        end = start + chunk_size
        chunks.append(" ".join(words[start:end]))
        start = end - overlap
    return chunks


def embed(texts: list[str]) -> np.ndarray:
    """Placeholder embedding call — replace with your embedding provider."""
    # In production: call an embeddings API (e.g., Voyage AI, OpenAI, Cohere).
    raise NotImplementedError("Wire this up to your embedding provider of choice.")


def cosine_sim(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    a_norm = a / np.linalg.norm(a, axis=1, keepdims=True)
    b_norm = b / np.linalg.norm(b)
    return a_norm @ b_norm


def retrieve(query: str, chunks: list[str], chunk_embeddings: np.ndarray, top_k: int = 5) -> list[str]:
    query_embedding = embed([query])[0]
    scores = cosine_sim(chunk_embeddings, query_embedding)
    top_indices = np.argsort(scores)[::-1][:top_k]
    return [chunks[i] for i in top_indices]


def answer_with_citations(query: str, retrieved_chunks: list[str]) -> str:
    context = "\n\n".join(f"[Source {i+1}]\n{chunk}" for i, chunk in enumerate(retrieved_chunks))
    system = (
        "Answer the user's question using ONLY the provided sources. "
        "Cite sources as [Source N]. If the sources don't contain the answer, say so explicitly."
    )
    response = client.messages.create(
        model=MODEL,
        max_tokens=1024,
        system=system,
        messages=[{"role": "user", "content": f"Sources:\n{context}\n\nQuestion: {query}"}],
    )
    return response.content[0].text


if __name__ == "__main__":
    document = "... your long document text here ..."
    chunks = chunk_text(document)
    # chunk_embeddings = embed(chunks)  # requires an embedding provider
    # top_chunks = retrieve("What is the termination clause?", chunks, chunk_embeddings)
    # print(answer_with_citations("What is the termination clause?", top_chunks))
    print(f"Chunked document into {len(chunks)} chunks. Wire up an embedding provider to run retrieval.")
