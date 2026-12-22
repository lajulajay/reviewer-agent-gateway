# Sourced by codex-review.sh, gemini-review.sh and kimi-review.sh when their model policy sets
# "route": "api". Expects the caller's fail, safe, and variables (provider,
# policy, requested_model, prompt, outdir, base, output, tmp, stderr, combined,
# last, owner, authors, author_models, task, wrapper_rev, gateway_dir). The call itself is
# api-call.py: tool-free, key from the Keychain, spend-capped. Never returns.
api_route() {
  local title="$1"; shift
  command -v jq >/dev/null || fail 69 "jq is required"
  safe "$prompt" prompt; prompt="$REPLY"
  model="$(jq -er --arg tier "$requested_model" '.api.tiers[$tier].model | select(type == "string" and length > 0)' "$policy" 2>> "$stderr")" || fail 78 "$title API review tier must be one of: $(jq -r '.api.tiers | keys | join(", ")' "$policy" 2>/dev/null)"
  effort="$(jq -r --arg tier "$requested_model" '.api.tiers[$tier].reasoning_effort // "not set"' "$policy")" || fail 78 "cannot read the API policy"
  selected_model="$model"  # Gemini diagnostics record this name
  local budget_tier="$requested_model"
  # Gemini tiers are not capped per topic: Gemini is the escalation reviewer.
  [[ "$requested_model" == hard && "$provider" != gemini ]] || budget_tier=routine
  budget="$(python3 "$gateway_dir/review-budget.py" "$provider" "$budget_tier" "$outdir/$base" 2> "$tmp/budget.err")" || fail 79 "$(<"$tmp/budget.err")"
  # Each assembly step is checked: an incomplete packet must never be sent.
  cat "$prompt" > "$combined" || fail 78 "cannot assemble the review prompt"
  for f in "$@"; do
    safe "$f" packet
    printf '\n\n===== %s =====\n' "$(basename "$REPLY")" >> "$combined" || fail 78 "cannot assemble the review prompt"
    cat "$REPLY" >> "$combined" || fail 78 "cannot read packet $REPLY"
  done
  print -r -- "

TOOLS: None are available. Review only the text above.
" >> "$combined" || fail 78 "cannot assemble the review prompt"
  cat "$gateway_dir/output-contract.txt" >> "$combined" || fail 78 "cannot read the output contract"
  # Same hard-tier size guard as the Antigravity route: refused before sending.
  if [[ "$provider" == gemini && "$requested_model" == hard ]]; then
    local prompt_bytes hard_max_bytes="${GEMINI_HARD_MAX_PROMPT_BYTES:-150000}"
    prompt_bytes="$(wc -c < "$combined" | tr -d ' ')"
    [[ "$prompt_bytes" -le "$hard_max_bytes" ]] || fail 65 "hard-tier prompt and packet are $prompt_bytes bytes, over $hard_max_bytes: split the packet or send a delta"
  fi
  # api-call.py creates the marker immediately before sending; only then may
  # the model have been reached (Kimi diagnostics report this truthfully).
  local marker="$tmp/api.sent" code
  set +e
  python3 "$gateway_dir/api-call.py" "$policy" "$requested_model" "$combined" "$last" "$tmp/api.json" "$marker" 2>> "$stderr"
  code=$?
  set -e
  if [[ -e "$marker" ]]; then model_invocation_started=1; fi
  if [[ ! -e "$marker" ]]; then
    case $code in 64|78|79) fail $code "$(tail -1 "$stderr")" ;; 0) fail 78 "API call exited 0 without sending" ;; *) fail 78 "$title API preflight failed (exit $code): $(tail -1 "$stderr")" ;; esac
  fi
  [[ $code -eq 0 ]] || fail 70 "$title API call failed: $(tail -1 "$stderr")"
  python3 "$gateway_dir/reviewer-validate.py" < "$last" || fail 70 "$title response failed substance validation"
  local checks
  checks="$(python3 "$gateway_dir/reviewer-claims.py" < "$last")" || fail 70 "$title mechanical checks failed"
  # Every value is computed and checked before the artifact is written.
  local served usage cost
  served="$(jq -r '.served_model // "not reported"' "$tmp/api.json")" || fail 70 "cannot read API metadata"
  usage="$(jq -c '{input_tokens, output_tokens}' "$tmp/api.json")" || fail 70 "cannot read API metadata"
  cost="$(jq -r '"$\(.cost_usd) (ledger committed $\(.ledger_committed_usd) of $\(.spend_cap_usd) cap)"' "$tmp/api.json")" || fail 70 "cannot read API metadata"
  # Gemini artifacts are JSON on both routes, so their readers need no change.
  if [[ "$provider" == gemini ]]; then
    jq -n --rawfile response "$last" --argjson usage "$usage" --arg owner "$owner" --arg task "$task" \
      --argjson authors "$(print -rl -- "${authors[@]}" | jq -R . | jq -sc 'map(select(. != ""))')" \
      --argjson author_models "$(print -rl -- "${author_models[@]}" | jq -R . | jq -sc 'map(select(. != ""))')" \
      --arg wrev "$wrapper_rev" --arg requested "$gemini_requested" --arg selected "$model" --arg effort "$effort" \
      --arg served "$served" --arg cost "$cost" --arg override "${REVIEW_BUDGET_OVERRIDE:-}" \
      --argjson checks "$(print -r -- "$checks" | jq -Rsc 'split("\n") | map(select(length > 0))')" \
      '{status:"SUCCESS",response:$response,usage:$usage,reviewer_metadata:({owner:$owner,authors:$authors,author_models:$author_models,task:$task,wrapper_revision:$wrev,route:"api",requested_model:$requested,preflight_selected_model:$selected,reasoning_effort:$effort,resolved_models:[$served],api_cost:$cost,denied_tool_calls:[],mechanical_checks:$checks} + (if $override == "" then {} else {budget_override:$override} end))}' \
      > "$tmp/final.json" || fail 70 "cannot write the $title artifact"
    { chmod 444 "$tmp/final.json" && mv "$tmp/final.json" "$output" && shasum -a 256 "$output" > "$output.sha256" && chmod 444 "$output.sha256"; } || fail 70 "cannot store the $title artifact or checksum"
    [[ -s "$output" && -s "$output.sha256" ]] || fail 70 "$title artifact or checksum was not created"
    print "captured $output"
    exit 0
  fi
  # The header is built by assignments (which cannot fail) and written once.
  local header="# $title review"$'\n\n' note
  [[ -z "$owner" ]] || header+="Owner: $owner"$'\n'
  [[ $#authors -eq 0 ]] || header+="Authors: ${(j:, :)authors}"$'\n'
  [[ $#author_models -eq 0 ]] || header+="Author models: ${(j:, :)author_models}"$'\n'
  [[ -z "$task" ]] || header+="Task: $task"$'\n'
  header+="Wrapper revision: $wrapper_rev"$'\n'"Route: api"$'\n'"Requested model: $requested_model"$'\n'"Selected model: $model"$'\n'"Reasoning effort: $effort"$'\n'
  header+="Resolved model(s): $served"$'\n'"Usage: $usage"$'\n'"API cost: $cost"$'\n'
  [[ -z "${REVIEW_BUDGET_OVERRIDE:-}" ]] || header+="Budget override: $REVIEW_BUDGET_OVERRIDE"$'\n'
  while IFS= read -r note; do [[ -z "$note" ]] || header+="Mechanical check: $note"$'\n'; done <<< "$checks"
  print -r -- "$header" > "$tmp/final.md" || fail 70 "cannot write the $title artifact"
  cat "$last" >> "$tmp/final.md" || fail 70 "cannot write the $title artifact"
  { chmod 444 "$tmp/final.md" && mv "$tmp/final.md" "$output" && shasum -a 256 "$output" > "$output.sha256" && chmod 444 "$output.sha256"; } || fail 70 "cannot store the $title artifact or checksum"
  [[ -s "$output" && -s "$output.sha256" ]] || fail 70 "$title artifact or checksum was not created"
  print "captured $output"
  exit 0
}
