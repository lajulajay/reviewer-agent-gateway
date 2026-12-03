# Gemini reviewer policy: Gemini 4 Hydrogen

Workstream: 2026-12-02-gemini-hydrogen
Owner: Claude (2026-12-02, assigned by the user in this session)
Status: done
Branch: claude-gemini-hydrogen
Operational: no
Links: market-data-platform `workstreams/2026-11-25-perps-logger.md` (where the failure surfaced)

## Brief

On 2026-12-02 every Gemini review failed before any model call: the policy pins `gemini-3.8-flash-high` (hard) and
`gemini-3.8-flash-medium` (routine fallback), and `agy models` now offers only `gemini-4-hydrogen-{low,medium,high,
xhigh}` (diagnostic: market-data-platform `.collab/gemini-2026-12-02-perps-close-fix.diagnostic.json`). The policy
moves to `gemini-4-hydrogen-high` (hard) and `gemini-4-hydrogen-medium` (routine fallback); the 3.x rows stay as not
included. The selector's ID pattern accepts the `hydrogen` family and the `xhigh` effort. Hydrogen's `released_on`
is the date it was first seen. Assumes Hydrogen is included in the plan without AI credits (the quota preflight
still stops before credits).

## Decisions

- 2026-12-02, user, scope: update the Gemini policy to Hydrogen with a review. Quote: "Update policy via review
  (Recommended)". Supersedes: none.

## Reviews

| Round | Reviewer | Tier | Artifact | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| r01 | Codex API (`gpt-6.1-terra`) | routine; small policy change | `.collab/codex-2026-12-02-gemini-hydrogen.md` | ACCEPT (no findings) |

## Findings and conditions

| ID | Severity | Disposition | Status |
| :--- | :--- | :--- | :--- |

## Log

- 2026-12-02: policy, selector, tests and README updated; 155 unit tests and the wrapper smoke test pass. Codex r01
  ACCEPT with no findings. Committed to main (user-approved scope).
