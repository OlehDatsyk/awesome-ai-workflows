# Customer Support

## Goal
Deflect common support tickets with accurate, grounded self-service answers while reliably escalating complex, sensitive, or low-confidence cases to a human agent — without ever fabricating policy or account details.

## Architecture
Incoming tickets are classified, matched against a knowledge base via RAG, and either answered directly or escalated. Account-specific actions (refunds, cancellations) go through function calling against internal systems with defined permission boundaries.

- **Ticket Classifier**: routes by category and urgency
- **Knowledge Base (RAG)**: product docs, policies, FAQs
- **Account Tool Layer**: function calls to order/account systems (read-heavy, write-limited)
- **Escalation Router**: hands off to human agents with full context
- **Confidence Scorer**: gates auto-response vs. escalation

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Support ticket received] --> B[Classify category + urgency]
    B --> C{Sensitive/complex?}
    C -- Yes --> D[Escalate to human with context]
    C -- No --> E[Retrieve relevant KB articles]
    E --> F[Generate grounded answer]
    F --> G{Confidence above threshold?}
    G -- No --> D
    G -- Yes --> H{Requires account action?}
    H -- Yes --> I[Function call to account system]
    I --> J[Confirm action + respond]
    H -- No --> K[Send answer to customer]
```

## Step-by-Step Process
1. Classify the incoming ticket by category (billing, technical, account) and urgency.
2. Immediately escalate categories defined as always-human (e.g., legal threats, safety issues, high-value refund disputes).
3. For standard categories, retrieve relevant knowledge base articles via RAG.
4. Generate a grounded answer citing the specific KB article(s) used.
5. Score confidence based on retrieval relevance and answer certainty; below threshold, escalate rather than guess.
6. If the resolution requires an account action (e.g., processing a standard refund under policy limits), execute via a scoped function call with hard limits (e.g., refunds under $50 auto-approved, above that routed to human approval).
7. Send the response to the customer, or hand off to a human agent with full ticket context and the draft answer as a starting point.

## Required APIs
- LLM completion API with function calling
- Vector store + embedding API for the knowledge base
- Internal order/account management API (scoped, permissioned)
- Ticketing system API (Zendesk, Intercom, etc.)

## Input
```json
{
  "ticket_id": "tkt_55210",
  "customer_id": "cust_881",
  "message": "My order hasn't arrived and it's been 2 weeks. Can I get a refund?"
}
```

## Output
```json
{
  "category": "shipping/refund",
  "answer": "I'm sorry about the delay — since it's been over 10 business days past the estimated delivery date, you're eligible for a full refund under our shipping policy. I've processed a refund of $34.99 to your original payment method.",
  "kb_sources": ["Shipping Delay Policy"],
  "action_taken": "refund_processed",
  "escalated": false
}
```

## Example
**Ticket:** "I want to cancel my subscription and get a refund for the last 3 months, this is unacceptable."
**Behavior:** Multi-month retroactive refund exceeds auto-approval policy and the tone signals escalated frustration — the system drafts a proposed response but routes to a human agent with full context rather than auto-resolving.

## Error Handling
- **No relevant KB match**: escalate rather than generating an ungrounded guess; never present a policy that isn't verifiably in the knowledge base.
- **Account system unavailable**: inform the customer of a temporary delay rather than guessing account status, and queue for retry.
- **Ambiguous customer intent**: ask one targeted clarifying question before acting, especially before any account-modifying action.
- **Action exceeds auto-approval limits**: never execute; route to human approval with the proposed action pre-filled.

## Possible Improvements
- Continuously mine escalated tickets to identify KB gaps and auto-draft new articles for human review.
- Add sentiment tracking to prioritize queue order for genuinely upset customers even within auto-handled categories.
- Support proactive outreach (e.g., auto-notify customers of known outages before they file tickets).
- A/B test response phrasing against resolution/CSAT outcomes.
