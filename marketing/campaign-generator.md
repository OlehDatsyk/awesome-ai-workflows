# Marketing Campaign Generator

## Goal
Generate a coordinated set of marketing assets (email, social posts, ad copy, landing page copy) from a single campaign brief, keeping messaging consistent across channels while adapting format/tone per channel.

## Architecture
A shared campaign brief and core message are established first, then channel-specific generation branches run in parallel, each reusing the same core message but adapting length, tone, and format to the channel's conventions.

- **Brief Intake**: campaign goal, audience, key message, CTA, brand voice
- **Core Message Generator**: distills the single central value proposition
- **Channel Branches**: parallel generation for email, social, ads, landing page
- **Consistency Checker**: validates all outputs reflect the same core message/CTA
- **Compliance Guardrail**: checks claims against approved product claims list

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Campaign brief] --> B[Generate core message + CTA]
    B --> C[Email copy]
    B --> D[Social posts]
    B --> E[Ad copy variants]
    B --> F[Landing page copy]
    C --> G[Consistency + compliance check]
    D --> G
    E --> G
    F --> G
    G --> H{Passes checks?}
    H -- No --> I[Flag + regenerate affected asset]
    H -- Yes --> J[Return full asset bundle]
```

## Step-by-Step Process
1. Intake the campaign brief: goal (awareness/conversion/retention), target audience, key message, call-to-action, and brand voice guide.
2. Generate a single core message/value proposition that all channel assets will be derived from, to ensure consistency.
3. Branch generation in parallel per channel: email (subject + body), social posts (platform-specific length/tone), ad copy (multiple variants for testing), landing page copy.
4. Run each generated asset through a consistency check against the core message and CTA.
5. Run a compliance guardrail pass checking any factual/product claims against an approved claims list (e.g., no unsubstantiated performance numbers).
6. Regenerate any asset that fails consistency or compliance checks, bounded to a fixed retry count.
7. Return the full bundle of channel-specific assets alongside the shared core message for reviewer context.

## Required APIs
- LLM completion API (parallel calls per channel)
- Brand guideline/claims database (for compliance checking)
- Optional: social platform APIs for direct scheduling post-approval

## Input
```json
{
  "goal": "conversion",
  "audience": "small business owners",
  "key_message": "Automate your invoicing in under 5 minutes",
  "cta": "Start free trial",
  "channels": ["email", "linkedin", "google_ads"]
}
```

## Output
```json
{
  "core_message": "Stop chasing invoices manually — automate the whole process in under 5 minutes.",
  "assets": {
    "email": {"subject": "Invoicing shouldn't take all afternoon", "body": "..."},
    "linkedin": "Small business owners: how much time did you spend on invoicing this week? ...",
    "google_ads": ["Automate Invoicing in 5 Min | Free Trial", "Stop Chasing Payments — Try It Free"]
  }
}
```

## Example
**Brief:** Claims "the fastest invoicing tool on the market."
**Behavior:** The compliance guardrail flags this as an unsubstantiated superlative claim not present in the approved claims list, and regenerates with a supportable alternative ("automate invoicing in under 5 minutes") instead.

## Error Handling
- **Inconsistent messaging across channels detected**: regenerate the outlier asset against the core message rather than approving a fragmented campaign.
- **Unsupported/risky claim generated**: block and regenerate; never ship an unverified claim, especially in regulated industries (finance, health).
- **Channel-specific constraint violated** (e.g., ad copy exceeds character limit): validate against known platform limits programmatically, not just via prompt instruction.
- **Brief missing required fields** (no CTA specified): prompt for the missing field rather than inventing a CTA that may not match campaign intent.

## Possible Improvements
- A/B test generated ad variants automatically and feed performance data back into future generations.
- Add persona-specific message variants for multi-segment campaigns.
- Integrate with the translation workflow for multi-market campaign localization.
- Track brand voice drift over time against a reference corpus of approved past campaigns.
