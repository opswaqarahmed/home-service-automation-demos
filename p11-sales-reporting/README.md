# P11: Daily sales report and dashboards

[← Full system](../README.md)

An n8n workflow that reads the sales pipeline, logs a daily row and emails the owner a summary.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** n8n, GoHighLevel API, Google Sheets, Gmail, JavaScript

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Measure | Every deal in the Sales Pipeline | Daily report and dashboards for the owner |

## Problem

Counting deals by hand is slow, and a new CRM has no data to prove its reports are right.

## How it works

![Architecture](images/architecture.png)

1. The report reads every deal in the Sales Pipeline and compares it with the previous run.
2. It saves a row to Google Sheets and emails an HTML summary.
3. A seeder loads 60 test rows that include deliberate mistakes.
4. A cleanup workflow selects a record only if it has both the demo tag and a demo email.

## Evidence

- **13 of 23 checks passed, 5 were partial, 2 failed, 2 were not tested and 1 did not apply.**
- The report and the dashboard matched: 66 deals, 35 open, 23 won, 8 lost.
- The seeder created 58 records, skipped 1 duplicate and rejected 1 invalid row.

![Daily report workflow](images/workflow.png)
*Daily report workflow*

![The report email, with changes since the previous run](images/daily-report-email.png)
*The report email, with changes since the previous run*

## Status

Report tested by manual runs. The two failed checks are the error-alert email and the margin figure. The 8 AM schedule is off. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p11).

## Files

| File | What it is |
|---|---|
| [`workflows/daily-sales-report.json`](workflows/daily-sales-report.json) | Daily report (9 nodes) |
| [`workflows/demo-seeder.json`](workflows/demo-seeder.json) | Loads the test data (16 nodes) |
| [`workflows/demo-cleanup.json`](workflows/demo-cleanup.json) | Removes demo records. **Deletes data: preview first** (9 nodes) |
| [`workflows/setup-sheets.json`](workflows/setup-sheets.json) | Creates the Google Sheets (4 nodes) |
| [`sample-data.csv`](sample-data.csv) | 60 synthetic rows with deliberate mistakes |

## Setup

1. Import the workflows and connect your own credentials.
2. Run `setup-sheets.json` once.
3. Replace the `YOUR_...` placeholders and the `example.com` addresses.
4. Check the timezone and error workflow after importing. n8n dropped both during this build.
