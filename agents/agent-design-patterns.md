# Agent Design Patterns

## Goal
Document the core patterns for building safe, reliable agentic AI systems - where the model has autonomy over which steps to take - as a reference for any workflow in this repo that requires agentic behavior (research, travel planning, complex automation).

## Architecture
This document is a pattern reference rather than a single pipeline. It covers the ReAct loop, planner/executor separation, and multi-agent supervisor patterns, along with the guardrails required to run them safely in production.

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Task received] --> B[Planner: decompose into steps]
    B --> C[Executor: attempt next step]
    C --> D{Tool call needed?}
    D -- Yes --> E[Call tool within allowlist]
    E --> F[Observe result]
    D -- No --> F
    F --> G{Task complete?}
    G -- No --> H{Iteration/time/cost cap reached?}
    H -- No --> C
    H -- Yes --> I[Return partial result + status]
    G -- Yes --> J[Return final result]
```

## Step-by-Step Process (ReAct-style single agent)
1. Receive the task and an explicit definition of "done" (a success condition, not just "keep going until it feels finished").
2. Reason about the next action needed to make progress toward the goal.
3. If a tool is needed, select from an explicit allowlist of available tools - never allow the agent to invent or access tools outside this list.
4. Execute the tool call, capturing structured results.
5. Observe the result and update the agent's working state/scratchpad.
6. Re-evaluate whether the success condition is met.
7. If not met, repeat from step 2, checked against hard caps on iteration count, wall-clock time, and cumulative cost.
8. On success or cap exhaustion, return a result - always distinguishing "task completed" from "stopped due to limits" so downstream systems/users aren't misled about completeness.

## Multi-Agent Supervisor Pattern
For complex tasks spanning multiple domains, a single agent with a large, general toolset is typically less reliable than a **supervisor agent** delegating to **specialist sub-agents**, each scoped to a narrow toolset and domain:

```mermaid
flowchart TD
    A[Task] --> B[Supervisor agent: decompose + route]
    B --> C[Research sub-agent: web search tools only]
    B --> D[Data sub-agent: SQL/analytics tools only]
    B --> E[Writing sub-agent: no tools, synthesis only]
    C --> F[Supervisor: merge sub-agent outputs]
    D --> F
    E --> F
    F --> G[Final result]
```

This pattern improves reliability because each sub-agent's tool surface and context is minimal and focused, reducing the chance of tool misuse or context confusion, and failures are isolated to a specific sub-agent rather than corrupting the whole task state.

## Required APIs
- LLM completion API with tool/function calling
- Tool execution sandbox with per-tool permission scoping
- Task/state store for multi-step agent working memory
- Logging/tracing system for full action audit trails

## Input
```json
{
  "task": "Compile a competitive analysis of 3 named competitors' pricing pages",
  "success_condition": "pricing tiers and prices captured for all 3 competitors",
  "max_iterations": 12,
  "allowed_tools": ["web_search", "web_fetch"]
}
```

## Output
```json
{
  "status": "completed",
  "iterations_used": 7,
  "result": {"competitor_a": {"tiers": ["Starter $29", "Pro $79"]}, "...": "..."},
  "trace": ["searched 'competitor_a pricing'", "fetched pricing page", "extracted 2 tiers", "..."]
}
```

## Example
**Task:** "Book the cheapest flight to Chicago next week."
**Behavior:** A safe agent design explicitly excludes the actual booking/payment tool from the allowlist for this kind of task - the agent researches and recommends options, then a human explicitly confirms and executes the booking through a separate, permissioned step. Irreversible/financial actions are never left to full agent autonomy.

## Error Handling
- **Infinite loop risk (agent repeats the same failing action)**: detect repeated identical tool calls with no state change and force-terminate with a clear failure status rather than burning the full iteration budget.
- **Tool call outside allowlist attempted**: reject at the execution layer regardless of the model's reasoning, and log the attempt for prompt/guardrail review.
- **Sub-agent failure in multi-agent pattern**: supervisor should handle a failed sub-agent gracefully - retry, substitute, or report partial results - rather than failing the entire task.
- **Cost cap reached mid-task**: return partial results with explicit status, never silently truncate without flagging incompleteness.

## Possible Improvements
- Add a dedicated "critic" agent that reviews the supervisor's final merged output against the original success condition before returning it.
- Persist agent traces for replay/debugging and for building evaluation datasets from real production runs.
- Add dynamic tool allowlisting based on task classification, rather than a single static allowlist for all tasks.
- Introduce cost-aware planning where the agent is given a budget and asked to plan within it explicitly, rather than optimizing for correctness alone.
