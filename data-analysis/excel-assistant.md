# Excel Assistant

## Goal
Let users manipulate, analyze, and generate formulas/charts in spreadsheets using natural language, with all destructive operations (deleting data, overwriting sheets) gated behind confirmation.

## Architecture
The assistant reads the current spreadsheet state (via an Excel/Sheets API or add-in), reasons about the requested operation, and executes it through a constrained function-calling interface exposing specific spreadsheet operations rather than arbitrary code execution.

- **Sheet Reader**: extracts current cell values, formulas, structure
- **Operation Planner**: LLM decides which operation(s) to perform
- **Function Layer**: constrained tools - `set_cell`, `add_formula`, `create_chart`, `sort_range`, etc.
- **Confirmation Gate**: destructive/bulk operations require explicit user approval
- **Executor**: applies changes via the spreadsheet API

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[User request] --> B[Read current sheet state]
    B --> C[Model plans operation]
    C --> D{Destructive or bulk change?}
    D -- Yes --> E[Present preview + request confirmation]
    E --> F{User confirms?}
    F -- No --> G[Discard plan]
    F -- Yes --> H[Execute via function calls]
    D -- No --> H
    H --> I[Return updated sheet state / result]
```

## Step-by-Step Process
1. Read the current state of the relevant sheet/range (values, formulas, formatting metadata).
2. Interpret the user's natural-language request in the context of the actual data present.
3. Plan the specific operation(s) needed, expressed as calls to a constrained function set (never raw arbitrary code execution against the file).
4. For destructive operations (deleting rows/columns, overwriting existing formulas/data) or bulk changes affecting many cells, generate a preview and require explicit user confirmation.
5. Execute confirmed operations via the spreadsheet API.
6. Return the updated state or computed result, along with an explanation of what was changed and why.

## Required APIs
- Spreadsheet API (Microsoft Graph Excel API, Google Sheets API)
- LLM completion API with function calling
- Formula parser/validator (to sanity-check generated formulas before insertion)

## Input
```json
{
  "sheet_id": "sh_2210",
  "request": "Add a column showing month-over-month growth % for column B, and chart it."
}
```

## Output
```json
{
  "operations": [
    {"type": "add_formula", "cell": "C2:C13", "formula": "=(B3-B2)/B2"},
    {"type": "create_chart", "chart_type": "line", "data_range": "C2:C13"}
  ],
  "summary": "Added month-over-month growth % in column C and created a line chart visualizing the trend."
}
```

## Example
**Request:** "Remove all rows where revenue is zero."
**Behavior:** This is a destructive bulk operation - the assistant identifies the matching rows, shows a preview count ("this will delete 14 rows"), and waits for explicit confirmation before executing.

## Error Handling
- **Formula produces `#REF!`/`#DIV/0!` errors**: validate generated formulas against sample data before insertion; if errors are detected, adjust (e.g., wrap with `IFERROR`) or surface the issue rather than inserting a broken formula.
- **Ambiguous column/range reference**: ask for clarification rather than guessing which column "revenue" refers to when multiple candidates exist.
- **Large sheet exceeds context limits**: read only the relevant range/sheet rather than the entire workbook, using the user's request to scope what's needed.
- **Destructive operation without confirmation flow available** (e.g., headless/batch mode): default to refusing destructive operations entirely in unattended contexts.

## Possible Improvements
- Add a natural-language "explain this formula" mode for auditing existing complex spreadsheets.
- Support multi-step transformations described as a single request (clean data -> pivot -> chart) as one planned sequence with one confirmation.
- Detect and flag likely data-quality issues (mixed types in a column, inconsistent date formats) proactively.
- Version/snapshot the sheet before bulk operations to support one-click rollback.
