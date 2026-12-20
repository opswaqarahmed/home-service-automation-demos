# P06: Email nurture and reply loop

[← Full system](../README.md)

A 9-day email sequence, plus a follow-up loop that stops when the homeowner replies.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel (workflows, email)

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Follow up | New-enquiry and warm-lead tags from P01, P02 and P04 | Stops when P07 records a booked visit |

## Problem

Some leads get no follow-up, while others keep getting emails after they have already replied or booked.

## How it works

![Architecture](images/architecture.png)

1. The nurture sends four emails over nine days and ends when a visit is booked.
2. The loop sends one offer and waits 24 hours for a reply.
3. With no reply, it sends up to three follow-ups and one closing email, then stops.
4. Anyone opted out of email is stopped before the first message.

## Evidence

- The three-pass loop, booking exit, duplicate entry and opt-out tests passed on 13 December 2026, using shortened waits.
- **One test failed first:** a follow-up went out after the person had replied. Turning on Stop on response fixed it, and the rerun passed.

![Rerun after the fix: the reply removes the contact from the sequence](images/reply-stops-sequence.png)
*Rerun after the fix: the reply removes the contact from the sequence*

## Status

Main paths tested with shortened waits. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p06).
