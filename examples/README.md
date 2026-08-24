# Examples

End-to-end reference implementations showing how to wire the patterns documented in this repo into working code. These are minimal, illustrative implementations - not production-hardened services - meant to show the shape of the integration.

| Example | Demonstrates |
|---|---|
| [`streaming_chat.py`](streaming_chat.py) | Streaming + session memory (see `chatbots/chat-workflow.md`) |
| [`rag_query.py`](rag_query.py) | Chunk/embed/retrieve/synthesize RAG loop (see `rag/knowledge-base.md`) |
| [`sql_agent.py`](sql_agent.py) | Function calling + validated SQL execution (see `data-analysis/sql-assistant.md`) |

Each script uses the Anthropic Messages API (`claude-sonnet-5`) and is dependency-light so you can adapt it directly into your own stack.
