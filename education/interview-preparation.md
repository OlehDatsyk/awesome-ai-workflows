# Interview Preparation

## Goal
Help candidates prepare for job interviews through role-specific mock questions, structured feedback on their answers, and targeted study recommendations - adapting difficulty based on demonstrated performance.

## Architecture
A multi-step pipeline: job/role analysis -> question generation -> simulated interview loop -> answer evaluation -> personalized feedback report. Runs as a bounded multi-turn session with adaptive difficulty.

- **Role Analyzer**: extracts key competencies from job description/role
- **Question Generator**: produces relevant behavioral/technical questions
- **Interview Loop**: multi-turn Q&A session with the candidate
- **Evaluator**: scores answers against a rubric (structure, specificity, relevance)
- **Feedback Synthesizer**: aggregates session into a study plan

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Job description / target role] --> B[Extract key competencies]
    B --> C[Generate question set: behavioral + technical]
    C --> D[Present question to candidate]
    D --> E[Candidate answers]
    E --> F[Evaluate against rubric]
    F --> G{More questions needed?}
    G -- Yes --> H[Adjust difficulty/topic based on performance]
    H --> D
    G -- No --> I[Aggregate session feedback]
    I --> J[Generate study plan + weak areas]
```

## Step-by-Step Process
1. Analyze the target job description or role to extract key competencies (e.g., "system design," "conflict resolution," "SQL optimization").
2. Generate an initial question set mixing behavioral and technical/role-specific questions mapped to those competencies.
3. Present one question at a time in a conversational loop, allowing the candidate to answer in their own words or verbally (via voice transcription).
4. Evaluate each answer against a rubric: structure (e.g., STAR method for behavioral), specificity, technical correctness, and relevance to the question.
5. Adapt the next question's difficulty/topic based on demonstrated strengths and gaps.
6. Repeat for a bounded session length (e.g., 8-10 questions).
7. Aggregate the full session into a feedback report: strengths, weak areas, and specific example answers that could be improved.
8. Generate a targeted study plan addressing the identified gaps.

## Required APIs
- LLM completion API (multi-turn)
- Optional: speech-to-text API for verbal mock interviews
- Optional: job description parsing / role taxonomy data

## Input
```json
{
  "target_role": "Senior Data Analyst",
  "job_description": "SQL, dashboarding, stakeholder communication...",
  "session_length": 8
}
```

## Output
```json
{
  "questions_asked": 8,
  "scores": {"technical": 7.5, "communication": 8.0, "structure": 6.0},
  "weak_areas": ["Answers to technical SQL questions lacked discussion of query performance tradeoffs."],
  "study_plan": ["Review query optimization and indexing strategies", "Practice structuring behavioral answers with STAR format"]
}
```

## Example
**Question:** "Tell me about a time you had to explain a technical result to a non-technical stakeholder."
**Candidate answer:** A rambling, unstructured response.
**Feedback:** The evaluator flags missing structure (no clear situation/task/action/result), and the next question is chosen to give another opportunity to practice structured behavioral answers.

## Error Handling
- **Off-topic or evasive answers**: score honestly as weak/incomplete rather than inflating feedback to be encouraging at the expense of accuracy.
- **Overly harsh/discouraging feedback risk**: apply a tone guardrail - feedback must be specific and constructive, never generically negative or demoralizing.
- **Ambiguous job description**: ask a clarifying question about seniority/focus area before generating questions, rather than guessing competency weight.
- **Session abandoned mid-way**: still generate a partial feedback report from questions completed so far.

## Possible Improvements
- Support role-specific technical simulations (e.g., live coding, SQL sandbox) rather than verbal-only technical questions.
- Track improvement across multiple practice sessions over time.
- Add mock interviewer "personas" (friendly, terse, adversarial) to simulate different real interview styles.
- Provide sample strong answers alongside feedback for direct comparison.
