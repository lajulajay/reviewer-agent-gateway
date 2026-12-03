# Kimi reviews ending at the output limit

Workstream: 2026-12-03-kimi-length
Owner: Claude (2026-12-03, assigned by the user in this session)
Status: done
Branch: claude-kimi-length
Operational: no
Links: market-data-platform `.collab/kimi-2026-12-02-perps-close-fix.diagnostic.json` (latest failure)

## Brief

5 of 12 Kimi API calls in the Moonshot ledger were rejected with `finish_reason 'length'` (3 routine `kimi-k2.6`,
2 hard `kimi-k3.1-pro`), costing the full reserved bound each time. Moonshot's docs (platform.kimi.ai thinking-model
guide and chat API, read 2026-12-03) say reasoning tokens count toward `max_tokens`; K3 takes top-level
`reasoning_effort` (low/high/max, default max) and K2.6 has no effort control (only `thinking` on/off). The gateway
sent no effort on chat-completions, so hard calls ran at max, and both tiers allowed only 32,000 output tokens.

Fix: chat-completions requests send the tier's `reasoning_effort` when set; the Kimi hard API tier sets `high`; the
routine tier sets none (K2.6 would reject it); both tiers allow 64,000 output tokens (reservation bound per call
rises to about $0.64 hard and $0.26 routine plus input, under the $10 cap); a length stop names the policy fix.

## Decisions

- 2026-12-03, user, scope: fix the Kimi gateway issue. Quote: "address the Kimi gateway issue". Supersedes: none.

## Reviews

| Round | Reviewer | Tier | Artifact | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| r01 | Codex API (`gpt-6.1-terra`) | routine | `.collab/codex-2026-12-03-kimi-length.md` | ACCEPT WITH CONDITIONS |
| r02 | Codex API (`gpt-6.1-terra`) | routine; follow-up | `.collab/codex-2026-12-03-kimi-length-r02.md` | ACCEPT (all r01 items resolved) |

## Findings and conditions

| ID | Severity | Disposition | Status |
| :--- | :--- | :--- | :--- |
| R01-F1 | major | verified r02 | resolved |
| R01-F2 | minor | verified r02 | resolved |
| R01-C1 | condition | verified r02 | resolved |
| R01-C2 | condition | verified r02 | resolved |

## Log

- 2026-12-03: cause found from the ledger and Moonshot docs; fix and tests written; 158 unit tests and the wrapper
  smoke test pass.
- 2026-12-03: Codex r01 ACCEPT WITH CONDITIONS; added the `effort_param` opt-in (chat-completions effort refused
  before sending unless declared; only the Kimi policy uses chat-completions) and the requested tests; Codex r02
  ACCEPT. 160 unit tests and the smoke test pass. Committed to main (user-approved scope).
