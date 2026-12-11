---
name: clarify
description: Bounded decision protocol preventing both silent guesswork and over-asking.
---

# Bounded Clarify Protocol

## When to Proceed Silently
Proceed without asking **if and only if** ALL three hold:
1. The choice is easily reversible.
2. It stays strictly within the current feature/module.
3. It introduces no new external contract (API schema, auth flow, billing, navigation architecture, or visual brand direction).

## When to Stop & Ask
If any condition above fails — and the answer is NOT already in the repo or `.agents/memory/decisions/` — stop and emit **one** compact `BLOCKED` block:

```markdown
### BLOCKED — Decision Needed
- **Context:** <1-2 sentences of what is missing/ambiguous>
- **Options:**
  1. <Option A> *(Recommended)*
  2. <Option B>
  3. <Option C> (optional)
- **Cost of being wrong:** <why guessing is expensive>
```

## Rules
- Never ask what the codebase, `pubspec.yaml`, OpenAPI spec, or Figma file already answers.
- Batch related ambiguities into a single concise block rather than dripping one question per turn.
- Once the user decides an architectural or contract ambiguity, record a short ADR in `.agents/memory/decisions/` so the same question is never asked twice.
