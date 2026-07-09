# Chat Workflow

## Goal
Provide a low-latency, context-aware conversational AI experience that maintains coherent multi-turn dialogue, streams responses in real time, and gracefully manages long conversation history.

## Architecture
A stateless API layer sits in front of a session store. Each user turn is appended to session history, trimmed/summarized if needed, sent to the model with streaming enabled, and the response is streamed back to the client while being persisted asynchronously.

- **Client**: web/mobile UI rendering streamed tokens
- **API Gateway**: auth, rate limiting
- **Session Store**: Redis/Postgres for conversation history
- **Orchestrator**: builds the prompt (system + history + new turn), calls the model
- **Model Provider**: Claude/OpenAI/etc. via streaming API
- **Moderation Layer**: pre/post-generation content checks

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[User sends message] --> B[API Gateway: auth + rate limit]
    B --> C[Load session history from store]
    C --> D{History exceeds token budget?}
    D -- Yes --> E[Summarize older turns]
    D -- No --> F[Build prompt: system + history + message]
    E --> F
    F --> G[Call model with streaming]
    G --> H[Stream tokens to client]
    H --> I[Persist full response to session store]
    I --> J[Update running summary if needed]
```

## Step-by-Step Process
1. Authenticate the request and apply per-user rate limits.
2. Load the conversation session (history + any running summary) from the store.
3. Check token budget; if history is too long, summarize the oldest turns into a compact running summary and drop the raw turns.
4. Construct the final prompt: system instructions + running summary + recent raw turns + new user message.
5. Call the model with `stream=true`.
6. Forward tokens to the client via SSE/WebSocket as they arrive.
7. On stream completion, persist the full assistant turn to the session store.
8. Run async post-processing: moderation check, analytics logging, optional memory extraction.

## Required APIs
- LLM completion API with streaming support (e.g., Anthropic Messages API)
- Session/state store (Redis, DynamoDB, or Postgres)
- Optional: moderation/classification API for safety checks

## Input
```json
{
  "session_id": "sess_8891",
  "user_id": "u_2201",
  "message": "Can you summarize what we discussed about the Q3 roadmap?"
}
```

## Output
A streamed sequence of text chunks, reassembled client-side:
```json
{
  "session_id": "sess_8891",
  "role": "assistant",
  "content": "Sure — we agreed to prioritize the billing migration in Q3 and push the analytics dashboard to Q4...",
  "finish_reason": "stop"
}
```

## Example
**User:** "What did I ask you to remind me about?"
**System behavior:** Loads session history, finds a prior turn where the user said "remind me to email Sarah," includes it in context, and replies: "You asked me to remind you to email Sarah."

## Error Handling
- **Model timeout**: retry once with a shorter context window; if it fails again, return a graceful "I'm having trouble responding right now" message and log the incident.
- **Stream interruption**: buffer partial output; on reconnect, resume rendering from the last acknowledged chunk rather than restarting generation.
- **History corruption**: fall back to a fresh session with a system notice, rather than crashing.
- **Moderation flag**: halt streaming immediately and return a policy-compliant refusal message.

## Possible Improvements
- Add long-term memory extraction (see `rag/knowledge-base.md`) so preferences persist across sessions, not just within one.
- Use a smaller/cheaper model to generate the running summary, reserving the primary model for user-facing replies.
- Add speculative rendering (predict likely next user actions) to reduce perceived latency further.
- A/B test system prompt variants using the golden evaluation dataset before rollout.
