# SQL Assistant

## Goal
Translate natural-language questions into safe, correct SQL queries against a known schema, execute them in a read-only sandboxed environment, and explain results in plain language.

## Architecture
The schema is provided as context (or retrieved via RAG for large schemas). The model generates SQL via function calling, which is validated against an allowlist (read-only, no DDL/DML) before execution against a read replica.

- **Schema Provider**: exposes table/column metadata (possibly RAG-retrieved for large schemas)
- **Query Generator**: LLM function-calls a `run_sql` tool with generated SQL
- **Validator**: parses and enforces read-only, allowlisted-table constraints
- **Execution Engine**: runs against a read-only replica, never production write access
- **Explainer**: converts result set into a plain-language summary

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Natural language question] --> B[Retrieve relevant schema/table metadata]
    B --> C[Model generates SQL via function call]
    C --> D[Validate: read-only, allowlisted tables, no DDL/DML]
    D --> E{Valid?}
    E -- No --> F[Return validation error, request revised query]
    F --> C
    E -- Yes --> G[Execute against read-only replica]
    G --> H[Return result set]
    H --> I[Generate plain-language explanation]
```

## Step-by-Step Process
1. Retrieve relevant schema metadata (table names, columns, types, relationships) — for large schemas, use RAG to fetch only relevant tables rather than injecting the full schema.
2. Prompt the model to generate a SQL query via a `run_sql` function call, given the question and schema context.
3. Validate the generated SQL: reject any `INSERT`/`UPDATE`/`DELETE`/`DROP`/`ALTER` statements, and check that referenced tables are on an explicit allowlist.
4. If validation fails, return the specific error to the model and request a corrected query (bounded retry loop).
5. Execute the validated query against a read-only database replica with a query timeout and row limit.
6. Return the raw result set.
7. Generate a plain-language explanation of the results, including any caveats (e.g., "this excludes cancelled orders").

## Required APIs
- LLM completion API with function calling
- Read-only database connection (replica, not primary)
- SQL parser/validator library (e.g., sqlglot) for static analysis before execution

## Input
```json
{
  "question": "What were our top 5 products by revenue last month?",
  "database": "sales_analytics"
}
```

## Output
```json
{
  "sql": "SELECT product_name, SUM(revenue) as total_revenue FROM orders WHERE order_date >= '2026-06-01' AND order_date < '2026-07-01' GROUP BY product_name ORDER BY total_revenue DESC LIMIT 5;",
  "results": [{"product_name": "Widget Pro", "total_revenue": 128400.50}],
  "explanation": "Widget Pro led last month's revenue at $128,400.50, followed by..."
}
```

## Example
**Question:** "Delete all test orders from the database."
**Behavior:** The validator rejects this outright — the SQL assistant is read-only by design and never executes DML/DDL regardless of how the request is phrased; it responds explaining this limitation and suggests contacting an engineer with appropriate access.

## Error Handling
- **Generated SQL references non-existent columns/tables**: catch via validation against actual schema metadata before execution; request regeneration with the specific error.
- **Query timeout on large tables**: return a partial-result warning and suggest adding filters/date ranges.
- **Ambiguous question** (e.g., "top products" — by revenue or units?): ask a clarifying question rather than guessing the metric.
- **Validator blocks a legitimate read query due to an overly strict allowlist**: log the block for the allowlist maintainer to review and expand if appropriate — never bypass validation to "just answer."

## Possible Improvements
- Add query result caching for frequently asked questions.
- Support follow-up questions that refine the previous query ("now break that down by region") using conversation context.
- Add automatic chart generation for result sets suited to visualization.
- Maintain a query audit log for compliance and for building a library of vetted, reusable queries.
