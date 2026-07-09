"""
Reference implementation: Streaming Chat with Session Memory
See: chatbots/chat-workflow.md

Demonstrates:
- Session-based conversation history
- Token-budget-aware history trimming
- Streaming response generation
"""

import anthropic

client = anthropic.Anthropic()  # reads ANTHROPIC_API_KEY from env

MAX_HISTORY_TURNS = 20
MODEL = "claude-sonnet-5"

# In-memory session store for demonstration; use Redis/Postgres in production.
SESSIONS: dict[str, list[dict]] = {}


def trim_history(history: list[dict], max_turns: int = MAX_HISTORY_TURNS) -> list[dict]:
    """Keep only the most recent N turns. In production, summarize dropped
    turns into a running summary instead of discarding them outright."""
    if len(history) <= max_turns:
        return history
    return history[-max_turns:]


def send_message(session_id: str, user_message: str) -> str:
    history = SESSIONS.get(session_id, [])
    history = trim_history(history)
    history.append({"role": "user", "content": user_message})

    full_response = ""
    with client.messages.stream(
        model=MODEL,
        max_tokens=1024,
        system="You are a helpful, concise assistant.",
        messages=history,
    ) as stream:
        for text in stream.text_stream:
            print(text, end="", flush=True)  # forward to client via SSE in production
            full_response += text
        print()

    history.append({"role": "assistant", "content": full_response})
    SESSIONS[session_id] = history
    return full_response


if __name__ == "__main__":
    session = "demo-session-1"
    send_message(session, "Hi, my name is Priya.")
    send_message(session, "What's my name?")
