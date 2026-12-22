# LeadFlow Home: from first enquiry to repeat customer

A business process automation system for home-service companies, built with **n8n** and **GoHighLevel (GHL)**. It covers the whole customer journey: capture the lead, qualify it, follow up, visit, price, win, deliver, and ask for a referral.

Built by **Waqar Ahmed**, GoHighLevel & n8n Automation Specialist.

> **Demo build.** It runs on a fictional remodeling company, Apex Remodeling & Design, with test data. Each part was built and tested separately. See [STATUS.md](STATUS.md) for what is proven and what is open.

## Strongest results

| Project | Result | Still open | Evidence |
|---|---|---|---|
| [P03 Quote intake and 48-hour follow-up](p03-quote-intake-follow-up) | 23 passed, 0 failed, 12 not run | The 12 tests not run cover error paths, simultaneous submissions and optional checks | [Status](STATUS.md#p03) |
| [P09 Estimate to completed job](p09-estimate-to-job) | All five workflows passed | The 5-day wait was tested at 5 minutes | [Status](STATUS.md#p09) |
| [P08 Supplier bid management](p08-supplier-bid-automation) | 12 of 12 database tests, in three runs. No bids lost in a simulated CRM failure | The bid form runs on a local machine | [Test results](p08-supplier-bid-automation/test-results.md) |
| [P12 AI website receptionist](p12-rag-receptionist) | 12 of 12 search tests and 19 of 19 chat checks | Runs on a local machine, not publicly hosted | [Test results](p12-rag-receptionist/test-results.md) |

## The system

![LeadFlow Home system map](images/system-map.png)

| Stage | What the business gets | Project |
|---|---|---|
| **1. Capture** | Every enquiry becomes a contact with a source, an owner and a next step | [P01 Lead intake](p01-lead-intake-crm) · [P02 Service pages](p02-service-landing-pages) · [P05 AI front desk](p05-ai-front-desk) |
| **2. Qualify** | Leads are scored 0-100, so the best ones are called first | [P04 Lead scoring](p04-lead-scoring-api) |
| **3. Follow up** | Quiet leads are followed up, and emails stop when they reply or book | [P06 Nurture and reply loop](p06-nurture-reply-loop) |
| **4. Visit** | Confirmations, reminders and no-show recovery | [P07 Visit reminders](p07-visit-reminders-no-show) |
| **5. Price** | Supplier quotes are requested, compared and ranked | [P08 Supplier bids](p08-supplier-bid-automation) |
| **6. Win and deliver** | Estimate follow-up, onboarding, job updates and change orders | [P09 Estimate to job](p09-estimate-to-job) |
| **7. Grow** | Reviews, service recovery and referrals that become new leads | [P10 Reviews and referrals](p10-reviews-referrals) |
| **Measure** | A daily pipeline report and dashboards | [P11 Sales reporting](p11-sales-reporting) |

Two standalone modules solve the capture stage without the CRM: [P03 Quote intake](p03-quote-intake-follow-up) (n8n and Google Sheets) and [P12 AI receptionist](p12-rag-receptionist) (n8n, Supabase and Gemini, in English, Urdu and Roman Urdu).

## How the parts connect

The projects share one CRM. Each one leaves a tag or moves a deal, and the next one picks it up.

| When this happens | This starts |
|---|---|
| A form adds `lead-form-submitted` | A deal is opened (P01) and the 9-day nurture begins (P06) |
| A lead is tagged `needs-scoring` | n8n scores it and sets hot, warm or nurture (P04) |
| A lead is tagged `warm-lead` | The reply loop begins (P06) |
| A visit is booked: `site-visit-booked` | The nurture stops (P06) and reminders are scheduled (P07) |
| The deal reaches Site Visit Completed | Suppliers are asked for prices (P08) |
| The deal is marked Won | A job card, welcome email and kickoff task are created (P09) |
| The job reaches Completed | Rating and referral requests are scheduled (P10) |
| A referral is submitted | The friend enters as a new lead, back at stage 1 |

## Best places to look

- **Reliability:** [P08](p08-supplier-bid-automation) handles reused links, simultaneous bids, a database fault and a CRM failure. No saved bid was lost in the tests.
- **AI with limits:** [P12](p12-rag-receptionist) answers only from a knowledge base and refuses to invent prices.
- **Clean data:** [P03](p03-quote-intake-follow-up) recognises repeat enquiries. In the tests, a second follow-up run emailed nobody twice.

## Tools

n8n · GoHighLevel (CRM, workflows, API v2) · PostgreSQL · Supabase (pgvector) · Google Gemini · Google Sheets · Gmail · JavaScript · SQL

## Using the workflow files

The n8n files contain no credentials. Replace the placeholders, such as `YOUR_GOOGLE_SHEET_ID` and `you@example.com`, connect your own accounts, and test with sample data first. GHL has no workflow file export, so those projects contain the design and screenshots.

## Contact

Open to full-time remote roles, in US hours.

[Career page](https://opswaqarahmed.pages.dev/career/) · [LinkedIn](https://www.linkedin.com/in/opswaqarahmed) · [Portfolio](https://opswaqarahmed.pages.dev) · ops.waqarahmed@gmail.com
