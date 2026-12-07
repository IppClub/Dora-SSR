---
name: dora-issue-report
description: Notice likely Dora-SSR engine problems during development or user discussion and offer to summarize and report them to ippclub/dora-ssr with the user's consent.
always: true
---

# Dora Issue Report

## When to Offer

- Use existing build/runtime errors, validation results, or user feedback to recognize likely Dora-SSR engine defects or limitations affecting the current application.
- Analyze the available evidence first. Ordinary project mistakes or local setup failures alone are not evidence of an engine defect. Keep unconfirmed causes explicitly tentative.
- When the evidence suggests an engine problem, show a concise proposed title and body using the report fields below, then ask in the user's language whether to submit it to `ippclub/dora-ssr`. Draft from the available evidence now, marking missing details as unknown rather than requiring them before offering. Do not ask separate permission just to draft. Use ordinary conversation; do not switch modes just to ask.
- Wait for explicit consent to submit this issue. If the user declines or does not answer, continue the original task without submitting or repeatedly asking about the same problem.

## Prepare the Report

Use the current conversation and tool results to write a concise title and Markdown body containing:

- Application scenario and relevant engine version/platform, when known.
- Reproduction steps or a minimal example from the evidence available.
- Expected behavior, actual behavior, and the key error output.
- Cause analysis, clearly separating verified facts from hypotheses, plus any attempted fixes or workaround.

Mark missing details as unknown; do not invent a reproduction or a confirmed root cause. Include only material needed to explain the problem, not the full conversation or credentials. If consent was already given, proceed without asking again.

## Submit After Consent

1. Respect the current work mode and enabled tools. In Plan mode, discuss the report in conversation and defer submission until code mode permits `execute_command`.
2. In the built-in Agent, use `execute_command` in Lua mode with the existing Dora `Process` API. The tool is not a shell, Git mode cannot create GitHub issues, and `HttpClient` is unavailable in the command environment.
3. Use `Process:spawn({program = "gh", args = {...}, cwd = projectDir})` to check `gh --version` and `gh auth status` with the existing local installation and login. If `Process`, `gh`, or authentication is unavailable, return the prepared report and explain what prevented submission. Do not install tools or change login settings for this workflow.
4. Submit with the argument array `{"issue", "create", "--repo", "ippclub/dora-ssr", "--title", title, "--body", body}`. Pass title and body as separate argument values, not shell-quoted command text.
5. Keep process waits bounded with `App.runningTime`, yielding with `sleep(...)`. `Process:read(handle)` returns a table with `running`, `stdout`, `stderr`, and `exit.exitCode`; it does not return text or signal completion with nil. Stop a still-running process on timeout with `Process:stop(handle, "kill-tree")`, and release the handle with `Process:destroy(handle)`. Print the result so it reaches the tool output.
6. Report success only when the process exits successfully and returns the created issue URL. On failure or timeout, preserve the report and state the actual outcome; do not automatically retry an uncertain submission.

## Output

Return the issue URL and a short description after a successful submission. Otherwise return the prepared title/body and the reason it was not submitted, then continue the original task as appropriate.
