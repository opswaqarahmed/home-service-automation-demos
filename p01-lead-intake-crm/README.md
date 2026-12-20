# P01: Lead intake and CRM

[← Full system](../README.md)

A website enquiry becomes a tagged contact, a sales deal, an assigned specialist and a follow-up task.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Capture | Website visitor | P04 scoring and P06 nurture, through tags |

## Problem

Enquiries sit in an inbox, nobody clearly owns them, and the homeowner hears nothing back.

## How it works

![Architecture](images/architecture.png)

1. One form starts two workflows: intake and routing.
2. Intake tags the contact, records the source, emails the customer, alerts the owner and creates a task.
3. A tag starts a third workflow that opens a deal in New Enquiry.
4. Routing assigns a specialist by project type, with a fallback for anything else.

## Evidence

- The **Kitchen** path passed end to end on 8 December 2026: contact, tags, deal, assignment, task and both emails.

![The test enquiry as a deal in the sales pipeline](images/pipeline.png)
*The test enquiry as a deal in the sales pipeline*

## Status

Tested end to end on the Kitchen path. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p01).
