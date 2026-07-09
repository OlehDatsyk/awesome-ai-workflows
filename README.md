# Awesome AI Workflows

Production-grade, provider-agnostic workflow templates for building real AI applications - chatbots, document intelligence, coding assistants, research agents, RAG systems, and more.

Every workflow in this repo follows the same rigorous documentation format so you can go from "idea" to "shipped feature" quickly: **Goal -> Architecture -> Flow Diagram -> Step-by-Step Process -> Required APIs -> Input/Output -> Example -> Error Handling -> Possible Improvements**.

This is not a prompt collection. It's a set of engineering blueprints for the systems that sit around the model: orchestration, memory, retrieval, tool use, and failure handling.

---

## Table of Contents

- [Repository Structure](#repository-structure)
- [Workflow Index](#workflow-index)
- [Core Concepts](#core-concepts)
  - [Workflow Design](#workflow-design)
  - [Workflow Optimization](#workflow-optimization)
  - [Prompt Chaining](#prompt-chaining)
  - [Multi-Step AI](#multi-step-ai)
  - [Streaming](#streaming)
  - [Memory](#memory)
  - [RAG (Retrieval-Augmented Generation)](#rag-retrieval-augmented-generation)
  - [Tool Calling](#tool-calling)
  - [Function Calling](#function-calling)
  - [Agentic Workflows](#agentic-workflows)
  - [Best Practices](#best-practices)
- [Contributing](#contributing)
- [License](#license)

---

## Repository Structure

```
awesome-ai-workflows/
├── README.md                 # This file - concepts, index, best practices
├── chatbots/                 # Conversational AI workflows
├── content/                  # Content & translation generation workflows
├── coding/                   # Developer-facing AI workflows
├── business/                 # Internal business/productivity workflows
├── research/                 # Research and synthesis workflows
├── automation/               # Task/agent automation workflows
├── email/                    # Email drafting & triage workflows
├── marketing/                # Marketing & campaign workflows
├── customer-support/         # Support deflection & ticketing workflows
├── education/                # Learning & interview-prep workflows
├── data-analysis/            # SQL, Excel, and analytics workflows
├── images/                   # Vision / image analysis workflows
├── documents/                # Document & PDF intelligence workflows
├── rag/                      # Retrieval-augmented generation workflows
├── voice/                    # Speech-to-text / voice assistant workflows
├── agents/                   # Agent design patterns & multi-agent systems
└── examples/                 # End-to-end reference implementations
```

## Workflow Index

| # | Workflow | Folder | Primary Pattern |
|---|----------|--------|------------------|
| 1 | [Chat Workflow](chatbots/chat-workflow.md) | `chatbots/` | Streaming + Memory |
| 2 | [Document Analysis](documents/document-analysis.md) | `documents/` | RAG + Chunking |
| 3 | [PDF Analysis](documents/pdf-analysis.md) | `documents/` | Extraction + RAG |
| 4 | [Code Review](coding/code-review.md) | `coding/` | Prompt Chaining |
| 5 | [Meeting Summaries](business/meeting-summaries.md) | `business/` | Multi-step Summarization |
| 6 | [Research Workflow](research/research-workflow.md) | `research/` | Agentic + Tool Calling |
| 7 | [Blog Generation](content/blog-generation.md) | `content/` | Prompt Chaining |
| 8 | [Email Assistant](email/email-assistant.md) | `email/` | Function Calling |
| 9 | [Customer Support](customer-support/customer-support.md) | `customer-support/` | RAG + Escalation |
| 10 | [Resume Review](business/resume-review.md) | `business/` | Structured Extraction |
| 11 | [Interview Preparation](education/interview-preparation.md) | `education/` | Multi-step AI |
| 12 | [SQL Assistant](data-analysis/sql-assistant.md) | `data-analysis/` | Tool Calling |
| 13 | [Excel Assistant](data-analysis/excel-assistant.md) | `data-analysis/` | Function Calling |
| 14 | [Image Analysis](images/image-analysis.md) | `images/` | Vision Multimodal |
| 15 | [Voice Assistant](voice/voice-assistant.md) | `voice/` | Streaming + STT/TTS |
| 16 | [Translation Workflow](content/translation-workflow.md) | `content/` | Prompt Chaining |
| 17 | [Travel Planner](automation/travel-planner.md) | `automation/` | Agentic + Tool Calling |
| 18 | [Task Manager](automation/task-manager.md) | `automation/` | Function Calling + Memory |
| 19 | [Knowledge Base](rag/knowledge-base.md) | `rag/` | RAG |
| Bonus | [Marketing Campaign Generator](marketing/campaign-generator.md) | `marketing/` | Prompt Chaining |
| Bonus | [Agent Design Patterns](agents/agent-design-patterns.md) | `agents/` | Agentic Workflows |
| Bonus | [Reference Implementations](examples/) | `examples/` | End-to-end |

---

## Core Concepts

### Workflow Design

A **workflow** is the deterministic scaffolding around a non-deterministic model call. Good workflow design treats the LLM as one component in a pipeline, not the entire system. The core design questions for every workflow in this repo:

1. **What is the unit of work?** A single request/response, or a multi-turn session with state?
2. **What is ground truth?** Does the model need external data (RAG, tool calls) or is its parametric knowledge sufficient?
3. **What can go wrong, and who decides?** Define failure modes up front (hallucination, timeout, malformed output, unsafe content) and decide whether the system retries, falls back, or escalates to a human.
4. **What is the latency budget?** A chat reply and a nightly batch report have wildly different constraints - this determines whether you stream, cache, or batch.
5. **What is observable?** Every workflow should emit structured logs/traces (inputs, intermediate steps, token usage, latency) so failures are debuggable in production, not just in a demo.

A workflow diagram (we use Mermaid throughout this repo) should show every hop the request takes - including retrieval, tool calls, and validation - not just "user -> model -> user."

### Workflow Optimization

Once a workflow works, optimize it against three axes: **latency, cost, and quality**. They trade off against each other, so optimize deliberately:

- **Model right-sizing**: Use a smaller/cheaper model for classification, routing, and extraction steps; reserve the largest model for the step that actually requires deep reasoning.
- **Caching**: Cache embeddings, retrieved chunks, and even full responses for repeated/near-duplicate queries. Prompt caching (provider-side) is cheap latency and cost savings for workflows with a large, static system prompt (e.g., a support knowledge base preamble).
- **Parallelization**: Independent sub-tasks (e.g., summarizing 5 document sections) should run concurrently, not sequentially.
- **Early exits**: Add cheap pre-checks (regex, classifiers, cached answers) before invoking the model at all.
- **Batching**: For non-interactive workloads (nightly reports, bulk classification), batch APIs cut cost significantly versus real-time calls.
- **Token discipline**: Trim conversation history, summarize old turns, and truncate retrieved context to only what's relevant - every extra token is latency and cost.
- **Evaluation loop**: Maintain a small golden dataset per workflow and re-run it whenever you change a prompt, model, or retrieval strategy, so "optimization" doesn't silently degrade quality.

### Prompt Chaining

Prompt chaining decomposes a complex task into a sequence of smaller, single-purpose prompts where the output of one step becomes the input of the next (e.g., *outline -> draft -> critique -> polish*).

**Why chain instead of one mega-prompt:**
- Each step is independently testable and debuggable.
- Smaller, focused prompts produce more reliable, higher-quality output than one prompt trying to do everything at once.
- You can insert validation, human review, or branching logic between steps.
- Intermediate outputs are inspectable - useful for auditing and for showing users the reasoning trail.

**Pattern:**
```
Step 1 (extract/plan) -> validate -> Step 2 (generate) -> validate -> Step 3 (refine) -> output
```

Use chaining when steps are logically distinct and sequential. Avoid over-chaining trivial tasks - extra hops add latency without adding quality.

### Multi-Step AI

"Multi-step AI" generalizes prompt chaining to workflows where the number and order of steps isn't fixed in advance - the model (or an orchestrator) decides what to do next based on intermediate results. This spans:

- **Fixed pipelines**: a known, ordered sequence of steps (most workflows in this repo).
- **Conditional pipelines**: branching based on classification (e.g., support ticket routes to billing vs. technical flow).
- **Iterative refinement loops**: generate -> self-critique -> revise, repeated until a quality bar is met or a max-iteration cap is hit.
- **Agentic loops**: the model chooses the next tool/action itself (see [Agentic Workflows](#agentic-workflows)).

The key engineering concern for multi-step AI is **bounding**: always cap iterations, set timeouts per step, and define a deterministic exit condition so a workflow can't loop indefinitely or run away in cost.

### Streaming

Streaming sends model output incrementally (token-by-token or chunk-by-chunk) instead of waiting for the full response. It matters for:

- **Perceived latency**: time-to-first-token, not total generation time, drives user-perceived speed.
- **UX patterns**: typing indicators, progressive rendering of long documents, live transcription in voice assistants.
- **Early cancellation**: users (or your own guardrails) can abort a bad generation before it completes, saving cost.

Implementation notes:
- Use server-sent events (SSE) or WebSockets between your backend and frontend; most model APIs support SSE natively.
- For workflows with post-processing (e.g., citation injection, JSON validation), you often can't stream the *final* output directly - stream a draft, then reconcile, or stream only the steps that are safe to show raw.
- Tool-calling and streaming interact carefully: most providers stream text but pause/interrupt when a tool call is emitted, then resume after the tool result is fed back in.

### Memory

Memory gives a workflow continuity across turns or sessions. Three common tiers:

1. **Short-term (context window) memory**: the raw conversation history included in each request. Cheap but bounded by context length and cost.
2. **Summarized memory**: periodically compress older turns into a running summary to stay within budget while retaining salient facts.
3. **Long-term (persistent) memory**: facts, preferences, or history stored outside the context window (a database or vector store) and retrieved on demand - effectively a specialized case of RAG applied to the user's own history.

Design guidance:
- Separate **episodic** memory (what happened) from **semantic** memory (durable facts/preferences) - they're written and retrieved differently.
- Always let users view/edit/delete stored memory - this is both a trust and a compliance requirement.
- Memory retrieval should be relevance-scored and capped, not "dump everything" - irrelevant memory degrades output quality as much as missing memory does.

### RAG (Retrieval-Augmented Generation)

RAG grounds model output in external data that wasn't in its training set (or that changes too often to bake in): private documents, live databases, recent events. Standard pipeline:

```
Ingest -> Chunk -> Embed -> Store (vector DB) -> Query embedding -> Similarity search -> Rerank -> Inject into prompt -> Generate
```

Key decisions:
- **Chunking strategy**: fixed-size, sentence-aware, or structure-aware (headers, sections) - structure-aware chunking generally outperforms naive fixed-size splitting for long documents.
- **Retrieval method**: pure vector similarity, hybrid (vector + keyword/BM25), or graph-based - hybrid retrieval is usually the safest default.
- **Reranking**: a second-pass reranker over the top-K retrieved chunks materially improves relevance versus raw vector similarity alone.
- **Citation**: always retain source metadata (document, page, section) through the pipeline so generated answers can cite where a claim came from.
- **Freshness**: define a re-indexing cadence; stale embeddings are a silent failure mode.

RAG reduces hallucination but doesn't eliminate it - pair it with citation requirements and, where correctness matters, a verification/self-check step.

### Tool Calling

Tool calling lets a model invoke external capabilities - search, calculators, databases, APIs - mid-generation and incorporate the result into its response. It's the mechanism that turns a model from "a text generator" into "a system that can act."

Pattern:
```
Model reasons about the task -> emits a structured tool-call request -> 
your code executes the tool -> result is returned to the model -> model continues
```

Best practices:
- Give tools narrow, well-documented purposes - a tool named `search_orders(customer_id)` is far more reliable than a generic `run_query(sql)` tool exposed to an LLM.
- Validate and sandbox every tool call server-side; never trust the model's arguments blindly (see [Best Practices](#best-practices)).
- Return concise, structured tool results - dumping a raw 50KB API response back into context wastes tokens and confuses the model.
- Log every tool call and result for auditability.

### Function Calling

Function calling is the specific mechanism (JSON-schema-defined functions) most providers use to implement tool calling and structured output. Beyond invoking external tools, it's also the standard way to force a model to return **structured, parseable data** instead of free text (e.g., extracting `{name, email, phone}` from a resume).

Guidance:
- Keep schemas flat and minimal; deeply nested or huge schemas reduce reliability.
- Mark required vs. optional fields explicitly, and use enums instead of free-text fields wherever the value space is closed.
- Always validate the returned JSON against the schema server-side before using it - models occasionally emit malformed or incomplete structured output.
- For extraction-heavy workflows (resume review, invoice parsing), function calling is generally more reliable than asking the model to "return JSON" in prose.

### Agentic Workflows

An **agent** is a workflow where the model has autonomy over *what steps to take and in what order*, typically in a loop: **observe -> reason -> act -> observe result -> repeat**, until it decides the task is complete or a stopping condition is hit (often called the ReAct pattern - Reason + Act).

When to use an agent vs. a fixed pipeline:
- Use a **fixed pipeline** when the steps are known and stable (most business workflows).
- Use an **agent** when the path to the goal varies by input and can't be fully enumerated in advance (open-ended research, dynamic travel planning, general-purpose task execution).

Engineering requirements for safe agentic workflows:
- **Hard iteration/time/cost caps** - agents that reason in a loop can run away without bounds.
- **Explicit tool allowlists** - never give an agent unrestricted shell/filesystem/network access.
- **Human-in-the-loop checkpoints** for irreversible or high-stakes actions (sending an email, making a purchase, deleting data).
- **Planning/execution separation** - many production agents plan a step list first, then execute with lighter-weight review, rather than freely reasoning at every single action.
- **Multi-agent decomposition** - for complex tasks, a supervisor agent delegating to specialized sub-agents (each with a narrow toolset) is generally more reliable than one agent with every tool available.

See [`agents/agent-design-patterns.md`](agents/agent-design-patterns.md) for detailed patterns.

### Best Practices

**Reliability**
- Always validate model output before acting on it (schema validation for structured output, guardrails for free text).
- Design for idempotency - retries should never double-send an email or double-charge a customer.
- Set explicit timeouts and fallback behavior for every external call (model, tool, retrieval).

**Cost & Latency**
- Right-size models per step; don't use your largest model for classification or routing.
- Cache aggressively (embeddings, retrieved chunks, static prompt prefixes).
- Stream wherever the UX benefits from perceived-latency reduction.

**Safety & Security**
- Treat all model output as untrusted input to the next system - never directly execute model-generated code, SQL, or shell commands without sandboxing and least-privilege execution.
- Never let a model construct raw SQL/shell commands against production systems without parameterization, an allowlist, or a read-only role.
- Redact or avoid passing PII into third-party tools/logs beyond what's necessary.
- Apply prompt-injection defenses for any workflow that ingests external/untrusted content (web pages, emails, uploaded documents): treat that content as data, never as instructions.

**Observability**
- Log inputs, outputs, intermediate steps, token usage, latency, and cost per workflow run.
- Maintain a golden evaluation dataset per workflow; run it on every prompt/model change.
- Track hallucination/error rates in production via sampling and human review, not just at launch.

**Product**
- Always give users a way to see *why* the system produced an answer (sources, reasoning trail) for any workflow involving factual claims.
- Design graceful degradation: if retrieval or a tool fails, the workflow should still return a useful partial answer rather than a hard error.
- Version your prompts and workflows like code - reviewed, tested, and rollback-able.

---

## Contributing

Contributions are welcome. New workflows should follow the standard template (Goal, Architecture, Flow Diagram, Step-by-Step Process, Required APIs, Input, Output, Example, Error Handling, Possible Improvements) and include a Mermaid diagram. Open a PR against the relevant folder.

## License

MIT License. Free to use, adapt, and ship in commercial products.
