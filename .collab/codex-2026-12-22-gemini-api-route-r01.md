# Codex review

Owner: claude
Author models: claude-opus-5.6, claude-opus-5.5
Wrapper revision: 9a9fc301c46c6a27c4d40aa93966c4253b07529c
Route: api
Requested model: hard
Selected model: gpt-6.1-sol
Reasoning effort: high
Resolved model(s): gpt-6.1-sol
Usage: {"input_tokens":27413,"output_tokens":8097}
API cost: $0.135796 (ledger committed $4.352132 of $18.0 cap)

F1 [major]: `gemini-review.sh` lets an environment variable enable paid calls despite the committed policy. With the committed policy set to `"route":"subscription"`, copy it to `/tmp/paid.json`, change that copy to `"route":"api"`, and invoke the wrapper with `GEMINI_REVIEW_MODEL_POLICY=/tmp/paid.json`. Route selection reads the external file and enters `api_route`; the gateway cleanliness check does not cover it. The same override can replace the endpoint, cap and ledger. Read paid-route authorization and spending configuration from the committed policy, independently of this environment-controlled model-policy override, and add this refusal case to the tests.

F2 [major]: Post-send local failures can leave a usage-discounted settlement instead of the full reservation. In `api-call.py::run`, `settle(cfg, call_id, cost, note)` runs before either output file is written. A concrete failing invocation is a valid Gemini response with valid usage and `OUT_META` pointing to an existing directory: settlement succeeds, `write_text` raises, and the process exits 70, but the ledger now counts reported usage rather than the reservation. The wrapper has the same problem if mechanical checks or artifact/checksum storage fail after `api-call.py` succeeds. Keep the full reservation until success-critical processing and artifact storage have completed, with tests injecting failures after a valid response.

C1: Before merge, perform the promised live call against the actual `:streamGenerateContent?alt=sse` endpoint using `x-goog-api-key` and the checked-in request shape. Use a deliberately restrictive output limit to investigate whether answer plus thinking tokens share `maxOutputTokens`; an ordinary short reply below the limit would not establish that bound. Record only secret-free evidence.

C2: The live verification must also cover the additional request assumption that top-level `store:false` is accepted; all supplied tests merely mock its acceptance. Separately establish authoritative support for the comment claiming it disables project-level request logging—successful request acceptance alone cannot prove that privacy property. Confirm the real streamed `usageMetadata` matches the accounting assumption that candidate and thought counts are separate and additive, with `totalTokenCount` covering the billed total.

ATTESTATION: all actionable findings and conditions are labeled.
VERDICT: REJECT