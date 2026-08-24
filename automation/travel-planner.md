# Travel Planner

## Goal
Build a complete, bookable trip itinerary from a natural-language request - balancing budget, preferences, and logistics - using an agentic loop that searches flights/hotels/activities and adapts the plan based on availability and constraints.

## Architecture
An agent plans the trip structure first (destinations, dates, rough budget allocation), then iteratively calls search tools (flights, hotels, activities) to fill in and validate the plan, adjusting when constraints conflict (e.g., preferred hotel unavailable on given dates).

- **Planner**: builds initial trip skeleton from user preferences
- **Flight Search Tool**: queries flight availability/pricing
- **Hotel Search Tool**: queries lodging availability/pricing
- **Activity Search Tool**: queries points of interest/bookable experiences
- **Budget Tracker**: running cost tally against stated budget
- **Itinerary Builder**: merges results into a day-by-day plan

## Flow Diagram (Mermaid)
```mermaid
flowchart TD
    A[Trip request: destination, dates, budget, preferences] --> B[Build trip skeleton]
    B --> C[Search flights]
    C --> D[Search hotels]
    D --> E[Search activities per day]
    E --> F[Track running budget]
    F --> G{Over budget or unavailable option?}
    G -- Yes --> H[Adjust: alternate dates/options]
    H --> C
    G -- No --> I[Assemble day-by-day itinerary]
    I --> J[Return itinerary + booking links]
```

## Step-by-Step Process
1. Parse the trip request into structured constraints: destination(s), date range or flexibility, budget, traveler count, preferences (e.g., "avoid red-eye flights," "boutique hotels").
2. Build an initial trip skeleton: rough day-by-day structure before filling in specifics.
3. Search flights matching the constraints via a flight search tool call.
4. Search hotels for the relevant dates/location via a hotel search tool call.
5. Search activities/points of interest for each day, respecting stated preferences.
6. Track running cost against the stated budget after each tool call.
7. If a constraint conflict arises (over budget, no availability), adjust the plan - try alternate dates, tiers, or nearby options - and re-search, bounded to a fixed number of adjustment iterations.
8. Assemble the final day-by-day itinerary with booking links; do not execute any booking/purchase autonomously.

## Required APIs
- Flight search API (e.g., Amadeus, Skyscanner)
- Hotel search API (e.g., Booking.com, Expedia partner APIs)
- Activities/points-of-interest API (e.g., Google Places, Viator)
- LLM completion API with tool-calling support

## Input
```json
{
  "destination": "Lisbon, Portugal",
  "dates": {"start": "2026-09-10", "end": "2026-09-15"},
  "travelers": 2,
  "budget_usd": 2500,
  "preferences": ["walkable neighborhoods", "no early flights"]
}
```

## Output
```json
{
  "itinerary": [
    {"day": 1, "date": "2026-09-10", "activities": ["Arrive, check into hotel", "Evening walk in Alfama"]},
    {"day": 2, "date": "2026-09-11", "activities": ["Belém Tower", "LX Factory lunch", "Fado dinner show"]}
  ],
  "flight": {"outbound": "TAP Air Portugal TP1234, depart 11:40am", "cost_usd": 780},
  "hotel": {"name": "Boutique Alfama Suites", "cost_usd": 620},
  "total_estimated_cost_usd": 2340,
  "booking_links": ["https://..."]
}
```

## Example
**Request:** "Weekend trip to somewhere warm under $800, flexible on destination."
**Behavior:** The agent treats destination as a search variable itself, evaluates a shortlist of warm destinations within flight-cost range, and picks the best-fit option before building the detailed itinerary - rather than asking the user to pre-name a single destination.

## Error Handling
- **No flights/hotels within budget**: present the closest available option with the specific overage amount, rather than silently exceeding budget or returning nothing.
- **Search API timeout/failure**: retry once, then present a partial itinerary clearly marked with the missing component (e.g., "flights pending - search temporarily unavailable").
- **Conflicting preferences** (e.g., "budget hotel" + "5-star only"): surface the conflict to the user for clarification rather than arbitrarily prioritizing one.
- **Iteration cap reached without a full valid plan**: return the best partial plan with explicit notes on unresolved constraints.

## Possible Improvements
- Add real-time price-drop monitoring and re-alert the user post-itinerary-generation.
- Support group trip coordination with per-traveler preference weighting.
- Integrate visa/entry-requirement checks based on traveler nationality and destination.
- Add a "surprise me" mode with tighter agent autonomy over destination choice within hard constraints.
