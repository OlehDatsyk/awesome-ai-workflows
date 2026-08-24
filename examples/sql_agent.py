"""
Reference implementation: SQL Assistant with Function Calling
See: data-analysis/sql-assistant.md

Demonstrates:
- Function/tool calling
- Read-only SQL validation before execution
- Bounded retry loop on validation failure
"""

import re
import anthropic

client = anthropic.Anthropic()
MODEL = "claude-sonnet-5"

FORBIDDEN_PATTERN = re.compile(
    r"\b(INSERT|UPDATE|DELETE|DROP|ALTER|TRUNCATE|GRANT|REVOKE)\b", re.IGNORECASE
)
ALLOWED_TABLES = {"orders", "products", "customers"}

TOOLS = [
    {
        "name": "run_sql",
        "description": "Execute a read-only SQL SELECT query against the sales_analytics database.",
        "input_schema": {
            "type": "object",
            "properties": {"sql": {"type": "string", "description": "A SELECT-only SQL query."}},
            "required": ["sql"],
        },
    }
]


def validate_sql(sql: str) -> tuple[bool, str]:
    if FORBIDDEN_PATTERN.search(sql):
        return False, "Query contains a forbidden write/DDL statement. Only SELECT is permitted."
    if not sql.strip().upper().startswith("SELECT"):
        return False, "Query must start with SELECT."
    referenced_tables = set(re.findall(r"FROM\s+(\w+)", sql, re.IGNORECASE))
    referenced_tables |= set(re.findall(r"JOIN\s+(\w+)", sql, re.IGNORECASE))
    disallowed = referenced_tables - ALLOWED_TABLES
    if disallowed:
        return False, f"Query references non-allowlisted table(s): {disallowed}"
    return True, ""


def execute_sql(sql: str) -> list[dict]:
    """Stub: replace with an actual read-only DB connection (a replica, never primary)."""
    print(f"[executing on read-only replica]: {sql}")
    return [{"product_name": "Widget Pro", "total_revenue": 128400.50}]


def ask_sql_assistant(question: str, max_retries: int = 2) -> str:
    schema_context = (
        "Tables: orders(id, product_name, revenue, order_date), "
        "products(id, name, category), customers(id, name, region)"
    )
    messages = [{"role": "user", "content": f"Schema: {schema_context}\n\nQuestion: {question}"}]

    for attempt in range(max_retries + 1):
        response = client.messages.create(
            model=MODEL, max_tokens=1024, tools=TOOLS, messages=messages
        )

        tool_use_block = next((b for b in response.content if b.type == "tool_use"), None)
        if not tool_use_block:
            return response.content[0].text  # model answered without needing SQL

        sql = tool_use_block.input["sql"]
        is_valid, error = validate_sql(sql)

        if not is_valid:
            messages.append({"role": "assistant", "content": response.content})
            messages.append(
                {
                    "role": "user",
                    "content": [
                        {
                            "type": "tool_result",
                            "tool_use_id": tool_use_block.id,
                            "content": f"Validation error: {error}. Please correct the query.",
                            "is_error": True,
                        }
                    ],
                }
            )
            continue  # retry, bounded by max_retries

        results = execute_sql(sql)
        messages.append({"role": "assistant", "content": response.content})
        messages.append(
            {
                "role": "user",
                "content": [
                    {"type": "tool_result", "tool_use_id": tool_use_block.id, "content": str(results)}
                ],
            }
        )
        final = client.messages.create(model=MODEL, max_tokens=1024, tools=TOOLS, messages=messages)
        return final.content[0].text

    return "Could not produce a valid query after retries - please rephrase your question."


if __name__ == "__main__":
    print(ask_sql_assistant("What were our top products by revenue last month?"))
