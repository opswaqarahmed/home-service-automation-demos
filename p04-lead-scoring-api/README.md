# P04: Lead scoring through the GoHighLevel API

[← Full system](../README.md)

Scores each new lead from 0 to 100 with clear rules and tags it hot, warm or nurture.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** n8n, GoHighLevel API v2, JavaScript

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Qualify | Contacts tagged `needs-scoring` | P06 follow-up for warm leads; a deal and call task for hot leads |

## Problem

A ready-to-start $50,000 kitchen gets the same attention as someone just browsing.

## How it works

![Architecture](images/architecture.png)

1. Every 5 minutes n8n reads contacts tagged `needs-scoring`, page by page.
2. JavaScript scores budget (40), timeline (30), project type (20) and city (10).
3. It saves the score, swaps the tier tag, then removes `needs-scoring` last. A failed run is picked up again next time.
4. GoHighLevel reacts to the tier: 70+ hot, 40-69 warm, below 40 nurture.

## Evidence

- The scoring code passed **19 of 19 offline tests**, including tier boundaries and missing values.

![Scoring workflow in n8n](images/workflow.png)
*Scoring workflow in n8n*

## Status

Scoring logic tested offline (19/19); live run pending. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p04).

## Files

| File | What it is |
|---|---|
| [`workflows/lead-scoring.json`](workflows/lead-scoring.json) | Scoring workflow (11 nodes) |

## Setup

1. Import the file into n8n.
2. Create a GoHighLevel Private Integration with contacts read/write, opportunities read/write and custom fields read.
3. Store its token in an n8n Header Auth credential. Never put it in the workflow.
4. Replace the placeholders, including the location ID.
