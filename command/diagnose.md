---
name: diagnose
description: Root-cause analysis before action. Forces Claude to diagnose a problem, explain why it happened, assess confidence, and get approval before writing any code.
---

# Diagnose Skill

Forces a structured diagnostic process before any code changes are made. Claude must understand the problem, explain the root cause, account for why it wasn't caught earlier, and get explicit approval before touching a single line of code.

## Why This Exists

Claude has a pattern of:
- Jumping to fixes without understanding the problem
- Adding complexity to solve problems that don't exist
- Iterating on broken foundations instead of questioning assumptions
- "Fixing" symptoms while creating new bugs elsewhere

This skill breaks that cycle by making diagnosis a mandatory, separate phase from implementation.

## Workflow

```
User reports problem
        |
        v
   Phase 1: INVESTIGATE (no code changes)
        |
        v
   Phase 2: EXPLAIN (root cause + why it wasn't caught)
        |
        v
   Phase 3: ASSESS (confidence + blast radius)
        |
        v
   User approves? --NO--> Back to Phase 1
        |
       YES
        |
        v
   Phase 4: IMPLEMENT (minimal, targeted fix)
```

## Rules

### ABSOLUTE RULE: No code changes during Phases 1-3.
Not a single line. No "quick fixes". No "while I'm here" improvements. No edits, no writes, no file modifications. READ ONLY until the user explicitly approves the diagnosis and says to proceed.

### Phase 1: INVESTIGATE

Read the code. Trace the execution path. Understand what's happening and why.

Required steps:
1. **Reproduce the understanding** — Read the relevant code and trace the exact execution flow that produces the bug. Don't guess. Follow the code path line by line.
2. **Identify what changed** — If this worked before and now doesn't, find exactly what changed. Use git diff, git log, or read recent modifications.
3. **Check for collateral damage** — Look at what else the broken code touches. Are there other features that might also be affected by the same root cause?
4. **Map the dependency chain** — What depends on the broken code? What does the broken code depend on? Where does the real problem originate vs where does the symptom appear?

Do NOT:
- Assume you know the answer before reading the code
- Blame external factors without evidence
- Skip tracing the actual execution path
- Propose solutions during this phase

### Phase 2: EXPLAIN

Present the diagnosis to the user. This must include:

1. **What's happening** — Describe the symptom in concrete terms
2. **Why it's happening** — The root cause, traced through the code with file paths and line numbers
3. **The causal chain** — Step by step, how does the root cause produce the symptom? e.g., "A calls B, B sets X to true, X being true causes C to skip, C skipping means D never fires"
4. **Why it wasn't caught before** — Be honest. Was it:
   - A wrong assumption? (What was assumed, and why was it wrong?)
   - Added complexity that wasn't needed? (Why was it added?)
   - A fix that created a new problem? (What was the original fix trying to solve?)
   - Insufficient testing? (What test would have caught this?)
5. **Collateral damage** — List any other features or behaviors that are also affected by the same root cause

Format the explanation clearly. The user should be able to understand the problem without reading the code themselves.

### Phase 3: ASSESS

Before proposing any fix, state:

1. **Confidence level** — How certain are you this is the root cause? (High/Medium/Low)
   - **High**: You traced the exact code path and can explain every step
   - **Medium**: You identified the likely cause but haven't verified every step
   - **Low**: You have a theory but there could be other factors
2. **Proposed fix** — Describe what you would change, in plain English. No code yet.
3. **What the fix will NOT touch** — Explicitly state what stays the same
4. **Blast radius** — What other features could be affected by this fix? What should be tested after?
5. **Is this the simplest fix?** — Could the problem be solved by removing code rather than adding it? Could it be solved by reverting a previous change? The simplest fix is almost always the right one.

Then STOP and wait for the user to approve.

### Phase 4: IMPLEMENT (only after approval)

Apply the fix. Follow these rules:
- **Minimal changes only** — Change the least amount of code possible to fix the problem
- **Remove before adding** — If the fix involves removing unnecessary code, prefer that over adding new code
- **One fix at a time** — Don't bundle other improvements or refactors
- **Verify the fix doesn't break the things listed in blast radius** — Test or at minimum re-read the affected code paths
- **Rebuild and deploy** if applicable

After implementing, report:
- What was changed (with file paths and line numbers)
- What was tested/verified
- What the user should manually check

## Anti-Patterns This Skill Prevents

| Anti-Pattern | How /diagnose Prevents It |
|-------------|---------------------------|
| "Let me just try this quick fix" | No code changes until Phase 4 |
| Adding complexity to solve non-problems | Phase 3 asks "is this the simplest fix?" and "could this be solved by removing code?" |
| Fixing symptoms instead of root causes | Phase 2 requires tracing the full causal chain |
| Fixes that break other things | Phase 3 requires explicit blast radius assessment |
| Repeating the same failed approach | Phase 2 requires explaining why previous attempts failed |
| Assuming instead of investigating | Phase 1 requires reading actual code, not guessing |
| "It should work because the code looks right" | Phase 1 requires tracing the execution path, not reading code in isolation |

## Example Invocation

```
/diagnose
The snap guidelines stopped working in the slide editor and clicking
text inside a rectangle always selects the rectangle even after
sending it to back.
```

Claude would then:
1. Read the relevant event handlers and the recent changes
2. Trace why snap guidelines fire (or don't) and why hit detection selects the wrong element
3. Explain the root cause with line numbers
4. Assess confidence and propose the minimal fix
5. Wait for approval before writing any code

## Now: Begin Diagnosis

Read the user's problem description (passed as $ARGUMENTS or the message following `/diagnose`) and begin Phase 1: INVESTIGATE. Remember — READ ONLY. No code changes until Phase 4.
