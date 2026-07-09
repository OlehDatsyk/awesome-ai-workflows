# Image Analysis

## Goal
Extract structured information from images — objects, text (OCR), scene descriptions, quality/compliance checks — using multimodal vision models, suited to use cases like product cataloging, document scanning, and content moderation.

## Architecture
Images are preprocessed (resize/normalize), sent to a multimodal model alongside a task-specific prompt or function-calling schema, and results are validated/post-processed depending on the use case (structured extraction vs. open-ended description).

- **Preprocessor**: resizes, normalizes, strips EXIF/PII metadata as needed
- **Vision Model**: multimodal LLM call with image + task prompt
- **Structured Extractor**: function calling for schema-based output (e.g., product attributes)
- **Post-Processor**: validates output, applies business rules

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Image uploaded] --> B[Preprocess: resize/normalize/strip metadata]
    B --> C{Task type?}
    C -- Description/QA --> D[Vision model: open-ended prompt]
    C -- Structured extraction --> E[Vision model: function call with schema]
    C -- Moderation --> F[Vision model: safety classification]
    D --> G[Return description/answer]
    E --> H[Validate extracted fields]
    F --> I[Return classification + confidence]
    H --> G
```

## Step-by-Step Process
1. Preprocess the uploaded image: resize to a supported resolution, normalize format, strip unnecessary metadata (especially location/EXIF data for privacy).
2. Determine the task type: open-ended Q&A/description, structured attribute extraction, or safety/compliance classification.
3. For description/Q&A tasks, send the image with a natural-language prompt to the vision model.
4. For structured extraction (e.g., "extract product name, color, and material from this photo"), use function calling to constrain output to a defined schema.
5. For moderation tasks, classify against defined policy categories and return confidence scores, not just a binary flag.
6. Validate extracted structured output (e.g., check that a "color" field is a recognized value) before use downstream.
7. Return results along with the model's confidence/certainty where relevant.

## Required APIs
- Multimodal LLM API with vision support (image input + function calling)
- Image processing library (Pillow, sharp) for preprocessing
- Optional: dedicated OCR API for high-volume text extraction from images

## Input
```json
{
  "image_url": "s3://uploads/product_photo_881.jpg",
  "task": "extract_product_attributes"
}
```

## Output
```json
{
  "attributes": {
    "product_type": "backpack",
    "primary_color": "navy",
    "material_guess": "canvas",
    "visible_text": "TrailPro 40L"
  },
  "confidence": "high"
}
```

## Example
**Task:** "Does this photo show a valid receipt for expense reporting?"
**Behavior:** The model checks for the presence of a merchant name, date, and total, extracts them via function calling, and flags the image as invalid if key fields (e.g., total amount) are illegible or missing, rather than guessing a plausible-looking number.

## Error Handling
- **Low image quality/resolution**: flag extracted fields as low-confidence rather than presenting guesses as certain; request a clearer photo if critical fields are illegible.
- **Multiple objects/ambiguous subject**: ask for clarification or return results for the most prominent subject with a note about ambiguity, rather than silently picking one.
- **Unsupported file format**: return a clear format error rather than attempting a lossy conversion silently.
- **Sensitive content detected unexpectedly**: apply moderation policy and avoid returning descriptive detail about the sensitive content itself.

## Possible Improvements
- Add batch processing for high-volume use cases (e.g., cataloging thousands of product photos) with async job status tracking.
- Combine vision model output with dedicated OCR for cases needing precise text extraction (e.g., serial numbers) where vision-model OCR alone is less reliable.
- Add human review queues for low-confidence extractions in compliance-sensitive workflows.
- Support multi-image comparison tasks (e.g., "does this match the reference image?").
