# P07: Visit reminders and no-show recovery

[← Full system](../README.md)

Confirms site visits, sends reminders, and follows up on completed, missed and cancelled visits.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel (calendars, workflows, pipeline)

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Visit | Bookings on the shared calendar | P08, by moving the deal to Site Visit Completed |

## Problem

A forgotten visit wastes an estimator's time, and no-shows are rarely chased the same day.

## How it works

![Architecture](images/architecture.png)

1. A booking sends a confirmation with a short preparation checklist.
2. Reminders go out 24 hours and 2 hours before the visit.
3. When staff mark the outcome, the right branch runs: thank-you, reschedule email or cancellation note.
4. A no-show also creates a call-back task.

## Evidence

- Booking, confirmation, the 24-hour reminder and all three outcomes passed on 13 December 2026.
- **One test failed first:** the no-show task was skipped because the contact had no owner. It was reassigned and passed.

![Full reminder run, using temporary 5-second waits](images/reminder-run-log.png)
*Full reminder run, using temporary 5-second waits*

## Status

Main paths tested; 2-hour reminder tested with a shortened wait. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p07).
