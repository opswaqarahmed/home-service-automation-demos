# P09: Estimate to completed job

[← Full system](../README.md)

Five workflows that take a sent estimate through onboarding, job updates and change orders.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel (estimates, pipelines, forms, workflows)

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Win and deliver | Sent estimates and won deals | P10, when the job is completed |

## Problem

Estimates are forgotten, handover to the build team is informal, and extra work is agreed only by word of mouth.

## How it works

![Architecture](images/architecture.png)

1. An unanswered estimate gets a follow-up email and a sales task after 5 days.
2. A won deal opens one job card, sends a welcome email and creates a kickoff task.
3. The homeowner is updated as the job moves through its stages.
4. A change order cannot be submitted without ticking the approval box.

## Evidence

- **All five workflows passed** on 19 December 2026, as did the walkthrough booking.

![A change order blocked until it is approved](images/change-order-needs-approval.png)
*A change order blocked until it is approved*

## Status

All five workflows passed. The 5-day wait was tested at 5 minutes, and two workflows had wording changes after their test and were not run again. Payments and invoicing are out of scope. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p09).
