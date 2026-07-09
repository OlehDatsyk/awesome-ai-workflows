# Task Manager

## Goal
Let users create, update, prioritize, and query tasks through natural language, maintaining persistent task state and reminders, with all task-list mutations executed through explicit function calls.

## Architecture
Natural-language requests are parsed into structured task operations via function calling against a task store. A separate scheduler process handles reminders/recurring tasks independent of the conversational flow.

- **Intent Parser**: determines create/update/complete/query/delete operation
- **Task Store**: persistent database of tasks (status, due date, priority, tags)
- **Function Layer**: `create_task`, `update_task`, `complete_task`, `query_tasks`
- **Scheduler**: background process for reminders and recurring task generation
- **Memory**: user preferences (e.g., default reminder lead time)

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[User request] --> B[Parse intent: create/update/query/complete]
    B --> C{Operation type?}
    C -- Create --> D[Function call: create_task]
    C -- Update --> E[Function call: update_task]
    C -- Complete --> F[Function call: complete_task]
    C -- Query --> G[Function call: query_tasks]
    D --> H[Persist to task store]
    E --> H
    F --> H
    G --> I[Retrieve matching tasks]
    H --> J[Confirm action to user]
    I --> J
```

## Step-by-Step Process
1. Parse the natural-language request to determine the intended operation: create, update, complete, delete, or query.
2. For creation, extract structured fields: task title, due date (resolve relative dates like "next Friday" to an absolute date), priority, tags/project.
3. For updates/completion, resolve which existing task is being referenced — using fuzzy matching against the user's current task list, and asking for clarification if ambiguous.
4. Execute the operation via a scoped function call against the task store.
5. For queries ("what's due this week?"), retrieve and filter tasks, then present a concise, prioritized summary rather than a raw dump.
6. Confirm the action taken back to the user in plain language.
7. The scheduler independently monitors due dates and recurring task templates to generate reminders/new task instances, decoupled from the conversational request/response cycle.

## Required APIs
- Task/database store (Postgres, or integration with Todoist/Asana/Notion API)
- LLM completion API with function calling
- Date/time parsing library for relative date resolution
- Notification/reminder delivery channel (push, email, Slack)

## Input
```json
{
  "message": "Remind me to follow up with the vendor next Tuesday, high priority"
}
```

## Output
```json
{
  "operation": "create_task",
  "task": {
    "title": "Follow up with vendor",
    "due_date": "2026-07-14",
    "priority": "high",
    "status": "open"
  },
  "confirmation": "Created: 'Follow up with vendor', due Tuesday July 14, high priority."
}
```

## Example
**Request:** "Mark the report task as done."
**Behavior:** If multiple open tasks contain "report" in the title, the assistant lists the candidates and asks which one, rather than guessing and completing the wrong task.

## Error Handling
- **Ambiguous task reference**: present matching candidates for user selection rather than silently picking the most recent/likely match.
- **Invalid/past due date parsed**: flag the resolved date back to the user for confirmation ("did you mean July 14, 2026?") when parsing is uncertain.
- **Task store write failure**: do not confirm success to the user until the write is verified; retry with backoff and report failure explicitly if it persists.
- **Duplicate task detection**: warn if a very similar open task already exists rather than silently creating a duplicate.

## Possible Improvements
- Add natural-language recurring task support ("every other Monday") with proper recurrence rule storage, not just one-off regeneration.
- Support task delegation/assignment in multi-user/team contexts with notification to the assignee.
- Add proactive prioritization suggestions based on due dates and stated goals.
- Integrate with the meeting summaries workflow to auto-create tasks from extracted action items.
