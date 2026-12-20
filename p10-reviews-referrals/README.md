# P10: Reviews, referrals and past-client offers

[← Full system](../README.md)

Asks for feedback after each job, recovers unhappy clients, and records referrals.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel (forms, workflows, email)

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Grow | Completed jobs | P04 scoring and P06 nurture: a referral becomes a new lead |

## Problem

Feedback is not requested consistently, poor experiences reach the owner late, and referrals are not recorded.

## How it works

![Architecture](images/architecture.png)

1. Every completed job gets a private rating request.
2. A rating of 1 to 3 alerts the owner, creates an urgent task and sends an apology.
3. **Every rating gets the same Google review link.** Low ratings are not filtered out.
4. Referrals become new deals, and past clients get an offer that fits their last project.
5. Opt-out status is checked before each customer email.

## Evidence

- **8 of 14 checks passed, 5 were partly tested and 1 is blocked** (19 December 2026).
- An opted-out contact received no email in the four workflows tried.

![Dana (opted out) is skipped; Kevin gets the email](images/opted-out-contact-skipped.png)
*Dana (opted out) is skipped; Kevin gets the email*

## Status

8 of 14 checks passed, 5 partly tested, 1 blocked. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p10).
