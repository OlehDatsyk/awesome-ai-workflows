# Meeting Summaries

## Goal
Convert raw meeting transcripts (from Zoom, Teams, Meet, or live recording) into structured, actionable summaries: key decisions, action items with owners, and open questions - without losing important nuance.

## Architecture
Audio is transcribed (or ingested as text if already transcribed), diarized by speaker, then passed through a multi-step summarization chain that separates factual summarization from action-item extraction to improve reliability.

- **Transcription Service**: speech-to-text with speaker diarization
- **Preprocessor**: cleans filler words, merges fragmented turns
- **Summarizer**: LLM chain (summary -> decisions -> action items)
- **Output Formatter**: structured JSON + human-readable doc
- **Delivery**: posts to Slack/email/task manager

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Meeting recording] --> B[Speech-to-text + diarization]
    B --> C[Clean transcript: remove filler, merge turns]
    C --> D[LLM step 1: generate narrative summary]
    D --> E[LLM step 2: extract decisions made]
    E --> F[LLM step 3: extract action items + owners]
    F --> G[Format as structured doc]
    G --> H[Deliver to Slack/email/task manager]
```

## Step-by-Step Process
1. Transcribe the meeting audio with speaker diarization (who said what).
2. Clean the transcript: remove filler words, merge fragmented sentences, tag speakers by name if known.
3. Generate a narrative summary of the meeting's overall content and purpose.
4. In a separate pass, extract explicit decisions that were made, quoting the relevant discussion briefly.
5. In a further pass, extract action items, inferring the responsible owner from context ("I'll handle the deploy" -> owner: speaker) and any stated deadlines.
6. Format the result as a structured document (summary, decisions, action items, open questions).
7. Deliver to the configured destination (Slack channel, email digest, or directly into a task manager via `automation/task-manager.md`).

## Required APIs
- Speech-to-text API with diarization (e.g., AssemblyAI, Whisper, Deepgram)
- LLM completion API (multi-step chain)
- Delivery integration APIs (Slack, Gmail, task manager)

## Input
```json
{
  "meeting_id": "mtg_7734",
  "transcript_url": "s3://transcripts/mtg_7734.json",
  "attendees": ["Alice", "Bob", "Chen"]
}
```

## Output
```json
{
  "summary": "The team reviewed Q3 launch readiness and agreed to delay the mobile rollout by two weeks.",
  "decisions": ["Delay mobile launch to account for QA backlog."],
  "action_items": [
    {"owner": "Bob", "task": "Update launch timeline doc", "due": "2026-07-14"},
    {"owner": "Chen", "task": "Notify marketing of delay", "due": "2026-07-10"}
  ],
  "open_questions": ["Do we need a revised budget for the extra two weeks of QA?"]
}
```

## Example
**Transcript excerpt:** "Bob: I'll get the timeline doc updated by end of week."
**Extraction:** Action item - owner: Bob, task: "Update launch timeline doc," due: end of week (resolved to a concrete date).

## Error Handling
- **Poor audio quality / low transcription confidence**: flag affected segments as "[inaudible]" rather than guessing content, and lower confidence on any action items derived near those segments.
- **Ambiguous ownership** ("someone should look into this"): list the action item with `owner: unassigned` rather than guessing, and flag for manual assignment.
- **Overlapping speech / diarization errors**: note reduced confidence in speaker attribution rather than presenting it as certain.
- **Delivery integration failure**: retry with backoff; fall back to emailing the summary directly if the primary channel is unavailable.

## Possible Improvements
- Track action items across meetings to detect recurring undone tasks.
- Auto-link decisions to relevant docs/tickets mentioned in discussion.
- Provide a "diff" view highlighting what changed from the previous meeting on the same topic.
- Allow attendees to correct/confirm extracted action items via a quick approval UI before delivery.
