# Voice Assistant

## Goal
Enable natural, low-latency spoken interaction with an AI system - transcribing speech, reasoning/responding, and synthesizing speech back - suitable for phone systems, in-app voice interfaces, or hands-free assistants.

## Architecture
A streaming pipeline: audio in -> speech-to-text (streamed) -> LLM (streamed) -> text-to-speech (streamed), designed to minimize round-trip latency by overlapping stages wherever possible (e.g., starting TTS on the first sentence while the LLM is still generating the rest).

- **Audio Capture**: client-side mic stream
- **STT Engine**: streaming speech-to-text
- **Orchestrator**: manages turn-taking, interruption handling, context
- **LLM**: streamed response generation
- **TTS Engine**: streaming text-to-speech
- **Interruption Handler**: detects user barge-in and halts playback/generation

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[User speaks] --> B[Streaming STT: partial transcripts]
    B --> C{End of utterance detected?}
    C -- No --> B
    C -- Yes --> D[Send final transcript to LLM]
    D --> E[Stream LLM response tokens]
    E --> F[Stream tokens to TTS as sentences complete]
    F --> G[Play synthesized audio to user]
    G --> H{User interrupts?}
    H -- Yes --> I[Halt playback + generation, listen for new input]
    H -- No --> J[Complete turn, await next input]
```

## Step-by-Step Process
1. Capture streaming audio from the user's microphone.
2. Run streaming speech-to-text, producing partial transcripts in real time.
3. Detect end-of-utterance (via silence detection or explicit push-to-talk) to finalize the transcript.
4. Send the finalized transcript (plus conversation context) to the LLM with streaming enabled.
5. As the LLM produces complete sentences, immediately begin streaming those sentences to the TTS engine rather than waiting for the full response - this overlap is the primary latency optimization.
6. Stream synthesized audio to the user as it's generated.
7. Continuously listen for user interruption (barge-in); if detected, immediately halt playback and generation, and begin processing the new input.
8. Persist the turn to conversation history for context continuity, same as the text chat workflow.

## Required APIs
- Streaming speech-to-text API (Deepgram, AssemblyAI, Whisper streaming)
- LLM completion API with streaming
- Streaming text-to-speech API (ElevenLabs, Amazon Polly, Google TTS)
- WebSocket/real-time transport layer

## Input
Continuous audio stream + session metadata:
```json
{
  "session_id": "voice_sess_331",
  "audio_stream": "<binary/websocket>"
}
```

## Output
Streamed audio response + transcript log:
```json
{
  "transcript": "You have three meetings today, the next one starts at 2pm.",
  "audio_stream": "<binary/websocket>",
  "latency_ms": {"stt": 180, "llm_first_token": 310, "tts_first_audio": 420}
}
```

## Example
**User says:** "What's on my calendar-" then pauses and says "actually, what's the weather like?"
**Behavior:** The interruption handler detects the mid-utterance topic change/barge-in pattern, discards the incomplete calendar query, and processes the weather question as the actual request.

## Error Handling
- **STT misrecognition**: for critical actions (e.g., "delete my account"), have the assistant read back a confirmation before executing, since voice input has a materially higher transcription error rate than text.
- **Network interruption mid-stream**: buffer and attempt reconnection; if audio is lost, ask the user to repeat rather than acting on a partial/garbled transcript.
- **Background noise causing false end-of-utterance detection**: tune silence thresholds per environment; allow explicit push-to-talk as a fallback for noisy environments.
- **TTS failure**: fall back to text display if the interface supports it, rather than leaving the user with no response at all.

## Possible Improvements
- Add speaker identification for multi-user voice contexts (e.g., smart speakers in a household).
- Support emotion/tone-aware TTS for more natural-feeling responses in customer-facing contexts.
- Reduce end-to-end latency further with on-device STT for the initial partial transcript.
- Add multilingual auto-detection so users can switch languages mid-conversation naturally.
