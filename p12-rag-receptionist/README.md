# P12: RAG knowledge base and website receptionist

[← Full system](../README.md)

A website chat agent that answers only from a company knowledge base, in English, Urdu and Roman Urdu.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** n8n, Supabase (pgvector), Google Gemini, JavaScript, SQL

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Capture (AI receptionist) | Website chat | Follow-up requests in Supabase. Standalone: not linked to the CRM flow |

## Problem

Website visitors want quick answers, but a chatbot that invents prices or policies creates risk.

## How it works

```mermaid
flowchart TB
    subgraph Load["Knowledge-base workflow"]
        A[13 text sections] --> B[Gemini embeddings] --> C[(Supabase pgvector)]
    end
    subgraph Chat["Receptionist workflow"]
        D[Website chat] --> E[AI agent: Gemini and chat memory] --> F[Reply to visitor]
        E --> G[(Follow-up requests in Supabase)]
    end
    E <-->|search| C
```

1. Company facts are split into 13 sections, embedded with Gemini and stored in Supabase.
2. For each company question, the agent searches the knowledge base before it answers.
3. It gives no prices, guarantees or unconfirmed policies, and offers a follow-up instead.
4. If someone wants a person, it collects a name and email and saves the request.

## Evidence

- Knowledge search: **12 of 12** questions found the right section.
- Chat: **19 of 19** checks passed, including Urdu, Roman Urdu, card details and an attempt to override the rules.
- Four earlier rounds had failures. Each failure and its fix is in [test-results.md](test-results.md).

![A Roman Urdu question answered in Roman Urdu](images/chat-roman-urdu.png)
*A Roman Urdu question answered in Roman Urdu*

![Automated check of the knowledge search](images/search-check.png)
*Automated check of the knowledge search*

## Status

Search 12/12, chat 19/19. Everything runs on `localhost`; it is not publicly hosted. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p12).

## Files

| File | What it is |
|---|---|
| [`workflows/knowledge-base.json`](workflows/knowledge-base.json) | Loads and checks the knowledge base (11 nodes) |
| [`workflows/website-receptionist.json`](workflows/website-receptionist.json) | Chat agent and demo page (11 nodes) |
| [`database/setup.sql`](database/setup.sql) | Tables and the vector search function |
| [`knowledge-base.md`](knowledge-base.md) | The text loaded into Supabase |
| [`system-prompt.md`](system-prompt.md) | Full agent prompt |
| [`test-results.md`](test-results.md) | All questions, answers and fixes |

## Setup

1. Run `database/setup.sql` in Supabase.
2. Import both workflows and connect your own Supabase and Gemini credentials.
3. Run the knowledge-base workflow, then open the demo page from the receptionist workflow.
