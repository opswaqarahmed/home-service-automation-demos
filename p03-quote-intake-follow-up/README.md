# P03: Quote intake and 48-hour follow-up

[← Full system](../README.md)

Three n8n workflows that route quote requests, prevent duplicates and follow up once after 48 hours.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** n8n, Google Sheets, Gmail, JavaScript

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Capture (works without a CRM) | Quote form | Google Sheets and email. Standalone: not linked to the CRM flow |

## Problem

Quote requests get lost, the wrong person is contacted, and quiet leads are never chased.

## How it works

![Architecture](images/architecture.png)

1. The form data is cleaned and the email is normalised.
2. Repeat submissions update the existing row and keep the original Lead ID.
3. Each lead goes to one of five teams. Budgets of $50,000+ are marked High priority.
4. A daily check finds leads still marked New after 48 hours and emails them.
5. A lead is marked Followed Up only after its email was sent.

## Evidence

- **23 passed, 0 failed, 12 not run** (35 planned tests, 9 December 2026).
- All five service routes were correct.
- 17 emails expected, 17 sent, 17 received.
- A second follow-up run sent nothing twice.

![A kitchen request moving through intake and routing](images/intake-run.png)
*A kitchen request moving through intake and routing*

![Follow-up run: 3 eligible leads, 3 emails, 3 rows marked](images/follow-up-run.png)
*Follow-up run: 3 eligible leads, 3 emails, 3 rows marked*

## Status

Core flow tested: 23 checks passed, 0 failed, 12 not run. The 12 cover error paths, simultaneous submissions and optional checks. The daily schedule has not fired on its own. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p03).

## Files

| File | What it is |
|---|---|
| [`workflows/quote-intake-routing.json`](workflows/quote-intake-routing.json) | Form, deduplication, routing and emails (17 nodes) |
| [`workflows/daily-follow-up.json`](workflows/daily-follow-up.json) | 48-hour follow-up (7 nodes) |
| [`workflows/global-error-alert.json`](workflows/global-error-alert.json) | Emails the owner when a workflow fails (2 nodes) |

## Setup

1. Import the three files into n8n.
2. Connect your own Google Sheets and Gmail credentials.
3. Create a sheet with a `Leads` tab and these columns: Lead ID, Submitted At, Full Name, Email, Phone, City / Area, Service Needed, Estimated Budget, Project Timeline, Project Details, Priority, Assigned Team, Team Email, Price Range, Status, Last Follow Up.
4. Replace `YOUR_GOOGLE_SHEET_ID`, `YOUR_ERROR_WORKFLOW_ID` and the `example.com` addresses.
