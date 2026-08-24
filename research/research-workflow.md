# Research Workflow

## Goal
Autonomously research a topic across multiple sources, synthesize findings into a coherent, well-cited report, and surface conflicting information rather than silently resolving it.

## Architecture
An agentic loop plans sub-questions, searches/fetches sources via tool calling, evaluates source quality, and iteratively builds a synthesis document. This is a bounded agentic workflow - capped iterations, capped sources per sub-question.

- **Planner**: decomposes the research question into sub-questions
- **Search Tool**: web search API
- **Fetch Tool**: retrieves full page content
- **Evaluator**: scores source credibility/relevance
- **Synthesizer**: builds the final cited report
- **Orchestrator**: bounds iterations and manages the agent loop

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Research question] --> B[Planner: decompose into sub-questions]
    B --> C{More sub-questions?}
    C -- Yes --> D[Search tool: query sub-question]
    D --> E[Fetch top results]
    E --> F[Evaluate source relevance/credibility]
    F --> G[Extract relevant facts + citations]
    G --> C
    C -- No --> H[Synthesizer: merge findings]
    H --> I{Conflicting info found?}
    I -- Yes --> J[Present both views with sources]
    I -- No --> K[Write cited report]
    J --> K
    K --> L[Return final report]
```

## Step-by-Step Process
1. Decompose the research question into 3-7 concrete sub-questions.
2. For each sub-question, call the search tool and retrieve candidate sources.
3. Fetch full content for the most promising results (capped at N per sub-question).
4. Evaluate each source for credibility (domain reputation, recency, primary vs. secondary source) and relevance.
5. Extract specific, attributable facts from each source - never merge facts without keeping their source link.
6. Repeat until all sub-questions are covered or the iteration cap is reached.
7. Synthesize findings into a report, explicitly flagging any contradictions between sources rather than silently picking one.
8. Return the report with inline citations linked to original sources.

## Required APIs
- Web search API
- Web page fetch/scraping capability
- LLM completion API with tool-calling support
- Optional: academic/specialized search APIs (PubMed, arXiv) for domain-specific research

## Input
```json
{
  "question": "What are the current approaches to reducing hallucination in retrieval-augmented LLM systems?",
  "max_sources": 15,
  "max_iterations": 8
}
```

## Output
```json
{
  "report": "Three main approaches have emerged: (1) citation-grounded generation... (2) self-consistency checking... (3) reranking with cross-encoders...",
  "sources": [
    {"title": "...", "url": "...", "used_for": "citation-grounded generation"}
  ],
  "conflicts_noted": ["Source A and Source C disagree on the effectiveness of self-consistency at scale."]
}
```

## Example
**Question:** "What's the current state of EV battery recycling regulation in the EU?"
**Behavior:** The agent searches for "EU battery regulation 2026," fetches the official regulation text and two analyst summaries, notes the effective date, and flags where an older secondary source appears outdated versus the primary regulatory text.

## Error Handling
- **Search returns no relevant results**: report the sub-question as unanswered rather than fabricating a source.
- **Source fetch fails (paywall/404)**: skip and note in the report that a source was inaccessible.
- **Iteration cap reached before completion**: return a partial report clearly marked as incomplete, listing unresolved sub-questions.
- **Low-credibility source only available**: include it but explicitly flag credibility concerns rather than presenting it as authoritative.

## Possible Improvements
- Add a dedicated fact-verification pass that cross-checks extracted claims against a second independent source before final synthesis.
- Cache source evaluations to avoid re-fetching for related future queries.
- Support user-in-the-loop checkpoints where the sub-question plan is shown before execution for approval.
- Add domain-specific search routing (e.g., legal questions -> legal databases) rather than general web search only.
