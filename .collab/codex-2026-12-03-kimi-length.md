# Codex review

Owner: claude
Wrapper revision: e80f0c847fa728003c98014c9068036831a6b3b9
Route: api
Requested model: routine
Selected model: gpt-6.1-terra
Reasoning effort: medium
Resolved model(s): gpt-6.1-terra
Usage: {"input_tokens":7256,"output_tokens":1742}
API cost: $0.015966 (ledger committed $3.552888 of $18.0 cap)

F1 [major]: Existing chat-completions policies can regress: `reasoning_effort` was previously loaded but not sent, so a policy with `kimi-k2.6` and an effort value could previously work and now receive an HTTP 400. The marker has already been created, so the wrapper cannot fail over. The checked-in Kimi tiers are correctly configured, but the generic request builder has no compatibility guard for other policies.

F2 [minor]: The added tests check effort forwarding with a synthetic policy and inspect the checked-in Kimi configuration separately, but do not build requests from both checked-in tiers or exercise the spend-cap boundary at 64,000 tokens. The length test also does not check that reply-controlled text is absent from diagnostics and metadata.

C1: Audit and migrate existing chat-completions policies, or add a compatibility mechanism that prevents previously ignored effort settings from being sent to unsupported models.

C2: Add tests that build both checked-in Kimi requests, verify reservation and refusal at the enlarged cap boundary, and check the length diagnostic against reply-controlled text.

The bound calculation itself uses the configured 64,000-token ceiling: output alone reserves $0.64 for hard and $0.256 for routine, plus the input bound. The new `length` message is fixed text; the pre-existing fallback for other finish reasons can still include server-derived values.

ATTESTATION: all actionable findings and conditions are labeled.
VERDICT: ACCEPT WITH CONDITIONS