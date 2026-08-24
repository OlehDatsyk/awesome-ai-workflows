# Resume Review

## Goal
Provide structured, consistent evaluation of resumes against a job description - extracting candidate qualifications, scoring fit, and flagging gaps - to support (not replace) human hiring decisions.

## Architecture
Resumes are parsed into structured fields via function calling, then compared against a job description through a scoring rubric. The system explicitly avoids proxy signals unrelated to job qualifications (e.g., school prestige, name-based inference) in its scoring instructions.

- **Parser**: resume file -> structured fields (function calling)
- **JD Analyzer**: extracts required/preferred qualifications from job description
- **Scorer**: LLM compares candidate fields against JD requirements
- **Bias Guardrail**: prompt-level and output-level checks against protected-class proxies

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Resume uploaded] --> B[Parse file to text]
    B --> C[Function call: extract structured fields]
    D[Job description] --> E[Extract required/preferred qualifications]
    C --> F[Compare candidate fields vs. JD requirements]
    E --> F
    F --> G[Score + generate rationale]
    G --> H[Bias/fairness guardrail check]
    H --> I[Return structured evaluation]
```

## Step-by-Step Process
1. Parse the uploaded resume (PDF/docx) into plain text.
2. Use function calling to extract structured fields: skills, years of experience, education, work history, certifications.
3. Parse the job description into required vs. preferred qualifications.
4. Compare structured candidate fields against JD requirements field-by-field.
5. Generate a fit score with an explicit rationale tied only to job-relevant qualifications.
6. Run a guardrail pass to ensure the rationale doesn't reference protected characteristics or unrelated proxies (school name prestige, address, photo, age indicators).
7. Return a structured evaluation plus a plain-language summary for the reviewer.

## Required APIs
- Document parsing library (for PDF/docx text extraction)
- LLM completion API with function calling for structured extraction
- Optional: applicant tracking system (ATS) integration API

## Input
```json
{
  "resume_file": "candidate_resume.pdf",
  "job_description": "Senior Backend Engineer - 5+ years Python, distributed systems, AWS required."
}
```

## Output
```json
{
  "candidate_summary": {
    "years_experience": 6,
    "key_skills": ["Python", "distributed systems", "AWS", "Kafka"],
    "education": "B.S. Computer Science"
  },
  "fit_score": 0.84,
  "matches": ["5+ years Python (has 6)", "AWS experience confirmed", "distributed systems experience confirmed"],
  "gaps": ["No explicit Kafka requirement in JD, but present as a plus"],
  "recommendation": "Strong match on required qualifications; recommend advancing to interview."
}
```

## Example
**JD requirement:** "AWS required."
**Resume:** Lists "GCP, Azure" but not AWS explicitly.
**System output:** Flags this as a gap rather than assuming equivalence, and notes it for human judgment on transferability.

## Error Handling
- **Unparseable resume format**: request a re-upload in a supported format rather than guessing content from a corrupted parse.
- **Ambiguous/ missing dates**: mark experience duration as "uncertain" rather than fabricating a number.
- **JD too vague to extract requirements**: return a lower-confidence evaluation and prompt the recruiter to clarify must-have criteria.
- **Guardrail violation detected**: strip the offending rationale and regenerate before returning output; never surface biased reasoning to the reviewer.

## Possible Improvements
- Calibrate scoring against historical hiring outcomes (with fairness auditing) rather than static rubrics alone.
- Support batch ranking of candidates for a single role with consistent, comparable scoring.
- Add a "skills adjacency" model so related-but-not-exact skills are appropriately credited.
- Provide reviewers with the extracted evidence quotes behind each score, not just the score itself.
