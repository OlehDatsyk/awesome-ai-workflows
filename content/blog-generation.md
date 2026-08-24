# Blog Generation

## Goal
Produce publish-ready long-form blog content from a topic brief, maintaining a consistent voice/style, factual grounding, and SEO structure - via a prompt chain rather than a single generation pass.

## Architecture
A four-stage prompt chain: outline -> draft -> self-critique -> polish, with an optional research/fact-check step inserted before drafting for topics requiring current information.

- **Brief Intake**: topic, audience, tone, target length, keywords
- **Outliner**: generates a structured outline
- **Drafter**: expands outline into full prose section by section
- **Critic**: reviews draft against the brief and flags issues
- **Polisher**: applies final edits, SEO formatting, meta description

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Content brief] --> B{Needs current facts?}
    B -- Yes --> C[Research sub-workflow]
    B -- No --> D[Generate outline]
    C --> D
    D --> E[Draft each section]
    E --> F[Self-critique pass]
    F --> G{Meets quality bar?}
    G -- No --> E
    G -- Yes --> H[Polish: SEO title, meta, formatting]
    H --> I[Return publish-ready post]
```

## Step-by-Step Process
1. Intake the brief: topic, target audience, tone/voice guide, target word count, target keywords.
2. If the topic requires current facts, run the research sub-workflow (see `research/research-workflow.md`) to gather grounded source material.
3. Generate a structured outline (H2/H3 headings) mapped to the brief's key points.
4. Draft each section individually against the outline, keeping the voice/tone guide in context throughout.
5. Run a self-critique pass: check the draft against the original brief for tone match, factual claims needing citation, and structural coherence.
6. If the critique finds material issues, revise the affected sections (bounded to 2 revision loops).
7. Polish: generate SEO title options, meta description, and apply final formatting.
8. Return the final post with a changelog of what the critique pass caught and fixed.

## Required APIs
- LLM completion API (chained calls)
- Optional: web search API for fact-grounding on current-events topics
- Optional: SEO keyword data API

## Input
```json
{
  "topic": "How prompt caching reduces LLM API costs",
  "audience": "backend engineers",
  "tone": "technical but approachable",
  "target_words": 1200,
  "keywords": ["prompt caching", "LLM cost optimization"]
}
```

## Output
```json
{
  "title": "How Prompt Caching Cuts Your LLM API Bill",
  "meta_description": "A practical guide to prompt caching...",
  "body_markdown": "## Why prompt caching matters\n...",
  "word_count": 1240
}
```

## Example
**Brief:** "Explain RAG to a non-technical audience, 600 words, friendly tone."
**Behavior:** Outline avoids jargon-heavy headings, the drafter uses analogies instead of technical terms, and the critique pass specifically checks for accidental jargon leakage before polishing.

## Error Handling
- **Draft drifts from requested tone**: critique pass explicitly checks tone adherence and triggers a targeted revision, not a full rewrite.
- **Unverifiable factual claim**: flag the claim in the critique pass and either source it via the research sub-workflow or remove it rather than publishing unsupported claims.
- **Output significantly over/under target length**: trigger a length-adjustment pass rather than truncating mid-sentence.
- **Revision loop doesn't converge after cap**: return the best available draft with critique notes attached for human editing.

## Possible Improvements
- Maintain a brand style guide as a persistent system prompt component, refined over time from editor feedback.
- Add plagiarism/originality checking before publish.
- Auto-generate social media snippets and image prompts alongside the post.
- Track published-post performance and feed insights back into future briefs.
