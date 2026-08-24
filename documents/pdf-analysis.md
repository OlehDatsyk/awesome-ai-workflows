# PDF Analysis

## Goal
Reliably extract text, tables, and layout-aware structure from PDF files (including scanned/image-based PDFs) and enable question-answering, summarization, and data extraction over them.

## Architecture
PDFs pass through a routing step that determines whether they are text-native or scanned. Text-native PDFs go through direct extraction; scanned PDFs go through OCR first. Extracted content is normalized into a consistent document model (text + tables + page structure) before entering the same chunk/embed/retrieve pipeline used in document analysis.

- **PDF Router**: detects text layer vs. scanned image
- **Text Extractor**: pdfplumber/PyMuPDF for native PDFs
- **OCR Engine**: Tesseract/cloud OCR for scanned PDFs
- **Table Extractor**: layout-aware table parser
- **Downstream RAG pipeline**: chunk, embed, retrieve, synthesize

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[PDF uploaded] --> B{Has text layer?}
    B -- Yes --> C[Direct text extraction]
    B -- No --> D[Run OCR on page images]
    C --> E[Extract tables separately]
    D --> E
    E --> F[Normalize into document model]
    F --> G[Chunk + embed + index]
    G --> H[User query]
    H --> I[Retrieve relevant chunks/tables]
    I --> J[Model generates answer with citations]
```

## Step-by-Step Process
1. Detect whether the PDF has a machine-readable text layer.
2. For text-native PDFs, extract text and layout directly, preserving page numbers.
3. For scanned PDFs, rasterize pages and run OCR, applying confidence thresholds to flag low-quality extractions.
4. Extract tables separately using a layout-aware parser (tables are often mangled by naive text extraction).
5. Normalize all extracted content into a unified document model (page, section, text blocks, tables).
6. Chunk and embed as in the general document analysis pipeline.
7. On query, retrieve relevant text/table chunks and synthesize an answer with page-level citations.

## Required APIs
- PDF parsing library (PyMuPDF, pdfplumber)
- OCR service (Tesseract, AWS Textract, Google Document AI)
- Embedding API + vector store
- LLM completion API for synthesis

## Input
```json
{
  "file": "invoice_batch_july.pdf",
  "query": "What is the total amount due across all invoices?"
}
```

## Output
```json
{
  "answer": "Total amount due across 12 invoices is $48,230.50.",
  "sources": [
    {"page": 1, "type": "table"},
    {"page": 3, "type": "table"}
  ]
}
```

## Example
**Input:** A scanned 20-page invoice bundle.
**Process:** OCR extracts line items and totals from each invoice table; the model aggregates totals across all extracted tables to answer a cross-document sum query.

## Error Handling
- **Low OCR confidence**: flag specific pages/fields as "low confidence - please verify" rather than silently presenting uncertain numbers as fact.
- **Corrupted/password-protected PDF**: return a clear, specific error and prompt the user to provide credentials or an unprotected copy.
- **Table extraction failure**: fall back to raw text extraction and note that table structure could not be reliably parsed.
- **Multi-column layout misordering**: apply layout-aware reading order detection; if it fails, flag the page for manual review.

## Possible Improvements
- Add a human review queue for any answer built on low-confidence OCR text.
- Support scanned handwriting recognition for forms.
- Auto-detect invoice/contract templates to apply specialized extraction schemas.
- Cache OCR results per file hash to avoid reprocessing identical uploads.
