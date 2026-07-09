# Document Analysis

## Goal
Extract structured insights, summaries, and answers to natural-language questions from long or complex documents (contracts, reports, policies) that exceed a single context window or require grounded, citable answers.

## Architecture
Documents are ingested, chunked, embedded, and indexed. User queries retrieve the most relevant chunks, which are injected into the prompt alongside a synthesis instruction. For structured extraction (e.g., key terms, dates), a separate function-calling pass extracts fields directly.

- **Ingestion Service**: parses uploaded files (docx, txt, html)
- **Chunker**: structure-aware splitting (headings, paragraphs)
- **Embedding Model**: converts chunks to vectors
- **Vector Store**: similarity search index
- **Synthesis Model**: generates grounded answers/summaries with citations

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Upload document] --> B[Parse & clean text]
    B --> C[Chunk by structure]
    C --> D[Generate embeddings]
    D --> E[Store in vector index]
    F[User query] --> G[Embed query]
    G --> H[Similarity search top-K chunks]
    E --> H
    H --> I[Rerank chunks]
    I --> J[Inject into prompt with citations]
    J --> K[Model generates grounded answer]
    K --> L[Return answer + source references]
```

## Step-by-Step Process
1. Parse the uploaded document into clean plain text, preserving section/heading metadata.
2. Chunk the text using structure-aware boundaries (headings, paragraphs) with slight overlap.
3. Generate embeddings for each chunk and store them with metadata (page, section, document ID).
4. On a user query, embed the query and run similarity search to retrieve top-K candidate chunks.
5. Rerank candidates for relevance.
6. Build a prompt containing the query and the selected chunks, each tagged with its source.
7. Generate the answer, instructing the model to cite chunk sources for every claim.
8. Return the answer with clickable source references.

## Required APIs
- Embedding API (e.g., text-embedding models)
- Vector database (Pinecone, Weaviate, pgvector, Chroma)
- LLM completion API for synthesis
- Document parsing library (unstructured.io, python-docx, etc.)

## Input
```json
{
  "document_id": "doc_4471",
  "query": "What is the termination notice period in this contract?"
}
```

## Output
```json
{
  "answer": "The contract requires 30 days' written notice for termination without cause, per Section 8.2.",
  "sources": [
    {"section": "8.2 Termination", "page": 4}
  ]
}
```

## Example
**Input document:** A 40-page vendor agreement.
**Query:** "What are the liability caps?"
**Result:** The system retrieves the "Limitation of Liability" section, synthesizes a concise answer, and cites the specific clause and page number.

## Error Handling
- **Unparseable document**: return a clear error identifying the unsupported format/corruption, and suggest re-upload as PDF/plain text.
- **No relevant chunks found**: respond that the document doesn't appear to contain an answer, rather than forcing a hallucinated response.
- **Embedding/index failure**: queue for retry; serve from cache if a prior index exists.
- **Query outside document scope**: explicitly state the document doesn't cover the topic.

## Possible Improvements
- Add hybrid search (vector + keyword) for documents with precise terminology (legal, medical).
- Support multi-document queries with cross-document citation.
- Add a confidence score to answers based on retrieval similarity scores.
- Cache frequent queries per document to reduce repeated retrieval cost.
