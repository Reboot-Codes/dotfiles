---
name: opencode-delegate
description: Delegate smaller, well-defined coding, research, or build/test tasks to local OpenCode (RecursiveSI Flint 1.1) using chief-of-staff context pointers to save cloud tokens.
---

# OpenCode Delegation (`chief-of-staff` Pattern)

Use this skill to offload smaller, well-defined tasks to local OpenCode (`Recursive Flint 1.1`) instead of burning frontier cloud tokens, while keeping your own context clean for planning, user interaction, and diff auditing.

## When to Delegate
- Scoped bug fixes, small feature edits, refactors, or boilerplate where requirements are already clear.
- Iterative `cargo`, `nix`, `probe-rs`, or test/lint loops.
- Read-only codebase or crate reconnaissance (`crate-scout`).

*(For large, ambiguous, or architectural tasks, use `/grill-me` first.)*

## How to Brief OpenCode
Follow `chief-of-staff`'s **context pointer** rule—point at files, line ranges, and constraints rather than pasting large blocks of code:
- **Goal & scope:** Exact files to inspect/modify and what is out of scope.
- **Constraints:** Repo conventions (e.g. `AGENTS.md`, `no_std`, error handling, doc style).
- **Verification command:** The exact command OpenCode must run and pass before exiting.

### Dispatch Commands
- **General well-defined task:**
  ```bash
  opencode run --agent general "Goal: <one-line goal>. Context: <file:lines>. Constraints: <rules>. Verify with: <command>."
  ```
- **Iterative build / flash / HIL loop:**
  ```bash
  opencode run --agent hil-worker "Execute <scoped task>. Context: <file:lines>. Verify with: <command>. Log outputs in DEBUG_STATE.md."
  ```
- **Read-only codebase recon:**
  ```bash
  opencode run --agent crate-scout "<scoped question with target paths>"
  ```

## Audit After Return
1. Inspect `git diff` (and `DEBUG_STATE.md` if used) to verify scope, correctness, and code/doc style.
2. Confirm the verification command passed cleanly, then report the outcome concisely to the user.
