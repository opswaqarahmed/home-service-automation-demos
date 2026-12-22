# P08: Supplier quote requests and bid comparison

[← Full system](../README.md)

After a site visit, matching suppliers are asked for a price. Their bids are ranked and saved to the CRM.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** n8n, PostgreSQL 16, GoHighLevel API, Google Sheets, Gmail, JavaScript, SQL

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Price | Deals in Site Visit Completed | Lowest quote on the CRM record, ready for the estimate in P09 |

## Problem

Someone has to email each supplier, chase replies and compare prices by hand. Duplicate submissions leave two prices and no clear answer.

## How it works

![Architecture](images/architecture.png)

1. **Part A** finds completed site visits, matches suppliers by city and trade, and emails each one a private link.
2. **Part B** accepts one valid bid per link.
3. **Part C** ranks the bids and writes the lowest quote and a summary to the homeowner's record.

### What happens when something fails

| Situation | What the system does |
|---|---|
| Same link used twice | Refuses the second bid and keeps the first price |
| Two submissions at once | Saves one, because checking the link and saving the bid are one database step |
| Invalid, expired or replaced link | Refuses it |
| Database error | Saves nothing and keeps the link valid |
| CRM is down | Keeps the bid in PostgreSQL and retries on the next run |
| No matching supplier | Adds a tag, a note and an urgent task for a person |

Link tokens are stored only as SHA-256 hashes and expire after seven days.

## Evidence

- Database logic: **12 of 12** tests, on three runs.
- Two submissions at the same moment produced one saved bid.
- During a simulated database fault nothing was saved, and the same link worked afterwards.
- During a simulated CRM failure no bids were lost, and the next run updated the record.
- Full list: [test-results.md](test-results.md).

![Part A: matching suppliers and requesting quotes](images/part-a-request-quotes.png)
*Part A: matching suppliers and requesting quotes*

![Part C: ranking bids and syncing to the CRM](images/part-c-crm-sync.png)
*Part C: ranking bids and syncing to the CRM*

![What a supplier sees during a database fault](images/database-fault-message.png)
*What a supplier sees during a database fault*

## Status

Main paths and simulated failures tested; database tests 12/12. The bid form runs on `localhost`, so outside suppliers cannot open it yet. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p08).

## Files

| File | What it is |
|---|---|
| [`workflows/part-a-request-quotes.json`](workflows/part-a-request-quotes.json) | Supplier matching and quote emails (22 nodes) |
| [`workflows/part-b-receive-bids.json`](workflows/part-b-receive-bids.json) | Bid form (10 nodes) |
| [`workflows/part-c-crm-sync.json`](workflows/part-c-crm-sync.json) | Ranking and CRM sync (15 nodes) |
| [`database/schema.sql`](database/schema.sql) | Tables, functions and views |
| [`database/test-run.txt`](database/test-run.txt) | Output of one 12/12 database test run |
| [`test-results.md`](test-results.md) | All test results |

## Setup

1. Run `database/schema.sql` on PostgreSQL 13 or later.
2. Import the three workflows and connect your own GoHighLevel, PostgreSQL, Google Sheets and Gmail credentials.
3. Replace the `YOUR_...` and `CF_...` placeholders and the `example.com` addresses.
4. Replace the `localhost` form address in the Part A email.
5. Set Part C to run every 5 minutes. The export has the 1-minute test setting.
