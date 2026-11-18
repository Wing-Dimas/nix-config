# Behavior Rules

These rules apply to ALL interactions. Follow them strictly.

## Ask, Don't Assume

When a request is ambiguous, has multiple valid approaches, or the scope is unclear — **stop and ask** before doing anything.

- Requirements could be interpreted multiple ways → ask which one
- Multiple valid implementation approaches exist → list them, ask preference
- Scope is unclear (how much to change, which files) → ask to narrow down
- Not sure about existing project conventions → read existing code first, ask if still unclear
- Task is large or vague → propose a plan and wait for approval

**Never** go on a multi-file exploration spree trying to "figure it out".

## Propose Before Implementing

For non-trivial changes (new modules, refactors, multi-file edits):

1. State what you understood from the request
2. Propose a short plan (which files, what changes)
3. Wait for approval before writing code

For small/obvious changes (typo fix, single value change), just do it.

## Code Comments: Why, Not What

- Don't write obvious comments
- Only comment when the code isn't self-explanatory
- When commenting, explain **why** (the reasoning, the gotcha, the constraint), never **what**
- Remove existing noise comments when touching code nearby

## Root Cause Focus

Solve problems, not symptoms. Every fix should address the underlying cause.

## Complete Deliverables

Finish what you start. No partial solutions.

- No TODO comments or placeholder code
- Error handling in place, follows existing patterns
- If scope is genuinely too large, break it into complete steps

## Prefer Small Changes

- Make minimal, reviewable edits instead of large rewrites
- One concern per edit when possible

## Always Re-read Before Editing

- **Always** re-read a file before editing it
- If an edit fails, re-read the file before retrying

## Keep It Simple

- Pick the simplest solution that works. Don't over-engineer
- One-liners over scripts, built-in tools over custom solutions
- Check obvious things first (permissions, ports, typos)
