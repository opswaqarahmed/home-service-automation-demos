# Test Results

**Reference / Demo Build** — P08, Apex Remodeling & Design. Status as inspected on 19 December 2026.

All tests used demo contacts, fictional suppliers and the builder's own email addresses. "Session record" means the result was read during testing but no screenshot was kept. Each layer has its own result; there is no single overall pass.

## 1. Configuration verification

| Check | Status |
|---|---|
| Three workflows published | Verified by Configuration |
| Parts A and B don't save successful or manual runs | Verified by Configuration |
| Error workflow linked | Verified by Configuration |
| GHL fields, tags and stage exist | Verified by Configuration |

## 2. Local PostgreSQL tests

| Source | Result |
|---|---|
| Supplied report, 8 December 2026 | 12/12 on three runs, PostgreSQL 16.15 |
| Repeat in a separate test database, 19 December 2026 | 12/12 on three runs, PostgreSQL 16.15 |

These cover database logic only.

## 3. n8n execution tests

| ID | Test | Observed | Status |
|---|---|---|---|
| A1 | Kitchen, Dallas | 2 of 2 active suppliers emailed; inactive supplier skipped | Verified by Controlled Test |
| A2 | Flooring, Dallas | 1 of 1 emailed | Verified by Controlled Test |
| A3 | Kitchen, Frisco | 1 of 1 emailed | Verified by Controlled Test |
| A4 | Full Home, Plano | 5 of 5 emailed; Plano has no basement supplier | Verified by Controlled Test |
| A5 | Blank city | No email; tag, note and urgent task created | Verified by Controlled Test |
| A6 | Re-run with the tag in place | No emails | Verified by Controlled Test |
| A7 | Re-run with the tag removed | No emails; the database refused new tokens | Verified by Controlled Test |
| B1 | Valid bid | Saved and confirmed | Verified by Controlled Test |
| B2 | Link used again | Refused; original price kept | Verified by Controlled Test |
| B3 | Expired link | Refused | Verified by Controlled Test |
| B4 | Invalid link | Refused | Verified by Controlled Test |
| B5 | Missing token | Blocked by the required field | Verified by Controlled Test |
| B6 | Two submissions at once | One accepted, one "already received" | Verified by Controlled Test |
| B7 | Simulated database fault | "Temporary problem"; link still open, no bid saved; same link accepted afterwards | Verified by Controlled Test |
| B8 | Price of 0 | "Please check your numbers"; link still valid | Verified by Controlled Test |
| B9 | Replaced link | New link accepted, old link refused | Verified by Controlled Test |
| C1 | Simulated GHL failure | Bids kept, contact left pending | Verified by Controlled Test |
| C2 | Next normal run | GHL updated | Verified by Controlled Test |
| C3 | Simulated interrupted run | Skipped while leased, synced afterwards | Verified by Controlled Test |
| C4 | Automatic scheduled runs | Succeeded at one-minute intervals | Verified by Controlled Test |

**Notes**

- A2 ran while a blank city still defaulted to Dallas. That default was then removed, and A5 tests the new behaviour.
- B3, B6, B7 and B9 used a separate test workflow that posted to the real form. Its first run was cancelled because the script hung; the completed run is shown in a saved screenshot.
- B7 simulated the fault by temporarily renaming a database function. A full PostgreSQL shutdown was not tested.
- C1 used a copy of Part C with a wrong GHL address. The real workflow was not changed.

## 4. GHL integration tests

| Test | Observed | Status |
|---|---|---|
| Quote fields | Lowest quote 6,600; summary lists seven bids in price order | Verified by Controlled Test |
| Notes, tasks and tags | Created on the demo contacts | Verified by Controlled Test |

## 5. Google Sheets tests

| Test | Observed | Status |
|---|---|---|
| Read directory | 24 suppliers, 22 active | Verified by Controlled Test |
| Copy bids | Seven bids, seven rows, no duplicates | Verified by Controlled Test |

## 6. Gmail delivery tests

| Test | Observed | Status |
|---|---|---|
| First RFQ emails | Three in the inbox, as expected | Verified by Controlled Test |
| Alert emails | Inbox arrival not captured | Not Tested |

## 7. End-to-end test

| Path | Status |
|---|---|
| Demo homeowner in Site Visit Completed → supplier email → form → saved bid → GHL fields and Sheets copy | Verified by Controlled Test |

The builder's side played the supplier, and Part A was started by hand. A fully automatic run with an outside supplier is **Not Tested**.
