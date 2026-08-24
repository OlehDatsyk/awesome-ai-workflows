# Email Assistant

## Goal
Triage incoming email, draft context-aware replies, and perform actions (schedule, label, forward) via function calling - while keeping all send actions gated behind explicit user approval.

## Architecture
Incoming emails are classified by intent, relevant context is retrieved (thread history, CRM data), a draft reply is generated with function-calling access to calendar/CRM tools, and the draft is surfaced to the user for approval before sending.

- **Intent Classifier**: categorizes email (urgent, FYI, action-needed, spam)
- **Context Retriever**: pulls thread history and related records
- **Draft Generator**: LLM with function-calling tools (calendar, CRM lookup)
- **Approval Gate**: human review before send
- **Send Connector**: email provider API (only invoked post-approval)

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[New email arrives] --> B[Classify intent/priority]
    B --> C{Requires action?}
    C -- No --> D[Label + archive]
    C -- Yes --> E[Retrieve thread history + related records]
    E --> F[Generate draft reply]
    F --> G{Needs external data?}
    G -- Yes --> H[Function call: calendar/CRM lookup]
    H --> F
    G -- No --> I[Present draft to user]
    I --> J{User approves?}
    J -- Yes --> K[Send via email API]
    J -- No --> L[User edits or discards]
```

## Step-by-Step Process
1. Classify the incoming email's intent and priority (urgent, informational, action-needed, spam/promotional).
2. For low-priority/no-action emails, apply labels and route to the appropriate folder automatically.
3. For action-needed emails, retrieve thread history and any related CRM/calendar context.
4. Generate a draft reply, using function calling to look up calendar availability or CRM records as needed (e.g., "check open slots next week" before proposing a meeting time).
5. Present the draft to the user with the reasoning/context used to generate it.
6. Gate sending behind explicit user approval - the assistant never sends autonomously.
7. On approval, send via the email provider API; on edit, incorporate feedback and update the draft; on discard, log for future prompt improvement.

## Required APIs
- Email provider API (Gmail API, Microsoft Graph)
- Calendar API for availability lookups
- CRM API for customer/contact context
- LLM completion API with function calling

## Input
```json
{
  "email_id": "msg_9931",
  "thread_id": "thr_221",
  "from": "client@example.com",
  "subject": "Re: Contract renewal",
  "body": "Can we push the renewal call to next week? What times work?"
}
```

## Output
```json
{
  "classification": "action-needed",
  "draft_reply": "Happy to push it - I have openings Tuesday 2pm or Wednesday 10am next week, either work for you?",
  "tool_calls_used": ["calendar.get_availability"],
  "requires_approval": true
}
```

## Example
**Email:** "Can you send me the latest invoice?"
**Behavior:** The assistant calls a CRM/billing tool to fetch the correct invoice reference, drafts a reply referencing it, but does **not** attach or send financial documents without explicit user approval given the sensitivity of the action.

## Error Handling
- **Ambiguous intent**: default to flagging for human triage rather than guessing and auto-filing incorrectly.
- **Tool call failure (calendar/CRM unavailable)**: generate the draft without that data, clearly noting "couldn't check calendar - please confirm availability" rather than fabricating times.
- **Send API failure after approval**: retry with backoff; notify the user immediately if the send ultimately fails so they aren't left assuming it went out.
- **Suspected phishing/spoofing**: flag rather than draft a reply, and never auto-execute any linked action from a suspicious email.

## Possible Improvements
- Learn per-user tone/style from sent-mail history to make drafts require less editing over time.
- Add a "batch triage" mode summarizing all action-needed emails from a time window in one view.
- Support multi-turn clarification with the user before drafting when intent is ambiguous, instead of guessing.
- Add unsubscribe/spam-pattern learning to continuously reduce noise reaching the user.
