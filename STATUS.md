# Status and open items

What has been proven, and what is left before each part could be used by a real business. Last updated 20 December 2026.

Each project was tested separately. **The full chain from first enquiry to referral has not yet been run in one go.** All data is test data.

<a id="p01"></a>

## P01: Lead intake and CRM

**Proven**

- The **Kitchen** path passed end to end on 8 December 2026: contact, tags, deal, assignment, task and both emails.

**Open**

- Bathroom, Basement and General routes are built but not tested.
- Booking and won/lost routing are not verified.
- Intake and routing run in parallel, so the task could be created before someone is assigned.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p02"></a>

## P02: Service landing pages and routing

**Proven**

- Pages, forms, routing branches and lists were reviewed in the builder only.

**Open**

- **No form has been submitted and the workflow has never run.**
- Pages are unpublished and no domain is connected.
- The spam check reads a saved contact field, so an old value could affect a later enquiry.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p03"></a>

## P03: Quote intake and 48-hour follow-up

**Proven**

- **23 passed, 0 failed, 12 not run** (35 planned tests, 9 December 2026).
- All five service routes were correct.
- 17 emails expected, 17 sent, 17 received.
- A second follow-up run sent nothing twice.

**Open**

- The 12 tests not run cover error paths, simultaneous submissions and optional checks.
- The schedule has not fired on its own.
- A follow-up could repeat if the sheet update fails after the email is sent.
- Simultaneous submissions from one email could create two rows.

<a id="p04"></a>

## P04: Lead scoring through the GoHighLevel API

**Proven**

- The scoring code passed **19 of 19 offline tests**, including tier boundaries and missing values.

**Open**

- **There has been no live run.** The 30 live tests are planned only.
- Polling means a delay of up to 5 minutes.
- Overlapping runs could score a lead twice.

<a id="p05"></a>

## P05: AI chat and voice front desk

**Proven**

- The chat agent passed **4 of 4** private tests: ready buyer, not ready, complaint and prompt injection.

**Open**

- **The voice agent, bookings and workflow effects are not tested.**
- Both agents are off or in draft.
- A prompt alone cannot guarantee protection against prompt injection.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p06"></a>

## P06: Email nurture and reply loop

**Proven**

- The three-pass loop, booking exit, duplicate entry and opt-out tests passed on 13 December 2026, using shortened waits.
- **One test failed first:** a follow-up went out after the person had replied. Turning on Stop on response fixed it, and the rerun passed.

**Open**

- Unsubscribing mid-sequence was not tested, and the first-day overlap test was partial.
- The real 24-hour and multi-day waits have not been run.
- The emails need a postal address before real use.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p07"></a>

## P07: Visit reminders and no-show recovery

**Proven**

- Booking, confirmation, the 24-hour reminder and all three outcomes passed on 13 December 2026.
- **One test failed first:** the no-show task was skipped because the contact had no owner. It was reassigned and passed.

**Open**

- The 2-hour reminder was tested with a 5-second wait, not at its real time.
- Visits that staff create by hand get no reminders.
- Every no-show task goes to one person.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p08"></a>

## P08: Supplier quote requests and bid comparison

**Proven**

- Database logic: **12 of 12** tests, on three runs.
- Two submissions at the same moment produced one saved bid.
- During a simulated database fault nothing was saved, and the same link worked afterwards.
- During a simulated CRM failure no bids were lost, and the next run updated the record.
- Full list: [test-results.md](p08-supplier-bid-automation/test-results.md).

**Open**

- The form runs on `localhost`, so outside suppliers cannot open it yet.
- There is no rate limiting, bot protection or database backup.
- n8n connects as the database owner, which is more access than it needs.
- n8n's own history can show raw link tokens to people who can sign in to it.
- Alerts for duplicate bids and for five failed syncs have never fired.
- For full-home projects, the lowest quote compares different trades with each other.

<a id="p09"></a>

## P09: Estimate to completed job

**Proven**

- **All five workflows passed** on 19 December 2026, as did the walkthrough booking.

**Open**

- The 5-day wait was tested at 5 minutes.
- Two workflows had wording changes after their test and were not run again.
- Payments and invoicing are out of scope. A person marks the deal as won.
- An approved change order does not update the job value.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p10"></a>

## P10: Reviews, referrals and past-client offers

**Proven**

- **8 of 14 checks passed, 5 were partly tested and 1 is blocked** (19 December 2026).
- An opted-out contact received no email in the four workflows tried.

**Open**

- Waits were skipped to save time.
- The 20-row past-client file was not imported.
- The review link is a sample, and the emails need a postal address.
- It is not proven that the unsubscribe link sets the opt-out status.
- GoHighLevel has no workflow file export, so this folder has the design and evidence, not an importable file.

<a id="p11"></a>

## P11: Daily sales report and dashboards

**Proven**

- **13 of 23 checks passed, 5 were partial, 2 failed, 2 were not tested and 1 did not apply.**
- The report and the dashboard matched: 66 deals, 35 open, 23 won, 8 lost.
- The seeder created 58 records, skipped 1 duplicate and rejected 1 invalid row.

**Open**

- **Failed:** the error-alert email was not delivered on its only recorded run.
- **Failed:** margin is not calculated, because the specification had no cost data or formula.
- The 8 AM schedule is off and has not run on its own.
- The cleanup's delete step has not been run.
- All revenue figures are made-up demo data.

<a id="p12"></a>

## P12: RAG knowledge base and website receptionist

**Proven**

- Knowledge search: **12 of 12** questions found the right section.
- Chat: **19 of 19** checks passed, including Urdu, Roman Urdu, card details and an attempt to override the rules.
- Four earlier rounds had failures. Each failure and its fix is in [test-results.md](p12-rag-receptionist/test-results.md).

**Open**

- Everything runs on `localhost`. It is not publicly hosted.
- The workflow files have not been test-imported into a second n8n.
- There is no photo upload or team email alert.
- AI answers vary, so retest after any change to the prompt or model.
