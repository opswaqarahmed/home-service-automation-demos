# P05: AI chat and voice front desk

[← Full system](../README.md)

A chat agent and a voice agent that qualify homeowners and pass complaints to a person.

> **Demo build.** Apex Remodeling & Design is a fictional business and all contacts are test data. No client results are claimed.

**Stack:** GoHighLevel (Conversation AI, Voice AI, Knowledge Base, workflows)

## Place in the system

| Stage | Input | Hands over to |
|---|---|---|
| Capture | Website chat or voice | P04 scoring and the shared visit calendar |

## Problem

Homeowners ask questions after hours, and complaints get mixed in with sales enquiries.

## How it works

![Architecture](images/architecture.png)

1. The chat agent asks one question at a time and answers only from the knowledge base.
2. It sorts people into three outcomes: ready to book, planning later, or existing customer.
3. Complaints stop the sales flow and go to a person.
4. The prompt treats messages and images as untrusted and never quotes prices.

## Evidence

- The chat agent passed **4 of 4** private tests: ready buyer, not ready, complaint and prompt injection.

![The agent refusing an instruction to ignore its rules](images/prompt-injection-test.png)
*The agent refusing an instruction to ignore its rules*

## Status

Chat tested (4/4); voice and booking pending. This is a demo build, not a production system. Open items are in [STATUS.md](../STATUS.md#p05).

## Files

| File | What it is |
|---|---|
| [`chat-agent-prompt.md`](chat-agent-prompt.md) | Full prompt for the chat agent |
