# Gemini API route

Workstream: 2026-12-22-gemini-api-route
Owner: Claude (2026-12-22, assigned by the user in this session)
Status: active
Branch: gemini-api-route
Operational: no
Links: [README](../README.md)

## Brief

Gemini reviews ran only on the Antigravity plan quota, which fell below the 15% floor three times between 2026-11-17
and 2026-12-17. Add a paid Gemini API route beside it, reusing `api-call.py` (Keychain key, reserve-then-settle
ledger, spend cap), and keep Antigravity selectable. Copilot is unchanged: its subscription runs through 2026-12-31.

Facts read from Google's docs on 2026-12-22 (aistudio.google.com/docs): `gemini-4-hydrogen` is stable; $1.50/$7.50 per
1M tokens, output including thinking; at most 65,536 output tokens per reply; paid-tier prompts are not used to
improve products; `alt=sse` is documented; `store` "takes precedence over the project-level logging config", which is
on by default for new projects. The rest was confirmed by live calls (see Log): `x-goog-api-key` is
accepted, thinking counts toward `maxOutputTokens`, and candidate and thought counts are additive.

## Decisions

- 2026-12-22, user, scope: add the API route and keep Antigravity. Quote: "yes build the Gemini API route, while retaining Antigravity". Supersedes: none.
- 2026-12-22, user, Copilot: no roster change yet. Quote: "Copilot subscription runs through Dec 31st, so don't remove it yet". Supersedes: none.

## Reviews

| Round | Reviewer | Tier | Artifact | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| r01 | Codex API (`gpt-6.1-sol`) | hard | `.collab/codex-2026-12-22-gemini-api-route-r01.md` | REJECT |
| r02 | Codex API (`gpt-6.1-terra`) | routine; follow-up | `.collab/codex-2026-12-22-gemini-api-route-r02.md` | REJECT |
| r03 | Codex API (`gpt-6.1-terra`) | routine; follow-up | `.collab/codex-2026-12-22-gemini-api-route-r03.md` | ACCEPT WITH CONDITIONS |
| r04 | Codex API (`gpt-6.1-terra`) | routine; follow-up | `.collab/codex-2026-12-22-gemini-api-route-r04.md` | ACCEPT WITH CONDITIONS |
| r06 | Gemini (Antigravity, `gemini-4-hydrogen-high`) | hard; escalation | `.collab/gemini-2026-12-22-gemini-api-route-r06.json` | ACCEPT |

r05 (`.collab/codex-2026-12-22-gemini-api-route-r05.diagnostic.json`) reached Codex but its reply had no verdict line and
was refused by the gateway's validator. It counts as the fifth round, so r06 went to Gemini.

## Findings and conditions

| ID | Severity | Disposition | Status |
| :--- | :--- | :--- | :--- |
| R01-F1 | major | verified r02 | resolved |
| R01-F2 | major | verified r02 | resolved |
| R01-C1 | condition | verified r04 | resolved |
| R01-C2 | condition | verified r06 | resolved |
| R02-F1 | major | verified r03 | resolved |
| R02-C1 | condition | verified r06 | resolved |
| R03-C1 | condition | verified r06 | resolved |
| R04-C1 | condition | verified r06 | resolved |

## Log

- 2026-12-22: route, tests and docs written on the branch.
- 2026-12-22: Codex r01 REJECT: the policy-file override could select the paid route (now refused). r02 REJECT:
  incomplete usage could understate spend (now keeps the full reservation). r03 ACCEPT WITH CONDITIONS; only the live
  call is open. A dummy-key probe showed the endpoint reads `x-goog-api-key`. 166 unit tests and the smoke test pass.
- 2026-12-22, user: "key stored, run the test calls and commit if they pass".
- 2026-12-22: live calls. Limit 200 and limit 4,000 both ended MAX_TOKENS with 200 and 4,000 thinking tokens and no
  answer; a short prompt ended STOP with 53 prompt + 46 answer + 169 thinking = 268 total. One review through the
  production `api-call.py` was accepted: 523 in, 2,992 out, $0.250658 reserved, $0.023225 settled. Ledger total $0.056603.
- 2026-12-22: Codex r04 asked for that production-path settlement; Gemini r06 ACCEPT, all conditions resolved.
