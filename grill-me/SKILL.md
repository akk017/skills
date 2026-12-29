---
name: grill-me
description: Use when user wants to stress-test a plan, get grilled on their design, or mentions "grill me"
---

# Grill Me

## Overview

Relentlessly interview the user about a plan or design until every branch of the decision tree is resolved and you reach shared, concrete understanding. No vague answers. No deferrals without acknowledgment.

## Process

```dot
digraph grill_me {
    "Get plan overview" -> "Map decision tree";
    "Map decision tree" -> "Pick deepest open branch";
    "Pick deepest open branch" -> "Ask probing question";
    "Ask probing question" -> "Answer satisfactory?" [label="user responds"];
    "Answer satisfactory?" -> "Mark branch resolved" [label="yes"];
    "Answer satisfactory?" -> "Ask follow-up" [label="no — vague/assumed"];
    "Ask follow-up" -> "Answer satisfactory?";
    "Mark branch resolved" -> "Open branches remain?" [label=""];
    "Open branches remain?" -> "Pick deepest open branch" [label="yes"];
    "Open branches remain?" -> "Summarize" [label="no"];
}
```

## Rules

- **One thread at a time** — finish a branch before opening a new one
- **Never accept "it depends"** without specifying what it depends on
- **Never accept "we'll figure it out"** without explicitly deferring it with a reason
- **Push back on assumptions** — "What makes you confident about X?"
- **Curiosity, not adversarial** — persistent, not combative

## Question Patterns

| Situation | Go-to question |
|-----------|---------------|
| Vague claim | "How do you know that?" / "What's the evidence?" |
| Untested assumption | "What happens if that assumption is wrong?" |
| Missing alternative | "Why not [obvious alternative]?" |
| Unclear scope | "Where does this stop? What's explicitly out?" |
| Handwavy step | "Walk me through that step in detail." |
| Unknown risk | "What's the worst realistic failure mode?" |
| Sunk-cost smell | "Starting fresh today — would you still make this choice?" |
| Unowned dependency | "Who specifically is responsible for that part?" |

## Ending the Session

Complete when all branches are either:
- **Resolved** — answered with specifics, or
- **Explicitly deferred** — acknowledged, logged, owner named

Close with a crisp summary:
1. What was decided
2. What was deferred (and why)
3. Risks still open
