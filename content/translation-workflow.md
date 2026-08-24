# Translation Workflow

## Goal
Translate content between languages while preserving tone, idiom, formatting, and domain-specific terminology - with a verification pass to catch mistranslations before delivery.

## Architecture
A three-stage chain: initial translation -> back-translation verification -> terminology/formatting fix-up. Domain glossaries are injected into the prompt for specialized content (legal, medical, technical).

- **Glossary Store**: domain-specific term mappings
- **Translator**: primary translation pass
- **Verifier**: back-translates and compares meaning to source
- **Formatter**: restores markup/formatting stripped for translation

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Source text + target language] --> B[Load domain glossary if applicable]
    B --> C[Strip/preserve formatting markers]
    C --> D[Translate to target language]
    D --> E[Back-translate to source language]
    E --> F{Meaning matches original?}
    F -- No --> G[Flag discrepancy + retry with correction]
    G --> D
    F -- Yes --> H[Reapply formatting]
    H --> I[Return final translation]
```

## Step-by-Step Process
1. Load any domain-specific glossary (e.g., medical terms that must map to approved translations).
2. Strip formatting markers (markdown, HTML tags) into placeholders so translation doesn't corrupt structure.
3. Translate the text into the target language, instructing the model to preserve tone and apply glossary terms exactly.
4. Back-translate the result into the source language as an independent check.
5. Compare the back-translation to the original for meaning drift.
6. If a meaningful discrepancy is found, flag the specific segment and retry translation with the discrepancy noted as correction context.
7. Reinsert formatting markers/tags into the final translated text.
8. Return the translation with a confidence flag on any segment that required a retry.

## Required APIs
- LLM completion API (supports multilingual translation)
- Optional: dedicated translation API (DeepL, Google Translate) as a first pass, with LLM used for refinement/verification
- Glossary/terminology database

## Input
```json
{
  "text": "Please submit the signed consent form prior to your appointment.",
  "source_lang": "en",
  "target_lang": "es",
  "domain": "medical"
}
```

## Output
```json
{
  "translation": "Por favor, entregue el formulario de consentimiento firmado antes de su cita.",
  "verification": "back-translation matches original meaning",
  "confidence": "high"
}
```

## Example
**Source:** "The patient was NPO after midnight."
**Behavior:** The glossary maps "NPO" to its full localized medical equivalent rather than a literal (and incorrect) word-for-word translation, since "NPO" is a domain abbreviation not a general term.

## Error Handling
- **Back-translation reveals meaning drift**: retry translation with explicit correction context; if it fails twice, flag for human translator review rather than delivering silently.
- **Untranslatable idiom**: substitute a culturally equivalent expression and flag the substitution for review rather than a literal (nonsensical) translation.
- **Formatting corruption after reinsertion**: validate markup integrity post-translation; if broken, fall back to plain text with a warning.
- **Unsupported language pair**: return an explicit unsupported-language error rather than a low-quality best-effort guess.

## Possible Improvements
- Maintain per-client glossaries and style preferences (formal vs. informal register) as persistent config.
- Add human-in-the-loop review queues for low-confidence or high-stakes (legal/medical) translations.
- Support batch translation with consistency checks across a full document set (same term translated the same way everywhere).
- Track post-delivery corrections to continuously improve glossary accuracy.
