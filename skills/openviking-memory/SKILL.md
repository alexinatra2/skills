---
name: openviking-memory
description: Retrieve OpenViking for possible prior project knowledge and evaluate durable facts after substantive repository work.
---

# OpenViking Memory

Use OpenViking as the only memory system.

## Retrieve

Before broad searching or asking, and before stating any fact about prior
decisions, preferences, conventions, deployment, or repository history, query
OpenViking first with `openviking_search` (deep semantic) or `openviking_find`
(fast). Do not rely on session memory or assumptions when OpenViking may hold
the fact.

Use repository scope by default. Current repository evidence wins.

## Evaluate

After substantive work, keep only verified, novel, durable, useful, atomic
facts not readily discoverable from the repository.

Exclude transient state, guesses, secrets, personal data, generated values,
logs, and code-derived details. Check for duplicates and conflicts. If nothing
qualifies, do not ask.

## Write

Before mutation, list all candidate memories with their exact subject, statement, scope, and action. Then present a single `question` for approval.

### Step 1: List candidates

Display each memory in a numbered list:

```
1. [subject] — [statement]
   Scope: [scope]
   Action: [remember/forget]

2. ...
```

Keep this section outside the question block to prevent opencode overflow.

### Step 2: Ask for approval

Use `question` with a simple approval prompt:

- Question: "Remember these memories?"
- Options: "Yes, remember all" | "No, skip" | [free text for revisions]

### Step 3: Execute

- "Yes" → call `openviking_remember` / `openviking_forget` with all approved facts
- "No" → skip
- Free text → revise candidates and repeat from Step 1
