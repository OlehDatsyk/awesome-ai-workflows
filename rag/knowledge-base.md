# Knowledge Base

## Goal
Provide a persistent, continuously updated knowledge base that grounds AI responses in an organization's own content (docs, wikis, tickets, policies), supporting accurate, citable answers at scale — the general-purpose RAG foundation underlying several other workflows in this repo.

## Architecture
A full RAG lifecycle: ingestion pipeline keeps the index fresh as source content changes, a hybrid retrieval layer combines vector and keyword search, and a reranking + synthesis layer produces grounded, cited answers.

- **Connectors**: pull content from source systems (Confluence, Notion, Google Drive, Zendesk, internal wikis)
- **Ingestion Pipeline**: parse, chunk, embed, index — triggered on content change (webhook or scheduled sync)
- **Hybrid Retriever**: vector similarity + keyword (BM25) search
- **Reranker**: cross-encoder reranking of top candidates
- **Synthesizer**: generates grounded, cited answers
- **Feedback Loop**: captures thumbs up/down to identify knowledge gaps

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Source systems: wiki/docs/tickets] --> B[Connector sync: on change or scheduled]
    B --> C[Parse + chunk content]
    C --> D[Generate embeddings]
    D --> E[Update vector index + keyword index]
    F[User query] --> G[Hybrid retrieval: vector + keyword]
    E --> G
    G --> H[Rerank top candidates]
    H --> I[Synthesize grounded answer with citations]
    I --> J[Return answer to user]
    J --> K[Capture feedback: helpful/not helpful]
    K --> L[Flag low-performing queries for content gap review]
```

## Step-by-Step Process
1. Connect to source systems via API/webhook and detect new or changed content.
2. Parse content into clean text, preserving structural metadata (title, section, source URL, last-updated date).
3. Chunk content using structure-aware splitting and generate embeddings for each chunk.
4. Update both the vector index and a keyword (BM25) index to support hybrid retrieval.
5. On a user query, run hybrid retrieval to get a candidate set, then rerank with a cross-encoder for relevance.
6. Inject the top reranked chunks into the synthesis prompt, each tagged with source metadata.
7. Generate an answer that cites specific sources, and explicitly state when the knowledge base doesn't contain a confident answer.
8. Capture user feedback on answer usefulness; route consistently low-rated query patterns to a content-gap review queue for the knowledge base owners.

## Required APIs
- Source system connector APIs (Confluence, Notion, Google Drive, Zendesk, etc.)
- Embedding API + vector database
- Keyword search engine (Elasticsearch/OpenSearch) for hybrid retrieval
- Reranking model API (cross-encoder)
- LLM completion API for synthesis

## Input
```json
{
  "query": "What's our policy on remote work equipment stipends?",
  "workspace": "hr-knowledge-base"
}
```

## Output
```json
{
  "answer": "Employees are eligible for a $500 annual equipment stipend for remote work setup, per the Remote Work Policy (updated March 2026).",
  "sources": [
    {"title": "Remote Work Policy", "url": "https://wiki.internal/remote-work-policy", "last_updated": "2026-03-02"}
  ],
  "confidence": "high"
}
```

## Example
**Query:** "What's the current on-call rotation schedule?"
**Behavior:** If the indexed content is stale (last synced 3 weeks ago) but the source doc has since changed, the system surfaces the last-known answer along with its `last_updated` metadata so the user can judge freshness, and flags the content for priority re-sync.

## Error Handling
- **No confident match in the knowledge base**: explicitly state the answer isn't available rather than generating a plausible-sounding but ungrounded response.
- **Conflicting information across sources** (e.g., two docs with different policy numbers): surface both with their respective sources and dates rather than silently picking one.
- **Connector sync failure**: alert knowledge base owners and continue serving from the last successful index rather than failing queries entirely.
- **Stale content served as current**: always include `last_updated` metadata so staleness is visible to the end user, not hidden.

## Possible Improvements
- Auto-detect and flag contradictory documents within the source systems for owner cleanup.
- Add access-control-aware retrieval so answers only draw from content the querying user is authorized to see.
- Support multi-turn follow-up queries that maintain retrieval context from the prior turn.
- Build a content-gap dashboard surfacing the most common unanswered/low-confidence query patterns.
