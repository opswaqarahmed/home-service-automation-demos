# P02: Service landing pages and routing

[← Full system](../README.md)

Three landing pages whose forms tell the system which service the visitor wants.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel (funnels, forms, workflows, smart lists)

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Capture | Website visitor | P04 scoring and P06 nurture, through tags |

## Problem

One generic form mixes kitchens, bathrooms and basements, so someone has to read and sort every enquiry.

## How it works

![Architecture](images/architecture.png)

1. Each service page has its own form, so visitors never pick a project type.
2. A hidden spam-trap field is checked before routing.
3. The router sets the project type, assigns an estimator, tags the lead, alerts the owner and creates a task.
4. An unexpected trigger goes to a fallback person with an alert.

## Evidence

- Pages, forms, routing branches and lists were reviewed in the builder only. No form has been submitted and the workflow has never run.

![Kitchen landing page](images/landing-page.png)
*Kitchen landing page*

![Routing workflow](images/workflow.png)
*Routing workflow*

## Status

Built and reviewed in the builder, but never run. The pages are unpublished. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p02).
