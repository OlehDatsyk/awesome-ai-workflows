# Code Review

## Goal
Automatically review pull requests for bugs, security issues, style violations, and design concerns, producing actionable, prioritized feedback that augments (not replaces) human reviewers.

## Architecture
A CI-triggered service fetches the PR diff, chunks it by file, runs static analysis in parallel with an LLM-based semantic review, then merges findings into a single prioritized comment posted back to the PR.

- **CI Webhook**: triggers on PR open/update
- **Diff Fetcher**: pulls changed files + surrounding context
- **Static Analyzer**: linters/SAST tools (fast, deterministic checks)
- **LLM Reviewer**: semantic/logic/design review via prompt chaining
- **Merger**: deduplicates and prioritizes findings
- **PR Commenter**: posts results via VCS API

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[PR opened/updated] --> B[Fetch diff + file context]
    B --> C[Run static analysis: lint/SAST]
    B --> D[Chunk diff by file]
    D --> E[LLM step 1: summarize intent of change]
    E --> F[LLM step 2: identify bugs/security/design issues]
    F --> G[LLM step 3: prioritize + draft comments]
    C --> H[Merge static + LLM findings]
    G --> H
    H --> I[Post review comment to PR]
```

## Step-by-Step Process
1. Trigger on PR creation/update via CI webhook.
2. Fetch the diff along with enough surrounding file context for the model to reason about correctness (not just the changed lines).
3. Run fast deterministic static analysis (linters, security scanners) in parallel.
4. Prompt-chain step 1: ask the model to summarize the intent of the change in plain language.
5. Prompt-chain step 2: ask the model to identify concrete issues — bugs, security risks, missed edge cases, and design concerns — citing specific line numbers.
6. Prompt-chain step 3: prioritize issues (blocking / suggestion / nitpick) and draft concise, specific comments.
7. Merge LLM findings with static analysis output, deduplicating overlapping issues.
8. Post a single structured review comment to the PR with inline annotations where supported.

## Required APIs
- Version control API (GitHub/GitLab REST API) for diff fetching and comment posting
- LLM completion API (chained calls)
- Static analysis tools (ESLint, Semgrep, Bandit, etc.)

## Input
```json
{
  "repo": "org/payments-service",
  "pr_number": 482,
  "diff_url": "https://api.github.com/repos/org/payments-service/pulls/482/files"
}
```

## Output
```json
{
  "summary": "Adds retry logic to the payment webhook handler.",
  "findings": [
    {
      "severity": "blocking",
      "file": "webhook.py",
      "line": 47,
      "comment": "Retry loop has no max attempt cap — could loop indefinitely on persistent 500s."
    },
    {
      "severity": "suggestion",
      "file": "webhook.py",
      "line": 12,
      "comment": "Consider extracting the retry constant into config."
    }
  ]
}
```

## Example
**PR:** Adds a new `/refund` endpoint.
**Model finding:** Flags that the endpoint doesn't validate that `refund_amount <= original_charge_amount`, citing the specific line, and marks it "blocking" since it's a financial correctness issue.

## Error Handling
- **Diff too large for context window**: chunk by file and review incrementally, then produce a combined summary; flag if any file was skipped.
- **Static analyzer failure**: proceed with LLM review alone and note reduced coverage in the output.
- **API rate limits (VCS)**: queue and retry with backoff; never silently drop a review.
- **Low-confidence findings**: label as "worth double-checking" rather than stating as definite bugs.

## Possible Improvements
- Fine-tune severity thresholds per repository based on historical false-positive rates.
- Add a feedback loop where developers mark comments as helpful/unhelpful to improve prompts over time.
- Integrate test coverage diffs to flag untested new logic specifically.
- Support auto-suggested code fixes as inline diff suggestions, not just prose comments.
